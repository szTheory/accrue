defmodule AccrueAdmin.SubscriptionsLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing
  alias Accrue.Billing.SubscriptionItem
  alias Accrue.Processor.Fake
  alias Accrue.Repo
  alias Accrue.Test.Factory
  alias AccrueAdmin.Copy
  alias AccrueAdmin.Live.SubscriptionsLive
  alias AccrueAdmin.OwnerScope

  defmodule CollectionQueryStore do
    use Agent

    def start_link(_opts) do
      Agent.start_link(fn -> %{calls: [], failure: nil} end, name: __MODULE__)
    end

    def fail_at(failure), do: Agent.update(__MODULE__, &Map.put(&1, :failure, failure))
    def recover, do: Agent.update(__MODULE__, &Map.put(&1, :failure, nil))

    def record_call(opts) do
      Agent.get_and_update(__MODULE__, fn state ->
        cursor = Keyword.get(opts, :cursor)

        fail? =
          (state.failure == :initial and is_nil(cursor)) or
            (state.failure == :cursor and is_binary(cursor))

        next_state = %{
          state
          | calls: state.calls ++ [opts]
        }

        {fail?, next_state}
      end)
    end

    def calls, do: Agent.get(__MODULE__, & &1.calls)
  end

  defmodule CollectionQuery do
    @behaviour AccrueAdmin.Queries.Behaviour

    alias AccrueAdmin.Queries.Subscriptions
    alias AccrueAdmin.SubscriptionsLiveTest.CollectionQueryStore

    @impl true
    def list(opts \\ []) do
      if CollectionQueryStore.record_call(opts) do
        raise DBConnection.ConnectionError, message: "fixture database unavailable"
      end

      Subscriptions.list(opts)
    end

    @impl true
    def count_newer_than(opts \\ []), do: Subscriptions.count_newer_than(opts)

    @impl true
    def decode_filter(params), do: Subscriptions.decode_filter(params)

    @impl true
    def encode_filter(filter), do: Subscriptions.encode_filter(filter)
  end

  defmodule CollectionLive do
    use Phoenix.LiveView

    alias AccrueAdmin.Live.SubscriptionsLive

    @impl true
    def mount(_params, session, socket) do
      {:ok,
       socket
       |> Phoenix.Component.assign(:admin_mount_path, "/billing")
       |> Phoenix.Component.assign(:current_owner_scope, Map.fetch!(session, "owner_scope"))
       |> Phoenix.Component.assign(:table_path, Map.fetch!(session, "table_path"))
       |> Phoenix.Component.assign(:params, Map.get(session, "params", %{}))
       |> Phoenix.Component.assign(
         :summary,
         Map.get(session, "summary", %{total_count: 0, past_due_count: 0, canceling_count: 0})
       )
       |> Phoenix.Component.assign(:query_module, CollectionQuery)
       |> Phoenix.Component.assign(:limit, Map.get(session, "limit", 25))}
    end

    @impl true
    def render(assigns), do: SubscriptionsLive.subscriptions_collection(assigns)
  end

  defmodule AuthAdapter do
    @behaviour Accrue.Auth

    @impl Accrue.Auth
    def current_user(%{"admin_token" => "admin"}), do: %{id: "admin_1", role: :admin}
    def current_user(_session), do: nil

    @impl Accrue.Auth
    def require_admin_plug, do: fn conn, _opts -> conn end

    @impl Accrue.Auth
    def user_schema, do: nil

    @impl Accrue.Auth
    def log_audit(_user, _event), do: :ok

    @impl Accrue.Auth
    def actor_id(user), do: user[:id]
  end

  setup do
    prior = Application.get_env(:accrue, :auth_adapter)
    Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    on_exit(fn -> Application.put_env(:accrue, :auth_adapter, prior) end)

    start_supervised!(CollectionQueryStore)

    %{subscription: paused_subscription} = Factory.active_subscription(%{owner_id: "sub-paused"})

    {:ok, _paused_processor} =
      Fake.pause_subscription_collection(paused_subscription.processor_id, :void, %{}, [])

    %{subscription: active_subscription} = Factory.active_subscription(%{owner_id: "sub-active"})
    {:ok, _canceling_subscription} = Billing.cancel_at_period_end(active_subscription)

    :ok
  end

  test "filters subscription rows and renders lifecycle-safe links", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/subscriptions?status=canceling")

    refute html =~ "Action required"
    refute html =~ "Healthy"

    refute html =~ "Exposure"
    assert html =~ "target"

    assert html =~ "Active"
    assert html =~ "Ends"
    assert html =~ "/billing/subscriptions/"
    assert html =~ "Automatic tax off"
  end

  test "renders filtered-empty copy when search excludes all subscriptions", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/subscriptions?q=___accrue_empty_fixture___&status=past_due%2Ccanceling"
             )

    assert html =~ Copy.subscriptions_list_filtered_empty_title()
    assert html =~ Copy.subscriptions_list_filtered_empty_body()
    refute html =~ "Nothing at risk."
    assert html =~ ~s(data-ax-empty-reason="filter")
  end

  test "loading subscriptions do not announce a numerical result count", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(conn, "/billing/subscriptions?phase196_state=loading-skeleton")

    assert html =~ ~s(data-ax-state="loading-skeleton")
    assert Floki.find(Floki.parse_document!(html), "[data-role='loading-skeleton']") != []

    assert html
           |> Floki.parse_document!()
           |> Floki.find("[data-ax-result-count]")
           |> Enum.empty?()
  end

  test "a completed one-page subscription list owns one result summary", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/subscriptions?view=all")

    result_counts =
      html
      |> Floki.parse_document!()
      |> Floki.find("[data-ax-result-count]")

    assert Enum.map(result_counts, &(Floki.text(&1) |> String.trim())) ==
             ["Showing 2 subscriptions"]

    refute html =~ ~s(data-role="pagination-progress")
    refute html =~ ~s(data-role="end-of-list")
  end

  test "initial read failure retains scoped subscription controls and retry context", %{
    conn: conn
  } do
    owner_id = Ecto.UUID.generate()
    owner_slug = "phase2575-initial-#{System.unique_integer([:positive])}"
    search = "phase2575-initial-#{System.unique_integer([:positive])}"

    %{subscription: allowed} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: owner_id,
        email: "#{search}@allowed.example.test"
      })

    %{subscription: _foreign} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: Ecto.UUID.generate(),
        email: "#{search}@foreign.example.test"
      })

    scope = subscription_owner_scope(owner_id, owner_slug)
    CollectionQueryStore.fail_at(:initial)

    {:ok, view, html} =
      live_collection(conn, scope, %{"view" => "all", "q" => search}, 1)

    assert html =~ ~s(data-role="unavailable-state")
    assert html =~ ~s(role="alert")
    assert html =~ "Subscription collection unavailable."
    assert html =~ "The subscription collection could not be loaded. Try again."
    assert html =~ "Subscription presets"
    assert html =~ search
    assert html =~ "Reset filters"
    assert result_count_nodes(html) == []
    persist_collection_dom_receipt("initial-read-error", html)

    CollectionQueryStore.recover()
    html = render_click(element(view, "[data-role='retry-read']"))
    persist_collection_dom_receipt("initial-read-recovered", html)

    assert html =~ to_string(allowed.id)
    assert html =~ "#{search}@allowed.example.test"
    refute html =~ "#{search}@foreign.example.test"
    refute html =~ ~s(data-role="unavailable-state")

    calls = CollectionQueryStore.calls()
    retry_call = List.last(calls)

    for opts <- calls do
      assert Keyword.get(opts, :filter) == %{q: search}
      assert is_nil(Keyword.get(opts, :cursor))
      assert Keyword.get(opts, :limit) == 1
      assert Keyword.get(opts, :owner_scope) == scope
    end

    assert Keyword.get(retry_call, :filter) == %{q: search}
  end

  test "partial subscription failure keeps rows and retries the failed scoped cursor", %{
    conn: conn
  } do
    owner_id = Ecto.UUID.generate()
    owner_slug = "phase2575-partial-#{System.unique_integer([:positive])}"
    search = "phase2575-partial-#{System.unique_integer([:positive])}"

    %{customer: customer, subscription: first_subscription} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: owner_id,
        email: "#{search}-1@allowed.example.test"
      })

    remaining_subscriptions =
      Enum.map(2..3, fn _index ->
        {:ok, subscription} =
          Billing.subscribe(customer, "price_basic",
            trial_end: {:days, 14},
            operation_id: Ecto.UUID.generate()
          )

        subscription
      end)

    allowed = [first_subscription | remaining_subscriptions]

    %{subscription: _foreign} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: Ecto.UUID.generate(),
        email: "#{search}-foreign@other.example.test"
      })

    scope = subscription_owner_scope(owner_id, owner_slug)
    CollectionQueryStore.fail_at(:cursor)

    {:ok, view, html} =
      live_collection(conn, scope, %{"view" => "all", "q" => search}, 1)

    assert length(Floki.find(Floki.parse_document!(html), "tbody > tr[data-row-id]")) == 1
    assert html =~ ~s(data-role="load-more")

    partial_html = render_click(element(view, "[data-role='load-more']"))
    persist_collection_dom_receipt("partial-read-error", partial_html)

    assert partial_html =~ ~s(data-role="partial-read-error")
    assert partial_html =~ ~s(role="alert")
    assert length(Floki.find(Floki.parse_document!(partial_html), "tbody > tr[data-row-id]")) == 1
    assert result_count_nodes(partial_html) == []

    calls_before_retry = CollectionQueryStore.calls()
    initial_calls = Enum.filter(calls_before_retry, &is_nil(Keyword.get(&1, :cursor)))
    cursor_calls_before_retry = Enum.reject(calls_before_retry, &is_nil(Keyword.get(&1, :cursor)))
    assert initial_calls != []
    assert [failed_call] = cursor_calls_before_retry
    failed_cursor = Keyword.fetch!(failed_call, :cursor)
    assert is_binary(failed_cursor)
    assert Keyword.get(failed_call, :filter) == %{q: search}
    assert Keyword.get(failed_call, :limit) == 1
    assert Keyword.get(failed_call, :owner_scope) == scope
    assert Enum.all?(initial_calls, &(Keyword.get(&1, :filter) == %{q: search}))

    CollectionQueryStore.recover()
    recovered_html = render_click(element(view, "[data-role='retry-read']"))
    persist_collection_dom_receipt("partial-read-recovered", recovered_html)

    assert recovered_html =~ ~s(data-role="load-more")

    assert length(Floki.find(Floki.parse_document!(recovered_html), "tbody > tr[data-row-id]")) ==
             2

    refute recovered_html =~ ~s(data-role="partial-read-error")
    refute recovered_html =~ "#{search}-foreign@other.example.test"

    cursor_calls_after_retry =
      CollectionQueryStore.calls()
      |> Enum.reject(&is_nil(Keyword.get(&1, :cursor)))

    assert [^failed_call, retry_call] = cursor_calls_after_retry
    assert Keyword.get(retry_call, :cursor) == failed_cursor
    assert Keyword.get(retry_call, :filter) == %{q: search}
    assert Keyword.get(retry_call, :limit) == 1
    assert Keyword.get(retry_call, :owner_scope) == scope

    complete_html = render_click(element(view, "[data-role='load-more']"))

    assert length(Floki.find(Floki.parse_document!(complete_html), "tbody > tr[data-row-id]")) ==
             3

    assert complete_html =~ "Showing 3 subscriptions"
    assert complete_html =~ ~s(data-role="pagination-progress">3 subscriptions loaded<)
    assert complete_html =~ ~s(data-role="end-of-list">End of list<)
    refute complete_html =~ "#{search}-foreign@other.example.test"

    assert Enum.all?(CollectionQueryStore.calls(), fn opts ->
             Keyword.get(opts, :filter) == %{q: search} and
               Keyword.get(opts, :limit) == 1 and Keyword.get(opts, :owner_scope) == scope
           end)

    assert length(allowed) == 3
  end

  test "bare navigation push_patches to default queue status past_due,canceling", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/subscriptions?status=past_due,canceling")

    assert html =~ "Past due or ending"
    assert html =~ "All subscriptions"
    assert html =~ "?view=all"
  end

  test "status controls round-trip the default queue, direct sets, and All rows", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, default_html} = live(conn, "/billing/subscriptions")

    default_controls =
      Floki.parse_document!(default_html) |> Floki.find("[data-filter-group='status'] input")

    default_selected =
      Enum.filter(default_controls, &(Floki.attribute(&1, "checked") != []))
      |> Enum.map(&(Floki.attribute(&1, "value") |> hd()))
      |> Enum.sort()

    assert default_selected == ["canceling", "past_due"]

    assert {:ok, _view, direct_html} =
             live(
               conn,
               "/billing/subscriptions?view=all&status=paused%2Cactive&q=factory-sub-active"
             )

    direct_controls =
      Floki.parse_document!(direct_html) |> Floki.find("[data-filter-group='status'] input")

    selected =
      Enum.filter(direct_controls, &(Floki.attribute(&1, "checked") != []))
      |> Enum.map(&(Floki.attribute(&1, "value") |> hd()))
      |> Enum.sort()

    assert selected == ["active", "paused"]
    rows = Floki.parse_document!(direct_html) |> Floki.find("tbody > tr[data-row-id]")
    assert length(rows) == 1
    assert Floki.text(hd(rows)) =~ "factory-sub-active@example.com"

    assert {:ok, _view, all_html} = live(conn, "/billing/subscriptions?view=all")

    all_controls =
      Floki.parse_document!(all_html) |> Floki.find("[data-filter-group='status'] input")

    refute Enum.any?(all_controls, &(Floki.attribute(&1, "checked") != []))
  end

  test "Subscription preset links have a purpose label and truthful exclusive current state", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    cases = [
      {"/billing/subscriptions?status=past_due,canceling", ["Past due or ending (1)"],
       ["canceling", "past_due"]},
      {"/billing/subscriptions?view=all", ["All subscriptions (2)"], []},
      {"/billing/subscriptions?view=all&status=active,paused", [], ["active", "paused"]}
    ]

    Enum.each(cases, fn {path, expected_current, expected_statuses} ->
      assert {:ok, _view, html} = live(conn, path)
      document = Floki.parse_document!(html)
      [nav] = Floki.find(document, "nav[data-ax-view-nav]")

      assert Floki.attribute(nav, "aria-label") == ["Subscription presets"]

      links = Floki.find(nav, "a")

      assert Enum.map(links, &(Floki.text(&1) |> String.trim())) == [
               "Past due or ending (1)",
               "All subscriptions (2)"
             ]

      current_links = Enum.filter(links, &(Floki.attribute(&1, "aria-current") != []))
      assert Enum.map(current_links, &(Floki.text(&1) |> String.trim())) == expected_current

      selected_statuses =
        document
        |> Floki.find("[data-filter-group='status'] input")
        |> Enum.filter(&(Floki.attribute(&1, "checked") != []))
        |> Enum.map(&(Floki.attribute(&1, "value") |> hd()))
        |> Enum.sort()

      assert selected_statuses == expected_statuses
      assert Floki.find(document, ".ax-stat-strip") == []

      assert Floki.text(
               Floki.find(
                 document,
                 "[data-filter-group='status'] label:has(input[value='past_due'])"
               )
             )
             |> String.trim() == "Past due (0)"

      assert Floki.text(
               Floki.find(
                 document,
                 "[data-filter-group='status'] label:has(input[value='canceling'])"
               )
             )
             |> String.trim() == "Canceling (1)"
    end)
  end

  test "raw Subscription filter targets choose history kind before normalization and keep empty status as All" do
    socket = %Phoenix.LiveView.Socket{
      assigns: %{table_path: "/billing/subscriptions?org=allowed-org"}
    }

    {:noreply, q_socket} =
      SubscriptionsLive.handle_event(
        "data_table_filter",
        %{
          "_target" => ["q"],
          "_csrf_token" => "csrf",
          "org" => "allowed-org",
          "q" => "E2E Phase 191",
          "status" => ["paused", "active"],
          "customer_id" => "customer-191",
          "_unused_status" => ["", "", ""],
          "_unused_customer_id" => ""
        },
        socket
      )

    assert {:live, :patch, %{kind: :replace, to: q_path}} = q_socket.redirected
    q_params = q_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert q_params == %{
             "org" => "allowed-org",
             "q" => "E2E Phase 191",
             "status" => "active,paused",
             "customer_id" => "customer-191"
           }

    refute Map.has_key?(q_params, "_unused_status")
    refute Map.has_key?(q_params, "_unused_customer_id")

    {:noreply, status_socket} =
      SubscriptionsLive.handle_event(
        "data_table_filter",
        %{
          "_target" => ["status[]"],
          "_csrf_token" => "csrf",
          "q" => "E2E Phase 191",
          "status" => ["paused", "active"]
        },
        socket
      )

    assert {:live, :patch, %{kind: :push, to: status_path}} = status_socket.redirected
    status_params = status_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert status_params["status"] == "active,paused"
    assert status_params["q"] == "E2E Phase 191"

    {:noreply, all_socket} =
      SubscriptionsLive.handle_event(
        "data_table_filter",
        %{"_target" => ["status[]"], "q" => "E2E Phase 191", "status" => []},
        socket
      )

    assert {:live, :patch, %{kind: :push, to: all_path}} = all_socket.redirected
    all_params = all_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert all_params == %{"org" => "allowed-org", "q" => "E2E Phase 191", "view" => "all"}
  end

  test "organization-scoped Subscription reset preserves scope and still excludes foreign owners",
       %{conn: conn} do
    org_id = Ecto.UUID.generate()
    foreign_org_id = Ecto.UUID.generate()

    %{subscription: scoped_subscription} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: org_id,
        email: "subscription-scope-#{org_id}@example.com"
      })

    %{subscription: foreign_subscription} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: foreign_org_id,
        email: "subscription-foreign-#{foreign_org_id}@example.com"
      })

    conn =
      Phoenix.ConnTest.init_test_session(
        conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} =
             live(conn, "/billing/subscriptions?org=allowed-org&view=all&status=active")

    assert html =~ scoped_subscription.processor_id
    refute html =~ foreign_subscription.processor_id

    [reset_link] = Floki.find(Floki.parse_document!(html), "[data-role='clear-filters']")
    assert Floki.attribute(reset_link, "href") == ["/billing/subscriptions?org=allowed-org"]

    assert {:ok, _view, reset_html} = live(conn, "/billing/subscriptions?org=allowed-org")
    refute reset_html =~ foreign_subscription.processor_id
  end

  test "renders Subscriptions through PageHeader with exactly one h1", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/subscriptions?view=all")

    assert html =~ ~s(data-ax-page-header)
    assert html =~ ~s(data-ax-page-title)
    assert html =~ ~s(data-component-group="page-header-actions-breadcrumbs")
    assert html =~ ~s(data-ax-page-filter-toolbar)
    refute html =~ ~s(data-ax-page-actions)
    refute html =~ "Search customer, open detail"

    refute html =~ "Action required"
    refute html =~ "Healthy"

    refute html =~ "Exposure"
    assert html =~ "target"

    refute html =~ Copy.subscriptions_route_line()

    assert html =~ "All subscriptions (2)"
    assert html =~ "Past due"
    refute html =~ "Open invoices"
    refute html =~ "Webhooks: debug failed deliveries"
    refute html =~ "Events audit log"
    assert html =~ "ax-status-badge"
    refute html =~ "Failed webhooks"
    refute html =~ "Bulk invoice actions"
    refute html =~ "Process next invoice"
    refute html =~ "Send invoice reminders"
    refute html =~ "Who did what, when - filter admin actors"
    refute html =~ "Billing health: Unhealthy"
    assert_one_h1(html)

    assert html
           |> Floki.parse_document!()
           |> Floki.find(~s([data-role="filter-form"]))
           |> length() == 1
  end

  test "bare subscriptions route represents the default At risk queue without first-run flash", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/subscriptions")

    refute html =~ ~s(data-ax-filter-chips)
    assert html =~ "Past due or ending"
    assert html =~ "All"
    refute html =~ "Open invoice queue workspace"
    assert html =~ "Billing"
    assert html =~ ~s(data-ax-state="filtered-empty") or html =~ ~s(data-ax-state="populated")
    refute html =~ "No subscriptions yet."
  end

  test "All subscriptions preserves organization scope", %{conn: conn} do
    org_id = Ecto.UUID.generate()

    conn =
      conn
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} =
             live(conn, "/billing/subscriptions?org=allowed-org&status=past_due,canceling")

    refute html =~ ~s(data-ax-clear-all)
    assert html =~ ~s(href="/billing/subscriptions?org=allowed-org&amp;view=all")
    assert html =~ "Past due or ending"
    assert html =~ "All"
  end

  test "shows the result count and reset control for active filters", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/subscriptions?status=canceling")

    refute html =~ ~s(data-ax-filter-chips)
    assert html =~ ~s(data-ax-result-count)
    assert html =~ "Showing"
    assert html =~ "subscriptions"
    assert html =~ ~s(data-ax-clear-all)
  end

  test "distinguishes populated, first-run-empty, filtered-empty, queue-empty, and loading states",
       %{conn: conn} do
    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, populated_html} = live(populated_conn, "/billing/subscriptions?view=all")
    assert populated_html =~ ~s(data-ax-list="subscriptions")
    assert populated_html =~ ~s(data-ax-state="populated")

    assert populated_html
           |> Floki.parse_document!()
           |> Floki.find("tbody > tr[data-row-id]")
           |> length() >= 2

    empty_org = "org-empty-#{System.unique_integer([:positive])}"

    first_run_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: empty_org,
        active_organization_slug: "empty-org",
        admin_organization_ids: [empty_org]
      )

    assert {:ok, _view, first_run_html} =
             live(first_run_conn, "/billing/subscriptions?org=empty-org&view=all")

    assert first_run_html =~ ~s(data-ax-state="first-run-empty")
    assert first_run_html =~ ~s(data-ax-empty-reason="first-run")
    assert first_run_html =~ "No subscriptions yet."

    assert first_run_html
           |> Floki.parse_document!()
           |> Floki.find("tbody > tr[data-row-id]")
           |> length() == 0

    refute first_run_html =~ ~s(data-ax-clear-all)

    single_org = "org-single-#{System.unique_integer([:positive])}"

    %{subscription: single_subscription} =
      Factory.active_subscription(%{owner_type: "Organization", owner_id: single_org})

    single_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: single_org,
        active_organization_slug: "single-org",
        admin_organization_ids: [single_org]
      )

    assert {:ok, _view, single_html} =
             live(single_conn, "/billing/subscriptions?org=single-org&view=all")

    single_rows =
      single_html
      |> Floki.parse_document!()
      |> Floki.find("tbody > tr[data-row-id]")

    assert length(single_rows) == 1
    assert Floki.text(hd(single_rows)) =~ single_subscription.processor_id

    filtered_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live(filtered_conn, "/billing/subscriptions?view=all&q=___phase196_no_match___")

    assert filtered_html =~ ~s(data-ax-state="filtered-empty")
    assert filtered_html =~ ~s(data-ax-empty-reason="filter")
    assert filtered_html =~ "No subscriptions match these filters."
    assert filtered_html =~ ~s(data-ax-clear-all)

    queue_org = "org-queue-#{System.unique_integer([:positive])}"
    Factory.active_subscription(%{owner_type: "Organization", owner_id: queue_org})

    queue_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: queue_org,
        active_organization_slug: "queue-org",
        admin_organization_ids: [queue_org]
      )

    assert {:ok, _view, queue_html} =
             live(queue_conn, "/billing/subscriptions?org=queue-org&status=past_due,canceling")

    assert queue_html =~ ~s(data-ax-state="filtered-empty")
    assert queue_html =~ ~s(data-ax-empty-reason="queue")
    assert queue_html =~ "Nothing at risk."
    assert queue_html =~ "View All to see every subscription."

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, "/billing/subscriptions?phase196_state=loading-skeleton")

    assert loading_html =~ ~s(data-ax-state="loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")

    assert loading_html
           |> Floki.parse_document!()
           |> Floki.find(~s([data-role="loading-skeleton"] [role="status"]))
           |> length() == 1

    assert loading_html =~ Copy.subscriptions_list_loading_label()
  end

  test "loading skeleton fixture is ignored outside test runtime", %{conn: conn} do
    prior = Application.get_env(:accrue_admin, :env)
    Application.put_env(:accrue_admin, :env, :prod)
    on_exit(fn -> Application.put_env(:accrue_admin, :env, prior) end)

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(conn, "/billing/subscriptions?phase196_state=loading-skeleton")

    refute html =~ ~s(data-ax-state="loading-skeleton")
    refute html =~ ~s(aria-busy="true")
  end

  test "EDGE-SBK-04-boundary and adjacency preserve scoped equal-sort pages at 24, 25, and 26 rows" do
    outside_owner_id = Ecto.UUID.generate()
    inserted_at = ~U[2026-06-15 12:00:00.000000Z]

    boundary_sets = [
      {"phase253-minus-one", 24},
      {"phase253-exact-limit", 25},
      {"phase253-plus-one", 26}
    ]

    boundary_groups =
      Enum.map(boundary_sets, fn {token, count} ->
        owner_id = Ecto.UUID.generate()
        org_slug = "phase253-boundary-#{System.unique_integer([:positive])}"

        %{customer: customer} =
          Factory.customer(%{
            owner_type: "Organization",
            owner_id: owner_id,
            email: "#{token}@example.test"
          })

        name =
          if token == "phase253-minus-one" do
            "<script>phase253-hostile-name</script>"
          else
            "Boundary customer #{token}"
          end

        Repo.update!(Ecto.Changeset.change(customer, name: name))

        subscriptions = create_boundary_subscriptions(customer, count, inserted_at)

        %{
          token: token,
          count: count,
          owner_id: owner_id,
          org_slug: org_slug,
          subscriptions: subscriptions
        }
      end)

    %{subscription: foreign_subscription} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: outside_owner_id,
        email: "phase253-plus-one-foreign@example.test"
      })

    Repo.update!(Ecto.Changeset.change(foreign_subscription, inserted_at: inserted_at))

    for %{
          token: token,
          count: count,
          owner_id: owner_id,
          org_slug: org_slug,
          subscriptions: subscriptions
        } <-
          boundary_groups do
      expected_ids =
        subscriptions
        |> Enum.map(&to_string(&1.id))
        |> Enum.sort(:desc)

      conn =
        Phoenix.ConnTest.build_conn()
        |> Phoenix.ConnTest.init_test_session(
          admin_token: "admin",
          active_organization_id: owner_id,
          active_organization_slug: org_slug,
          admin_organization_ids: [owner_id]
        )

      params = URI.encode_query(%{"org" => org_slug, "view" => "all", "q" => token})
      assert {:ok, view, html} = live(conn, "/billing/subscriptions?" <> params)

      first_page_ids = subscription_row_ids(html)
      assert first_page_ids == Enum.take(expected_ids, 25)
      refute to_string(foreign_subscription.id) in first_page_ids

      [filter_form] = Floki.find(Floki.parse_document!(html), "form[data-role='filter-form']")
      assert Floki.attribute(filter_form, "phx-target") == []

      [search] = Floki.find(Floki.parse_document!(html), "input[name='q']")
      assert Floki.attribute(search, "value") == [token]

      if count <= 25 do
        refute html =~ ~s(data-role="load-more")
      else
        [load_more] = Floki.find(Floki.parse_document!(html), "[data-role='load-more']")
        assert [target] = Floki.attribute(load_more, "phx-target")
        assert target != ""

        completed_html = view |> element("[data-role='load-more']") |> render_click()
        all_ids = subscription_row_ids(completed_html)

        assert all_ids == expected_ids
        assert length(Enum.uniq(all_ids)) == 26
        refute completed_html =~ ~s(data-role="load-more")
        assert completed_html =~ "End of list"

        [search] = Floki.find(Floki.parse_document!(completed_html), "input[name='q']")
        assert Floki.attribute(search, "value") == [token]

        all_rows = Floki.find(Floki.parse_document!(completed_html), "tbody > tr[data-row-id]")
        assert Enum.all?(all_rows, &(Floki.text(&1) =~ "Amount unavailable"))
      end

      if token == "phase253-minus-one" do
        assert html =~ "&lt;script&gt;phase253-hostile-name&lt;/script&gt;"

        refute Enum.any?(Floki.find(Floki.parse_document!(html), "script"), fn script ->
                 Floki.text(script) =~ "phase253-hostile-name"
               end)
      end
    end
  end

  test "presents plan availability before a labeled exact price reference", %{conn: conn} do
    unique = System.unique_integer([:positive])
    owner_id = "phase25711-f10-owner-#{unique}"
    email = "northstar-plan-#{unique}@example.test"

    %{customer: customer, subscription: subscription, items: [first_item]} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: owner_id,
        email: email,
        price_id: "price_cadence_basic"
      })

    Repo.update!(Ecto.Changeset.change(customer, name: "Northstar Research", email: email))

    Repo.update!(
      SubscriptionItem.changeset(first_item, %{price_id: "price_cadence_basic", quantity: 2})
    )

    Repo.insert!(
      SubscriptionItem.changeset(%SubscriptionItem{}, %{
        subscription_id: subscription.id,
        processor: "fake",
        processor_id: "si_phase25711_f10_#{unique}",
        price_id: "price_cadence_pro",
        quantity: 3
      })
    )

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/subscriptions?view=all&status=active")

    document = Floki.parse_document!(html)

    row =
      Floki.find(document, "#subscriptions tbody tr[data-row-id='#{subscription.id}']") |> hd()

    plan_cell = Floki.find(row, "td") |> Enum.at(2)
    plan_text = Floki.text(plan_cell)

    assert plan_text =~ "Plan name unavailable"
    assert plan_text =~ "Amount unavailable"
    assert plan_text =~ "2 items"
    assert plan_text =~ "Total quantity 5"
    assert plan_text =~ "Price ID"
    assert_before(plan_text, "Plan name unavailable", "Amount unavailable")
    assert_before(plan_text, "Total quantity 5", "Price ID")

    for surface <- ["table", "card"] do
      id_badge =
        Floki.find(
          document,
          "#ax-id-badge-subscription-price-#{surface}-#{subscription.id}"
        )
        |> hd()

      assert Floki.attribute(id_badge, "data-clipboard-text") == ["price_cadence_basic"]
      assert Floki.attribute(id_badge, "data-clipboard-label") == ["Price ID"]
      assert Floki.attribute(id_badge, "aria-label") == ["Copy Price ID"]
    end
  end

  test "prioritizes identity, state, plan amount, time, and signals columns", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/subscriptions?view=all")

    refute html =~ "Exposure"
    assert html =~ "target"
    refute html =~ "ax-health-verdict"

    refute html =~ "Action required"
    refute html =~ "Healthy"

    assert html =~ "User"
    assert html =~ "Automatic tax off"
    refute html =~ "Search customer, open detail"
    refute html =~ "Setup gap"
    assert html =~ "Amount unavailable"

    assert_table_headings_in_order(html, [
      "Subscription",
      "Status",
      "Plan",
      "Renews / ends",
      "Ownership and tax"
    ])

    assert html =~ "Customer details"

    assert html =~ "ax-data-table-grid"
  end

  test "renders customer and subscription labels to their own destination with list context",
       %{conn: conn} do
    %{subscription: subscription} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: "journey-org",
        email: "phase234-journey@example.com"
      })

    conn =
      Phoenix.ConnTest.init_test_session(
        conn,
        admin_token: "admin",
        active_organization_id: "journey-org",
        active_organization_slug: "journey-org",
        admin_organization_ids: ["journey-org"]
      )

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/subscriptions?org=journey-org&view=all&status=active&q=phase234"
             )

    assert html =~ "phase234-journey@example.com"

    parsed = Floki.parse_document!(html)

    customer_link =
      parsed
      |> Floki.find("a")
      |> Enum.find(&(Floki.text(&1) == "Customer details"))

    subscription_id_copy =
      parsed
      |> Floki.find("a")
      |> Enum.find(&(Floki.text(&1) == subscription.processor_id))

    subscription_details =
      parsed
      |> Floki.find("a")
      |> Enum.find(&(String.trim(Floki.text(&1)) == "phase234-journey@example.com subscription"))

    assert customer_link
    assert subscription_id_copy == nil
    assert subscription_details

    assert Floki.attribute(subscription_details, "aria-label") == [
             "Subscription details for phase234-journey@example.com"
           ]

    id_copy =
      parsed
      |> Floki.find("button.ax-id-badge")
      |> Enum.find(&(Floki.attribute(&1, "data-clipboard-text") == [subscription.processor_id]))

    assert id_copy
    assert Floki.attribute(id_copy, "aria-label") == ["Copy Processor subscription ID"]
    assert Floki.attribute(id_copy, "data-clipboard-label") == ["Processor subscription ID"]

    assert Floki.attribute(customer_link, "aria-label") == [
             "Customer details for phase234-journey@example.com"
           ]

    assert Floki.attribute(customer_link, "href") |> hd() =~
             "/customers/#{subscription.customer_id}"

    assert Floki.attribute(subscription_details, "href") |> hd() =~
             "/subscriptions/#{subscription.id}"

    detail_path = Floki.attribute(subscription_details, "href") |> hd()
    detail_query = detail_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert detail_query["org"] == "journey-org"
    assert detail_query["return_to"] =~ "/billing/subscriptions?"
    assert detail_query["return_to"] =~ "status=active"
    assert detail_query["return_to"] =~ "view=all"

    customer_path = Floki.attribute(customer_link, "href") |> hd()
    customer_query = customer_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert customer_query["org"] == "journey-org"
    assert customer_query["return_to"] =~ "/billing/subscriptions?"
    assert customer_query["return_to"] =~ "status=active"
    assert customer_query["return_to"] =~ "view=all"

    assert_before(html, "phase234-journey@example.com subscription", "Processor subscription ID")
    assert_before(html, "Processor subscription ID", subscription.processor_id)
  end

  test "subscription identities distinguish destinations and ID kinds in table and card rows", %{
    conn: conn
  } do
    processor_record =
      identity_subscription(%{
        name: "Northstar Research",
        email: "phase2574-sub-processor@example.test",
        processor_id: "sub_phase2574_processor"
      })

    local_record =
      identity_subscription(%{
        name: "Northstar Research",
        email: "phase2574-sub-local@example.test",
        processor_id: nil
      })

    missing_contact_record =
      identity_subscription(%{
        name: nil,
        email: nil,
        processor_id: "sub_phase2574_missing_contact"
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, _view, html} = live(conn, "/billing/subscriptions?view=all&status=active")
    document = Floki.parse_document!(html)

    cases = [
      {processor_record, "Northstar Research", "Processor subscription ID",
       "sub_phase2574_processor"},
      {local_record, "Northstar Research", "Subscription record ID",
       local_record.subscription.id},
      {missing_contact_record, "Customer record", "Processor subscription ID",
       "sub_phase2574_missing_contact"}
    ]

    for {%{customer: customer, subscription: subscription}, primary_label, id_label, id_value} <-
          cases do
      for surface <- ["table", "card"] do
        identity_row =
          document
          |> Floki.find("[data-row-id='#{subscription.id}']")
          |> Enum.find(
            &(Floki.find(&1, "#ax-id-badge-subscription-#{surface}-#{subscription.id}") != [])
          )

        assert identity_row

        primary = Floki.find(identity_row, ".ax-data-table-identity-primary a") |> hd()
        assert String.trim(Floki.text(primary)) == "#{primary_label} subscription"

        assert Floki.attribute(primary, "aria-label") == [
                 "Subscription details for #{primary_label}"
               ]

        primary_query =
          primary
          |> Floki.attribute("href")
          |> hd()
          |> URI.parse()
          |> Map.fetch!(:query)
          |> URI.decode_query()

        assert primary_query["return_to"] =~ "/billing/subscriptions?"
        assert primary_query["return_to"] =~ "view=all"
        assert primary_query["return_to"] =~ "status=active"

        copy_button =
          Floki.find(identity_row, "#ax-id-badge-subscription-#{surface}-#{subscription.id}")
          |> hd()

        assert Floki.attribute(copy_button, "data-clipboard-text") == [to_string(id_value)]
        assert Floki.attribute(copy_button, "data-clipboard-label") == [id_label]
        assert Floki.attribute(copy_button, "aria-label") == ["Copy #{id_label}"]
        assert Floki.text(identity_row) =~ id_label

        customer_link =
          identity_row
          |> Floki.find("a")
          |> Enum.find(&(String.trim(Floki.text(&1)) == "Customer details"))

        assert customer_link,
               "missing Customer details in #{surface} for #{primary_label}; found #{inspect(Floki.find(identity_row, "a") |> Enum.map(&{String.trim(Floki.text(&1)), Floki.attribute(&1, "aria-label")}))}"

        assert Floki.attribute(customer_link, "aria-label") == [
                 "Customer details for #{primary_label}"
               ]

        customer_query =
          customer_link
          |> Floki.attribute("href")
          |> hd()
          |> URI.parse()
          |> Map.fetch!(:query)
          |> URI.decode_query()

        assert customer_query["return_to"] =~ "/billing/subscriptions?"
        assert customer_query["return_to"] =~ "view=all"
        assert customer_query["return_to"] =~ "status=active"
        assert Floki.attribute(customer_link, "href") |> hd() =~ "/customers/#{customer.id}"
      end
    end

    duplicate_name_links =
      document
      |> Floki.find("a.ax-link")
      |> Enum.filter(&(String.trim(Floki.text(&1)) == "Northstar Research subscription"))

    assert length(
             Enum.map(duplicate_name_links, &(Floki.attribute(&1, "href") |> hd()))
             |> Enum.uniq()
           ) ==
             2
  end

  test "invalid cursor recovers to the first page without dropping organization or filters", %{
    conn: conn
  } do
    %{subscription: subscription} =
      Factory.active_subscription(%{
        owner_type: "Organization",
        owner_id: "cursor-org",
        email: "phase234-cursor@example.com"
      })

    conn =
      Phoenix.ConnTest.init_test_session(
        conn,
        admin_token: "admin",
        active_organization_id: "cursor-org",
        active_organization_slug: "cursor-org",
        admin_organization_ids: ["cursor-org"]
      )

    stale_cursor =
      AccrueAdmin.Queries.Cursor.encode(
        ~U[2026-01-01 00:00:00Z],
        Ecto.UUID.generate()
      )

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/subscriptions?org=cursor-org&view=all&status=active&q=phase234&cursor=#{stale_cursor}"
             )

    assert html =~
             "That saved page position expired. Showing the first page with the same filters."

    assert html =~ "phase234-cursor@example.com"
    assert html =~ subscription.processor_id
    refute html =~ "cursor=#{stale_cursor}"
  end

  # Shared SPA-filter contract smoke (260621-io6): proves the parent-targeted
  # data_table_filter form drives a push_patch on a SECOND page beyond customers.
  test "submitting the shared filter form push_patches the table path with filter params", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, _html} = live(conn, "/billing/subscriptions?view=all")

    view
    |> form(~s([data-role="filter-form"]), %{"q" => "acme"})
    |> render_submit()

    to = assert_patch(view)
    assert to =~ "/billing/subscriptions"
    assert to =~ "q=acme"
  end

  defp assert_one_h1(html) do
    assert html |> Floki.parse_document!() |> Floki.find("h1") |> length() == 1
  end

  defp live_collection(conn, scope, params, limit) do
    table_path = "/billing/subscriptions?org=#{URI.encode_www_form(scope.organization_slug)}"

    live_isolated(conn, CollectionLive,
      session: %{
        "owner_scope" => scope,
        "table_path" => table_path,
        "params" => params,
        "limit" => limit
      }
    )
  end

  defp subscription_owner_scope(owner_id, owner_slug) do
    %OwnerScope{
      mode: :organization,
      current_admin: %{id: "admin_1", role: :admin},
      organization_id: owner_id,
      organization_slug: owner_slug,
      organization_display_name: "Pilot organization",
      platform_admin?: true,
      admin_org_ids: [owner_id],
      active_organization_id: owner_id,
      active_organization_slug: owner_slug
    }
  end

  defp result_count_nodes(html) do
    html
    |> Floki.parse_document!()
    |> Floki.find("[data-ax-result-count]")
  end

  defp persist_collection_dom_receipt(name, html) do
    case System.get_env("PHASE252_E2E_NONCE") do
      nonce when is_binary(nonce) and nonce != "" ->
        receipt_dir = Path.join(["tmp", "phase2575", "liveview", nonce])
        File.mkdir_p!(receipt_dir)
        File.write!(Path.join(receipt_dir, "subscriptions-#{name}.html"), html)

      _ ->
        :ok
    end
  end

  defp identity_subscription(attrs) do
    unique = System.unique_integer([:positive])
    owner_id = "phase2574-sub-identity-owner-#{unique}"
    email = "phase2574-sub-identity-#{unique}@example.test"

    %{customer: customer, subscription: subscription} =
      Factory.active_subscription(%{
        owner_type: "User",
        owner_id: owner_id,
        email: email
      })

    customer =
      Repo.update!(
        Ecto.Changeset.change(customer,
          name: Map.get(attrs, :name),
          email: Map.get(attrs, :email, email)
        )
      )

    subscription =
      Repo.update!(
        Ecto.Changeset.change(subscription, processor_id: Map.get(attrs, :processor_id))
      )

    %{customer: customer, subscription: subscription}
  end

  defp create_boundary_subscriptions(customer, count, inserted_at) do
    Enum.map(1..count, fn _index ->
      {:ok, subscription} =
        Billing.subscribe(customer, "price_basic",
          trial_end: {:days, 14},
          operation_id: Ecto.UUID.generate()
        )

      Repo.update!(Ecto.Changeset.change(subscription, inserted_at: inserted_at))
    end)
  end

  defp subscription_row_ids(html) do
    html
    |> Floki.parse_document!()
    |> Floki.find("tbody > tr[data-row-id]")
    |> Enum.map(&(Floki.attribute(&1, "data-row-id") |> hd()))
  end

  defp assert_table_headings_in_order(html, labels) do
    text =
      html
      |> Floki.parse_document!()
      |> Floki.find("th")
      |> Enum.map_join(" ", &Floki.text/1)

    assert_in_order(text, labels)
  end

  defp assert_before(html, left, right), do: assert_in_order(html, [left, right])

  defp assert_in_order(text, labels) do
    positions =
      Enum.map(labels, fn label ->
        {label, :binary.match(text, label)}
      end)

    missing =
      for {label, :nomatch} <- positions do
        label
      end

    assert missing == []

    positions
    |> Enum.map(fn {label, {position, _length}} -> {label, position} end)
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.each(fn [{left_label, left_position}, {right_label, right_position}] ->
      assert left_position < right_position,
             "expected #{inspect(left_label)} to render before #{inspect(right_label)}"
    end)
  end
end
