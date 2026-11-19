defmodule AccrueAdmin.ConnectAccountsLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Connect.Account
  alias AccrueAdmin.Copy
  alias AccrueAdmin.ListContracts
  alias AccrueAdmin.Live.ConnectAccountsLive
  alias AccrueAdmin.TestRepo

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

  defmodule RepoFailureSwitch do
    use Agent

    def start_link(_opts) do
      Agent.start_link(
        fn ->
          %{
            armed?: false,
            failed_collection_reads: 0,
            summary_reads_failing?: false,
            failed_summary_reads: 0
          }
        end,
        name: __MODULE__
      )
    end

    def fail_next_collection_read,
      do: Agent.update(__MODULE__, &Map.put(&1, :armed?, true))

    def intercept_collection_read?(queryable) do
      if connected_account_query?(queryable) do
        Agent.get_and_update(__MODULE__, fn
          %{armed?: true} = state ->
            {true,
             %{state | armed?: false, failed_collection_reads: state.failed_collection_reads + 1}}

          state ->
            {false, state}
        end)
      else
        false
      end
    end

    def failed_collection_reads,
      do: Agent.get(__MODULE__, & &1.failed_collection_reads)

    def fail_summary_reads,
      do: Agent.update(__MODULE__, &Map.put(&1, :summary_reads_failing?, true))

    def allow_summary_reads,
      do: Agent.update(__MODULE__, &Map.put(&1, :summary_reads_failing?, false))

    def intercept_summary_read? do
      Agent.get_and_update(__MODULE__, fn
        %{summary_reads_failing?: true} = state ->
          {true, %{state | failed_summary_reads: state.failed_summary_reads + 1}}

        state ->
          {false, state}
      end)
    end

    def failed_summary_reads,
      do: Agent.get(__MODULE__, & &1.failed_summary_reads)

    defp connected_account_query?(queryable) do
      case Ecto.Queryable.to_query(queryable).from do
        %Ecto.Query.FromExpr{source: {_table, Accrue.Connect.Account}} -> true
        _ -> false
      end
    end
  end

  defmodule ForwardingRepo do
    alias AccrueAdmin.ConnectAccountsLiveTest.RepoFailureSwitch
    alias AccrueAdmin.TestRepo

    def all(queryable, opts \\ []) do
      if RepoFailureSwitch.intercept_collection_read?(queryable) do
        raise DBConnection.ConnectionError, message: "selected Connect collection read failed"
      end

      TestRepo.all(queryable, opts)
    end

    def one(queryable, opts \\ []), do: TestRepo.one(queryable, opts)

    def get(schema, id, opts \\ []), do: TestRepo.get(schema, id, opts)

    def aggregate(queryable, aggregate, field \\ nil, opts \\ [])

    def aggregate(queryable, aggregate, nil, opts),
      do: aggregate_or_fail(queryable, aggregate, nil, opts)

    def aggregate(queryable, aggregate, field, opts),
      do: aggregate_or_fail(queryable, aggregate, field, opts)

    defp aggregate_or_fail(queryable, aggregate, field, opts) do
      if RepoFailureSwitch.intercept_summary_read?() do
        raise DBConnection.ConnectionError, message: "selected Connect summary read failed"
      end

      case field do
        nil -> TestRepo.aggregate(queryable, aggregate, opts)
        field -> TestRepo.aggregate(queryable, aggregate, field, opts)
      end
    end
  end

  setup do
    prior = Application.get_env(:accrue, :auth_adapter)
    Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    on_exit(fn -> Application.put_env(:accrue, :auth_adapter, prior) end)

    match =
      insert_account(%{
        stripe_account_id: "acct_match",
        owner_type: "Team",
        owner_id: "team_123",
        type: "express",
        charges_enabled: true,
        payouts_enabled: true,
        details_submitted: true,
        data: %{
          "charges_enabled" => true,
          "payouts_enabled" => true,
          "details_submitted" => true,
          "platform_fee_override" => %{"percent" => "1.5"}
        }
      })

    _other =
      insert_account(%{
        stripe_account_id: "acct_other",
        owner_type: "User",
        owner_id: "user_456",
        type: "standard",
        charges_enabled: false,
        payouts_enabled: false,
        details_submitted: false
      })

    {:ok, match: match}
  end

  test "renders Connect accounts through PageHeader with exactly one h1", %{conn: conn} do
    contract = ListContracts.fetch!(:connect)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route <> "?view=all")

    assert_page_header_contract(html, contract)
    assert html =~ contract.page_header.title
    assert html =~ "Review all connected accounts and their stored readiness."
    assert_single_filter_form(html)
  end

  test "Connect initial read uses its own failure copy and Retry restores the queue", %{
    conn: conn
  } do
    start_supervised!(RepoFailureSwitch)
    previous_repo = Application.fetch_env!(:accrue, :repo)
    on_exit(fn -> Application.put_env(:accrue, :repo, previous_repo) end)
    Application.put_env(:accrue, :repo, ForwardingRepo)

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, failed_html} =
             live(conn, "/billing/connect?needs_attention=true")

    assert failed_html =~ "Showing 1 connected account"
    RepoFailureSwitch.fail_next_collection_read()

    failed_html =
      view
      |> element("[data-role='filter-form']")
      |> render_change(%{"q" => "acct_other"})

    failed_document = Floki.parse_document!(failed_html)
    assert Floki.find(failed_document, "[data-role='unavailable-state']") != []

    [unavailable_heading] =
      Floki.find(failed_document, "[data-role='unavailable-state'] .ax-empty-title")

    assert Floki.text(unavailable_heading) == "Connected accounts unavailable"
    assert failed_html =~ Copy.connect_accounts_error_view_failed()
    refute failed_html =~ "History unavailable"
    refute failed_html =~ "selected Connect collection read failed"
    refute failed_html =~ "Showing 0 connected accounts"
    assert RepoFailureSwitch.failed_collection_reads() == 1

    recovered_html = view |> element("[data-role='retry-read']") |> render_click()
    recovered_document = Floki.parse_document!(recovered_html)

    [active_lens] =
      Floki.find(recovered_document, "nav[data-ax-view-nav] a[aria-current='page']")

    assert Floki.text(active_lens) |> String.trim() == "Needs attention"
    assert recovered_html =~ "acct_other"
    assert recovered_html =~ "Showing 1 connected account"
    assert Floki.find(recovered_document, "[data-role='unavailable-state']") == []
    assert RepoFailureSwitch.failed_collection_reads() == 1
  end

  test "Connect summary read failure renders a retry state and reloads the collection", %{
    conn: conn
  } do
    start_supervised!(RepoFailureSwitch)
    previous_repo = Application.fetch_env!(:accrue, :repo)
    on_exit(fn -> Application.put_env(:accrue, :repo, previous_repo) end)
    Application.put_env(:accrue, :repo, ForwardingRepo)
    RepoFailureSwitch.fail_summary_reads()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, failed_html} = live(conn, "/billing/connect?view=all")
    failed_document = Floki.parse_document!(failed_html)

    assert Floki.find(failed_document, "[data-role='unavailable-state']") != []
    assert Floki.find(failed_document, "[data-role='retry-summary-read']") != []
    assert failed_html =~ "Connected accounts unavailable"
    assert RepoFailureSwitch.failed_summary_reads() >= 1

    RepoFailureSwitch.allow_summary_reads()

    recovered_html =
      view
      |> element("[data-role='retry-summary-read']")
      |> render_click()

    recovered_document = Floki.parse_document!(recovered_html)

    assert Floki.find(recovered_document, "[data-role='unavailable-state']") == []
    assert recovered_html =~ "acct_match"
    assert recovered_html =~ "Showing 2 connected accounts"
  end

  test "connected account identity exposes the full Stripe ID through a copy action", %{
    conn: conn
  } do
    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_name: "Harbor Market"
      )

    assert {:ok, _view, html} = live(conn, "/billing/connect?view=all")
    document = Floki.parse_document!(html)
    row = Floki.find(document, "tr[data-row-id]") |> Enum.find(&(Floki.text(&1) =~ "acct_match"))

    assert row
    row_text = Floki.text(row)
    assert row_text =~ "Team team_123"
    refute row_text =~ "Harbor Market"
    assert row_text =~ "charges enabled"
    assert row_text =~ "Override saved"
    assert row_text =~ "US · owner@example.com"

    assert length(
             Floki.find(
               row,
               "[data-clipboard-text='acct_match'][aria-label='Copy connected account ID']"
             )
           ) == 1

    card =
      Floki.find(document, ".ax-data-table-card") |> Enum.find(&(Floki.text(&1) =~ "acct_match"))

    assert card

    assert length(
             Floki.find(
               card,
               "[data-clipboard-text='acct_match'][aria-label='Copy connected account ID']"
             )
           ) == 1

    assert length(Floki.find(card, "[data-clipboard-text]")) == 1
  end

  test "Connect owner label uses the organization name only for the matching scoped account", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()

    account =
      insert_account(%{
        stripe_account_id: "acct_harbor_scope_match",
        owner_type: "Organization",
        owner_id: org_id,
        type: "express",
        charges_enabled: true,
        payouts_enabled: true,
        details_submitted: true,
        data: %{
          "charges_enabled" => true,
          "payouts_enabled" => true,
          "details_submitted" => true
        }
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "harbor-market",
        active_organization_name: "Harbor Market",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} =
             live(conn, "/billing/connect?org=harbor-market&view=all")

    document = Floki.parse_document!(html)
    row = Floki.find(document, "tr[data-row-id='#{account.id}']") |> List.first()
    assert row

    [owner_cell] = Floki.find(row, "td:nth-child(2)")
    assert Floki.text(owner_cell) |> String.trim() == "Harbor Market"
    refute Floki.text(owner_cell) =~ org_id

    card =
      Floki.find(document, ".ax-data-table-card")
      |> Enum.find(&(Floki.text(&1) =~ "acct_harbor_scope_match"))

    assert card
    assert Floki.text(card) =~ "Harbor Market"
    refute Floki.text(card) =~ org_id

    account_link = Floki.find(row, "a[href*='/billing/connect/#{account.id}']") |> List.first()
    assert account_link
    [href] = Floki.attribute(account_link, "href")
    query = href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert query["org"] == "harbor-market"
  end

  test "Connect collection keeps account facts readable across the attention and all-account lenses",
       %{conn: conn} do
    TestRepo.delete_all(Account)

    harbor =
      insert_account(%{
        stripe_account_id: "acct_harbor_market",
        owner_type: "Organization",
        owner_id: "org-harbor-market",
        country: "us",
        email: "payments@harbor-market.example",
        type: "express",
        charges_enabled: false,
        payouts_enabled: true,
        details_submitted: false,
        data: %{
          "charges_enabled" => false,
          "payouts_enabled" => true,
          "details_submitted" => false
        }
      })

    willow =
      insert_account(%{
        stripe_account_id: "acct_willow_home_services",
        owner_type: "Organization",
        owner_id: "org-willow-home-services",
        country: "us",
        email: "billing@willow-home.example",
        type: "standard",
        charges_enabled: true,
        payouts_enabled: true,
        details_submitted: true,
        data: %{
          "charges_enabled" => true,
          "payouts_enabled" => true,
          "details_submitted" => true
        }
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, attention_html} = live(conn, "/billing/connect?needs_attention=true")
    attention_document = Floki.parse_document!(attention_html)

    [attention_current] =
      Floki.find(attention_document, "nav[data-ax-view-nav] a[aria-current='page']")

    assert Floki.text(attention_current) |> String.trim() == "Needs attention"
    assert attention_html =~ "Find connected accounts that need onboarding or capability work."

    harbor_row = Floki.find(attention_document, "tr[data-row-id='#{harbor.id}']") |> List.first()
    refute is_nil(harbor_row)
    assert Floki.text(harbor_row) =~ "acct_harbor_market"
    assert Floki.text(harbor_row) =~ "Organization org-harbor-market"
    assert Floki.text(harbor_row) =~ "charges disabled"
    assert Floki.text(harbor_row) =~ "payments@harbor-market.example"
    assert Floki.find(attention_document, "tr[data-row-id='#{willow.id}']") == []

    all_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, all_html} = live(all_conn, "/billing/connect?view=all")
    all_document = Floki.parse_document!(all_html)
    [all_current] = Floki.find(all_document, "nav[data-ax-view-nav] a[aria-current='page']")

    assert Floki.text(all_current) |> String.trim() == "All accounts"
    assert all_html =~ "Review all connected accounts and their stored readiness."

    willow_row = Floki.find(all_document, "tr[data-row-id='#{willow.id}']") |> List.first()
    assert willow_row
    assert Floki.text(willow_row) =~ "acct_willow_home_services"
    assert Floki.text(willow_row) =~ "Organization org-willow-home-services"
    assert Floki.text(willow_row) =~ "charges enabled"
    assert Floki.text(willow_row) =~ "billing@willow-home.example"
    assert Floki.find(all_document, "tr[data-row-id='#{harbor.id}']") != []

    widths =
      all_document
      |> Floki.find("table.ax-data-table-grid-fixed col[data-width]")
      |> Floki.attribute("data-width")

    assert widths == ["18", "18", "16", "24", "12", "12"]
  end

  test "stored readiness is independent of local deauthorization and contact remains separate", %{
    conn: conn,
    match: match
  } do
    deauthorized =
      insert_account(%{
        stripe_account_id: "acct_deauthorized_but_ready",
        owner_type: "Organization",
        owner_id: "org_ready",
        type: "express",
        charges_enabled: true,
        payouts_enabled: true,
        details_submitted: true,
        country: "us",
        email: "ready@example.com",
        deauthorized_at: ~U[2026-11-17 12:00:00Z],
        data: %{
          "charges_enabled" => true,
          "payouts_enabled" => true,
          "details_submitted" => true
        }
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/connect?view=all")
    document = Floki.parse_document!(html)
    headers = Floki.find(document, "thead th") |> Enum.map(&(Floki.text(&1) |> String.trim()))

    readiness_index = Enum.find_index(headers, &(&1 == "Last stored Stripe snapshot readiness"))
    contact_index = Enum.find_index(headers, &(&1 == "Contact"))
    authorization_index = Enum.find_index(headers, &(&1 == "Local authorization"))
    owner_index = Enum.find_index(headers, &(&1 == "Local owner reference"))

    assert readiness_index
    assert contact_index
    assert authorization_index
    assert owner_index

    row_for = fn id ->
      Floki.find(document, "tr[data-row-id='#{id}']") |> List.first()
    end

    active_row = row_for.(match.id)
    deauthorized_row = row_for.(deauthorized.id)
    assert active_row
    assert deauthorized_row

    cell_text = fn row, index ->
      row |> Floki.find("td") |> Enum.at(index) |> Floki.text() |> String.trim()
    end

    active_readiness = cell_text.(active_row, readiness_index)
    deauthorized_readiness = cell_text.(deauthorized_row, readiness_index)
    assert deauthorized_readiness == active_readiness
    assert active_readiness =~ "charges enabled"
    assert active_readiness =~ "payouts enabled"
    assert active_readiness =~ "details submitted"

    assert cell_text.(active_row, authorization_index) =~ "No local deauthorization recorded"
    assert cell_text.(deauthorized_row, authorization_index) =~ "Local deauthorization recorded"
    assert cell_text.(deauthorized_row, owner_index) =~ "Organization org_ready"
    assert cell_text.(deauthorized_row, contact_index) =~ "US"
    assert cell_text.(deauthorized_row, contact_index) =~ "ready@example.com"

    card =
      Floki.find(document, ".ax-data-table-card")
      |> Enum.find(&(Floki.text(&1) =~ "acct_deauthorized_but_ready"))

    assert card
    assert Floki.text(card) =~ "Local authorization"
    assert Floki.text(card) =~ "Local deauthorization recorded"
    assert Floki.text(card) =~ "Contact"
    assert Floki.text(card) =~ "ready@example.com"
  end

  test "bare connect route represents the Needs attention queue", %{conn: conn} do
    contract = ListContracts.fetch!(:connect)

    insert_account(%{
      stripe_account_id: "acct_one_signal",
      charges_enabled: true,
      payouts_enabled: true,
      details_submitted: false
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route)

    assert html =~ ~s(data-ax-filter-chips)
    assert html =~ contract.default_lens.label
    assert html =~ "All accounts"
    assert html =~ ~s(data-ax-result-count)
    assert html =~ "Showing"
    assert html =~ "connected accounts"
    assert html =~ "acct_other"
    assert html =~ "acct_one_signal"
    refute html =~ "acct_match"

    document = Floki.parse_document!(html)
    navs = Floki.find(document, "nav[data-ax-view-nav][aria-label='Connect presets']")
    assert length(navs) == 1

    [nav] = navs
    [current] = Floki.find(nav, "a[aria-current='page']")
    assert Floki.text(current) |> String.trim() == "Needs attention"
  end

  test "connect all-accounts lens keeps healthy accounts visible", %{conn: conn} do
    contract = ListContracts.fetch!(:connect)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route <> "?view=all")

    assert html =~ "All accounts"
    assert html =~ "acct_match"
    assert html =~ "acct_other"
  end

  test "quiet Connect queue separates current-scope account context from attention results", %{
    conn: conn
  } do
    contract = ListContracts.fetch!(:connect)
    TestRepo.delete_all(Account)

    insert_account(%{
      stripe_account_id: "acct_quiet_scope",
      charges_enabled: true,
      payouts_enabled: true,
      details_submitted: true,
      data: %{
        "charges_enabled" => true,
        "payouts_enabled" => true,
        "details_submitted" => true
      }
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/connect")

    stats =
      html
      |> Floki.parse_document!()
      |> Floki.find(".ax-stat")
      |> Enum.map(fn stat ->
        {
          stat |> Floki.find(".ax-stat-label") |> Floki.text() |> String.trim(),
          stat |> Floki.find(".ax-stat-value") |> Floki.text() |> String.trim()
        }
      end)
      |> Map.new()

    assert html =~ contract.states.queue_empty
    assert html =~ "Current-scope stored account context"
    assert html =~ Copy.connect_accounts_kpi_meta_all_accounts()
    assert html =~ Copy.connect_accounts_kpi_meta_capability_onboarding()
    assert html =~ Copy.connect_accounts_kpi_meta_platform_fee_override()
    assert stats[Copy.connect_accounts_kpi_label_accounts()] == "1"
    assert stats[Copy.connect_accounts_kpi_label_charges_enabled()] == "1"
    assert stats[Copy.connect_accounts_kpi_label_overrides()] == "0"
    refute html =~ "Showing 0 connected accounts"
  end

  test "connect clear-all drops filters and preserves organization scope", %{conn: conn} do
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
             live(
               conn,
               "/billing/connect?org=allowed-org&type=express&charges_enabled=false&payouts_enabled=false&details_submitted=false&deauthorized=false&needs_attention=true&phase197_state=loading-skeleton"
             )

    assert html =~ ~s(data-ax-clear-all)
    assert html =~ ~s(href="/billing/connect?org=allowed-org&amp;view=all")
    refute html =~ "type=express"
    refute html =~ "phase197_state=loading-skeleton"

    [reset] =
      Floki.find(
        Floki.parse_document!(html),
        "[data-role='filter-form'] [data-role='clear-filters']"
      )

    [reset_href] = Floki.attribute(reset, "href")
    reset_params = reset_href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert reset_params == %{"needs_attention" => "true", "org" => "allowed-org"}
  end

  test "connect organization scope limits rows and KPI counts", %{conn: conn} do
    org_id = Ecto.UUID.generate()

    allowed =
      insert_account(%{
        stripe_account_id: "acct_org_allowed",
        owner_type: "Organization",
        owner_id: org_id,
        charges_enabled: true,
        payouts_enabled: true,
        details_submitted: true,
        data: %{
          "charges_enabled" => true,
          "payouts_enabled" => true,
          "details_submitted" => true,
          "platform_fee_override" => %{"percent" => "1.0"}
        }
      })

    insert_account(%{
      stripe_account_id: "acct_org_denied",
      owner_type: "Organization",
      owner_id: Ecto.UUID.generate(),
      charges_enabled: true,
      payouts_enabled: true,
      details_submitted: true,
      data: %{"platform_fee_override" => %{"percent" => "2.0"}}
    })

    conn =
      conn
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing/connect?org=allowed-org&view=all")

    assert html =~ "acct_org_allowed"
    refute html =~ "acct_org_denied"
    assert html =~ "/billing/connect/#{allowed.id}?org=allowed-org"

    stats =
      html
      |> Floki.parse_document!()
      |> Floki.find(".ax-stat")
      |> Enum.map(fn stat ->
        {
          stat |> Floki.find(".ax-stat-label") |> Floki.text() |> String.trim(),
          stat |> Floki.find(".ax-stat-value") |> Floki.text() |> String.trim()
        }
      end)
      |> Map.new()

    assert stats[Copy.connect_accounts_kpi_label_accounts()] == "1"
    assert stats[Copy.connect_accounts_kpi_label_charges_enabled()] == "1"
    assert stats[Copy.connect_accounts_kpi_label_overrides()] == "1"
  end

  test "distinguishes connect populated, first-run-empty, filtered-empty, queue-empty, and loading states",
       %{conn: conn} do
    contract = ListContracts.fetch!(:connect)
    {loading_key, loading_value} = ListContracts.loading_fixture()

    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, populated_html} = live(populated_conn, contract.route)
    assert_list_state(populated_html, contract, "populated")
    assert populated_html =~ "acct_other"

    TestRepo.delete_all(Account)

    first_run_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, first_run_html} = live(first_run_conn, contract.route <> "?view=all")
    assert_list_state(first_run_html, contract, "first-run-empty")
    assert first_run_html =~ contract.states.first_run_empty
    refute first_run_html =~ ~s(data-ax-clear-all)
    assert Floki.find(Floki.parse_document!(first_run_html), ".ax-stat") == []

    insert_account(%{stripe_account_id: "acct_filter_seed"})

    filtered_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live(filtered_conn, contract.route <> "?view=all&q=___phase197_no_account___")

    assert_list_state(filtered_html, contract, "filtered-empty")
    assert filtered_html =~ contract.states.filtered_empty
    assert filtered_html =~ ~s(data-ax-clear-all)

    reset_action_count =
      filtered_html
      |> Floki.parse_document!()
      |> Floki.find("a, button")
      |> Enum.count(&(Floki.text(&1) |> String.trim() == "Reset filters"))

    assert reset_action_count == 1

    TestRepo.delete_all(Account)

    insert_account(%{
      stripe_account_id: "acct_ready",
      charges_enabled: true,
      payouts_enabled: true,
      details_submitted: true,
      data: %{
        "charges_enabled" => true,
        "payouts_enabled" => true,
        "details_submitted" => true
      }
    })

    queue_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, queue_html} = live(queue_conn, contract.route)
    assert_list_state(queue_html, contract, "filtered-empty")
    assert queue_html =~ ~s(data-ax-empty-reason="queue")
    assert queue_html =~ contract.states.queue_empty
    refute queue_html =~ contract.states.first_run_empty

    filtered_queue_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, filtered_queue_html} =
             live(filtered_queue_conn, contract.route <> "?needs_attention=true&q=acct_missing")

    assert filtered_queue_html =~ contract.states.filtered_empty
    refute filtered_queue_html =~ contract.states.queue_empty
    assert filtered_queue_html =~ ~s(data-ax-clear-all)
    refute filtered_queue_html =~ "View all connected accounts"

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, contract.route <> "?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, contract, "loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ contract.states.loading
  end

  test "filters connect account rows and shows override state", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(conn, "/billing/connect?type=express&charges_enabled=true&q=acct_match")

    assert html =~ Copy.connect_accounts_list_heading()
    assert html =~ Copy.connect_accounts_list_subtitle()
    assert html =~ "acct_match"
    assert html =~ "Override saved"
    assert html =~ "/billing/connect/"
    refute html =~ "acct_other"
  end

  test "Connect criteria are labeled native controls and retain host-defined account types", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/connect?view=all&type=partner")
    parsed = Floki.parse_document!(html)
    form = Floki.find(parsed, "[data-role='filter-form']") |> hd()

    [search_label] = Floki.find(form, "label[for='connect-accounts-filter-q']")
    assert Floki.text(search_label) |> String.trim() == "Search connected accounts"
    assert html =~ "Charges"
    assert html =~ "Payouts"
    assert html =~ "Account type"
    assert html =~ "Details submitted"
    assert html =~ "Authorization"
    assert Floki.find(form, "input#connect-accounts-filter-type[list]") |> length() == 1

    [primary] = Floki.find(form, "[data-role='filter-primary']")
    [secondary] = Floki.find(form, "#connect-accounts-filter-secondary-content")
    assert length(Floki.find(primary, "#connect-accounts-filter-q")) == 1
    assert length(Floki.find(primary, "#connect-accounts-filter-type")) == 1
    assert length(Floki.find(primary, "#connect-accounts-filter-charges_enabled")) == 0
    assert length(Floki.find(secondary, "#connect-accounts-filter-charges_enabled")) == 1
    assert length(Floki.find(secondary, "#connect-accounts-filter-payouts_enabled")) == 1
    assert length(Floki.find(secondary, "#connect-accounts-filter-details_submitted")) == 1
    assert length(Floki.find(secondary, "#connect-accounts-filter-deauthorized")) == 1

    [nav] = Floki.find(parsed, "nav[data-ax-view-nav][aria-label='Connect presets']")

    assert Enum.map(Floki.find(nav, "a"), &(Floki.text(&1) |> String.trim())) == [
             "Needs attention",
             "All accounts"
           ]

    [current_preset] = Floki.find(nav, "a[aria-current='page']")
    assert Floki.text(current_preset) |> String.trim() == "All accounts"

    assert Floki.attribute(hd(Floki.find(form, "#connect-accounts-filter-q")), "placeholder") == [
             "Stripe account ID, email, or owner ID"
           ]

    assert Floki.attribute(hd(Floki.find(form, "#connect-accounts-filter-type")), "value") == [
             "partner"
           ]
  end

  test "Connect readiness and authorization controls are secondary to search and type", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/connect?view=all")
    form = html |> Floki.parse_document!() |> Floki.find("[data-role='filter-form']") |> hd()

    assert length(Floki.find(form, "#connect-accounts-filter-secondary")) == 1

    [primary] = Floki.find(form, "[data-role='filter-primary']")
    [secondary] = Floki.find(form, "#connect-accounts-filter-secondary-content")
    assert length(Floki.find(primary, "#connect-accounts-filter-q")) == 1
    assert length(Floki.find(primary, "#connect-accounts-filter-type")) == 1

    for id <- [
          "charges_enabled",
          "payouts_enabled",
          "details_submitted",
          "deauthorized"
        ] do
      assert length(Floki.find(primary, "#connect-accounts-filter-#{id}")) == 0
      assert length(Floki.find(secondary, "#connect-accounts-filter-#{id}")) == 1
    end
  end

  test "Connect presets are explicit and current state follows the selected lens", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    for {path, expected_current} <- [
          {"/billing/connect", "Needs attention"},
          {"/billing/connect?view=all", "All accounts"}
        ] do
      assert {:ok, _view, html} = live(conn, path)
      document = Floki.parse_document!(html)
      navs = Floki.find(document, "nav[data-ax-view-nav][aria-label='Connect presets']")
      assert length(navs) == 1
      [nav] = navs

      assert Enum.map(Floki.find(nav, "a"), &(Floki.text(&1) |> String.trim())) == [
               "Needs attention",
               "All accounts"
             ]

      [current] = Floki.find(nav, "a[aria-current='page']")
      assert Floki.text(current) |> String.trim() == expected_current
    end
  end

  test "raw Connect filter targets choose history before transport metadata is removed" do
    socket = %Phoenix.LiveView.Socket{
      assigns: %{table_path: "/billing/connect?org=allowed-org"}
    }

    {:noreply, q_socket} =
      ConnectAccountsLive.handle_event(
        "data_table_filter",
        %{
          "_target" => ["q"],
          "_csrf_token" => "csrf",
          "_unused_type" => "stale",
          "org" => "allowed-org",
          "q" => "acct_match",
          "type" => "express"
        },
        socket
      )

    assert {:live, :patch, %{kind: :replace, to: q_path}} = q_socket.redirected
    q_params = q_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert q_params == %{"org" => "allowed-org", "q" => "acct_match", "type" => "express"}

    {:noreply, readiness_socket} =
      ConnectAccountsLive.handle_event(
        "data_table_filter",
        %{
          "_target" => ["charges_enabled"],
          "_csrf_token" => "csrf",
          "_unused_type" => "stale",
          "charges_enabled" => "false",
          "view" => "all",
          "type" => "express"
        },
        socket
      )

    assert {:live, :patch, %{kind: :push, to: readiness_path}} = readiness_socket.redirected
    readiness_params = readiness_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert readiness_params == %{
             "org" => "allowed-org",
             "charges_enabled" => "false",
             "view" => "all",
             "type" => "express"
           }
  end

  test "account detail return keeps the exact Connect lens and filters", %{
    conn: conn,
    match: match
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/connect?view=all&type=express&charges_enabled=true&q=acct_match"
             )

    account_links =
      html
      |> Floki.parse_document!()
      |> Floki.find("a[href*='/billing/connect/#{match.id}']")

    assert length(account_links) == 2

    [account_link] =
      account_links |> Enum.map(&(Floki.attribute(&1, "href") |> hd())) |> Enum.uniq()

    detail_path = account_link

    detail_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, detail_html} = live(detail_conn, detail_path)

    [return_link] =
      detail_html
      |> Floki.parse_document!()
      |> Floki.find("nav[aria-label='Breadcrumb'] a")
      |> Enum.filter(&(Floki.text(&1) |> String.trim() == "Connect"))

    return_href = return_link |> Floki.attribute("href") |> hd()

    assert URI.parse(return_href).query |> URI.decode_query() == %{
             "charges_enabled" => "true",
             "q" => "acct_match",
             "type" => "express",
             "view" => "all"
           }
  end

  test "provider boolean filters and KPI counts use observations stored in account data", %{
    conn: conn
  } do
    insert_account(%{
      stripe_account_id: "acct_snapshot_disabled",
      charges_enabled: true,
      payouts_enabled: true,
      details_submitted: true,
      data: %{
        "charges_enabled" => false,
        "payouts_enabled" => false,
        "details_submitted" => false
      }
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live(conn, "/billing/connect?view=all&charges_enabled=false")

    assert filtered_html =~ "acct_snapshot_disabled"
    refute filtered_html =~ "acct_other"
    refute filtered_html =~ "acct_match"

    all_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, all_html} = live(all_conn, "/billing/connect?view=all")

    stats =
      all_html
      |> Floki.parse_document!()
      |> Floki.find(".ax-stat")
      |> Enum.map(fn stat ->
        {
          stat |> Floki.find(".ax-stat-label") |> Floki.text() |> String.trim(),
          stat |> Floki.find(".ax-stat-value") |> Floki.text() |> String.trim()
        }
      end)
      |> Map.new()

    assert stats[Copy.connect_accounts_kpi_label_charges_enabled()] == "1"
  end

  test "connect list labels the stored Stripe snapshot separately from the local fee override", %{
    conn: conn
  } do
    unknown =
      insert_account(%{
        id: "00000000-0000-0000-0000-000000000001",
        stripe_account_id: "acct_unknown_observation",
        charges_enabled: false,
        payouts_enabled: false,
        details_submitted: false,
        data: %{"platform_fee_override" => %{"percent" => "1.5"}}
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/connect?view=all")

    assert html =~ "Last stored Stripe snapshot"
    assert html =~ "Last stored Stripe snapshot: unknown"
    assert html =~ "Local platform fee override"
    assert html =~ "Override saved"
    assert html =~ "/billing/connect/#{unknown.id}"
    refute html =~ "Ready"
  end

  test "collection keeps mixed and missing observations explicit", %{conn: conn} do
    cases = [
      {
        "acct_mixed_false_unknown",
        %{"charges_enabled" => false},
        "Last stored Stripe snapshot: charges disabled · Unknown · Unknown"
      },
      {
        "acct_mixed_true_unknown",
        %{"charges_enabled" => true},
        "Last stored Stripe snapshot: charges enabled · Unknown · Unknown"
      },
      {"acct_all_observations_missing", %{}, "Last stored Stripe snapshot: unknown"}
    ]

    accounts =
      Enum.map(cases, fn {stripe_account_id, data, expected_readiness} ->
        account = insert_account(%{stripe_account_id: stripe_account_id, data: data})
        {account, expected_readiness}
      end)

    contact_unknown =
      insert_account(%{
        stripe_account_id: "acct_contact_unknown",
        country: nil,
        email: nil,
        data: %{}
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/connect?view=all")
    document = Floki.parse_document!(html)
    headers = Floki.find(document, "thead th") |> Enum.map(&(Floki.text(&1) |> String.trim()))
    readiness_index = Enum.find_index(headers, &(&1 == "Last stored Stripe snapshot readiness"))
    contact_index = Enum.find_index(headers, &(&1 == "Contact"))

    assert readiness_index
    assert contact_index

    Enum.each(accounts, fn {account, expected_readiness} ->
      row = Floki.find(document, "tr[data-row-id='#{account.id}']") |> List.first()
      assert row

      actual_readiness =
        row |> Floki.find("td") |> Enum.at(readiness_index) |> Floki.text() |> String.trim()

      assert actual_readiness == expected_readiness
    end)

    contact_row = Floki.find(document, "tr[data-row-id='#{contact_unknown.id}']") |> List.first()
    assert contact_row

    assert contact_row
           |> Floki.find("td")
           |> Enum.at(contact_index)
           |> Floki.text()
           |> String.trim() == "Contact unavailable"
  end

  test "equal observation timestamps order account rows by stable ID", %{conn: conn} do
    timestamp = ~U[2026-01-01 00:00:00Z]

    insert_account(%{
      id: "00000000-0000-0000-0000-000000000001",
      stripe_account_id: "acct_tie_a",
      inserted_at: timestamp
    })

    insert_account(%{
      id: "00000000-0000-0000-0000-000000000002",
      stripe_account_id: "acct_tie_b",
      inserted_at: timestamp
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/connect?view=all")

    assert :binary.match(html, "acct_tie_b") |> elem(0) <
             :binary.match(html, "acct_tie_a") |> elem(0)
  end

  defp assert_page_header_contract(html, contract) do
    assert html =~ ~s(data-ax-page-header)
    assert html =~ ~s(data-ax-page-title)
    assert html =~ ~s(data-component-group="page-header-actions-breadcrumbs")
    assert html =~ ~s(data-ax-page-filter-toolbar)
    assert_one_h1(html)
    assert html =~ ~s(data-ax-list="#{contract.list_id}")
  end

  defp assert_single_filter_form(html) do
    assert html
           |> Floki.parse_document!()
           |> Floki.find(~s([data-role="filter-form"]))
           |> length() == 1
  end

  defp assert_list_state(html, contract, state) do
    assert html =~ ~s(data-ax-list="#{contract.list_id}")
    assert html =~ ~s(data-ax-state="#{state}")
  end

  defp assert_one_h1(html) do
    assert html |> Floki.parse_document!() |> Floki.find("h1") |> length() == 1
  end

  defp insert_account(attrs) do
    defaults = %{
      owner_type: "User",
      owner_id: Ecto.UUID.generate(),
      type: "standard",
      country: "US",
      email: "owner@example.com",
      data: %{},
      capabilities: %{},
      requirements: %{},
      lock_version: 1
    }

    %Account{}
    |> Account.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end
end
