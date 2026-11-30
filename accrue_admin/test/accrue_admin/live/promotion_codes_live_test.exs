defmodule AccrueAdmin.PromotionCodesLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Coupon, PromotionCode}
  alias AccrueAdmin.Copy
  alias AccrueAdmin.ListContracts
  alias AccrueAdmin.Queries.PromotionCodes
  alias AccrueAdmin.TestRepo

  defmodule SummaryReadFailureSwitch do
    use Agent

    alias Accrue.Billing.PromotionCode

    def start_link(_opts),
      do:
        Agent.start_link(
          fn ->
            %{failing?: false, failures: 0, fail_next_collection?: false, collection_failures: 0}
          end,
          name: __MODULE__
        )

    def fail_reads, do: Agent.update(__MODULE__, &Map.put(&1, :failing?, true))
    def allow_reads, do: Agent.update(__MODULE__, &Map.put(&1, :failing?, false))

    def fail_next_collection_read,
      do: Agent.update(__MODULE__, &Map.put(&1, :fail_next_collection?, true))

    def intercept_read? do
      Agent.get_and_update(__MODULE__, fn
        %{failing?: true} = state -> {true, %{state | failures: state.failures + 1}}
        state -> {false, state}
      end)
    end

    def failures, do: Agent.get(__MODULE__, & &1.failures)

    def failed_collection_reads, do: Agent.get(__MODULE__, & &1.collection_failures)

    def intercept_collection_read?(queryable) do
      query = Ecto.Queryable.to_query(queryable)

      case query.from do
        %Ecto.Query.FromExpr{source: {_table, PromotionCode}} ->
          Agent.get_and_update(__MODULE__, fn state ->
            if state.fail_next_collection? do
              {true,
               %{
                 state
                 | fail_next_collection?: false,
                   collection_failures: state.collection_failures + 1
               }}
            else
              {false, state}
            end
          end)

        _ ->
          false
      end
    end
  end

  defmodule ForwardingRepo do
    alias AccrueAdmin.PromotionCodesLiveTest.SummaryReadFailureSwitch
    alias AccrueAdmin.TestRepo

    def all(queryable, opts \\ []) do
      if SummaryReadFailureSwitch.intercept_collection_read?(queryable) do
        raise DBConnection.ConnectionError, message: "selected promotion-code page read failed"
      end

      TestRepo.all(queryable, opts)
    end

    def one(queryable, opts \\ []), do: TestRepo.one(queryable, opts)
    def get(schema, id, opts \\ []), do: TestRepo.get(schema, id, opts)

    def aggregate(queryable, aggregate, field \\ nil, opts \\ []) do
      if SummaryReadFailureSwitch.intercept_read?() do
        raise DBConnection.ConnectionError,
          message: "selected promotion-code catalog read failed"
      end

      case field do
        nil -> TestRepo.aggregate(queryable, aggregate, opts)
        field -> TestRepo.aggregate(queryable, aggregate, field, opts)
      end
    end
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

    coupon =
      insert_coupon(%{
        name: "Bundle coupon",
        processor_id: "coupon_bundle"
      })

    _active =
      insert_promotion_code(coupon, %{
        code: "BUNDLE10",
        processor_id: "promo_bundle",
        active: true,
        times_redeemed: 3
      })

    _inactive =
      insert_promotion_code(coupon, %{
        code: "BUNDLEOLD",
        processor_id: "promo_bundle_old",
        active: false
      })

    :ok
  end

  test "filters promotion codes independently from coupons", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/promotion-codes?q=BUNDLE&active=true")

    assert html =~ Copy.promotion_codes_index_headline()
    assert html =~ "BUNDLE10"
    assert html =~ "Bundle coupon"
    assert html =~ "/billing/promotion-codes/"
    assert html =~ "/billing/coupons/"
    refute html =~ "BUNDLEOLD"
  end

  test "promotion-code catalog read failure stays mounted and retry preserves scoped filters", %{
    conn: conn
  } do
    start_supervised!(SummaryReadFailureSwitch)
    previous_repo = Application.fetch_env!(:accrue, :repo)
    on_exit(fn -> Application.put_env(:accrue, :repo, previous_repo) end)
    Application.put_env(:accrue, :repo, ForwardingRepo)
    SummaryReadFailureSwitch.fail_reads()

    org_id = Ecto.UUID.generate()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    result =
      try do
        live(
          conn,
          "/billing/promotion-codes?org=allowed-org&active=true&q=BUNDLE&coupon_id=#{TestRepo.get_by!(Coupon, processor_id: "coupon_bundle").id}"
        )
      rescue
        _error -> {:mount_failed, SummaryReadFailureSwitch.failures()}
      end

    assert SummaryReadFailureSwitch.failures() >= 1
    assert {:ok, view, failed_html} = result
    assert failed_html =~ ~s(data-role="unavailable-state")
    assert failed_html =~ ~s(data-role="retry-summary-read")
    assert failed_html =~ "Promotion codes unavailable"
    refute failed_html =~ "selected promotion-code catalog read failed"
    refute failed_html =~ ~s(data-role="empty-state")
    refute failed_html =~ ~s(data-ax-result-count)

    failures_after_mount = SummaryReadFailureSwitch.failures()
    failed_retry_html = view |> element("[data-role='retry-summary-read']") |> render_click()

    assert Floki.find(Floki.parse_document!(failed_retry_html), "[data-role='unavailable-state']") !=
             []

    assert length(
             Floki.find(
               Floki.parse_document!(failed_retry_html),
               "[data-role='retry-summary-read']"
             )
           ) == 1

    refute failed_retry_html =~ ~s(data-role="empty-state")
    refute failed_retry_html =~ ~s(data-ax-result-count)
    assert SummaryReadFailureSwitch.failures() == failures_after_mount + 1

    SummaryReadFailureSwitch.allow_reads()
    recovered_html = view |> element("[data-role='retry-summary-read']") |> render_click()
    recovered_document = Floki.parse_document!(recovered_html)

    assert recovered_html =~ "BUNDLE10"
    refute recovered_html =~ "BUNDLEOLD"
    refute recovered_html =~ ~s(data-role="unavailable-state")

    assert Floki.attribute(Floki.find(recovered_document, "#promotion-codes-filter-q"), "value") ==
             [
               "BUNDLE"
             ]

    assert recovered_document
           |> Floki.find("[data-ax-result-count]")
           |> Enum.map(&(Floki.text(&1) |> String.trim())) == ["Showing 1 promotion code"]
  end

  test "promotion-code first-page row failure uses collection-specific unavailable copy", %{
    conn: conn
  } do
    start_supervised!(SummaryReadFailureSwitch)
    previous_repo = Application.fetch_env!(:accrue, :repo)
    on_exit(fn -> Application.put_env(:accrue, :repo, previous_repo) end)
    Application.put_env(:accrue, :repo, ForwardingRepo)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, _initial_html} = live(conn, "/billing/promotion-codes?view=all")
    SummaryReadFailureSwitch.fail_next_collection_read()
    html = render_patch(view, "/billing/promotion-codes?view=all&q=BUNDLE")

    assert SummaryReadFailureSwitch.failed_collection_reads() == 1
    [table] = Floki.find(Floki.parse_document!(html), "#promotion-codes")
    assert Floki.attribute(table, "data-ax-state") == ["unavailable"]
    assert html =~ "Promotion codes unavailable"
    assert html =~ "Promotion-code records could not be loaded. Try again."
    refute html =~ "History unavailable"
    refute html =~ "This history could not be loaded"
    refute html =~ ~s(data-role="empty-state")
    refute html =~ ~s(data-ax-result-count)
  end

  test "catalog totals describe stored code populations independently of result state", %{
    conn: conn
  } do
    coupon = TestRepo.get_by!(Coupon, processor_id: "coupon_bundle")

    insert_promotion_code(coupon, %{
      code: "FAR FUTURE OFFER",
      processor_id: "promo_far_future",
      active: false,
      expires_at: ~U[2035-01-01 00:00:00Z]
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live(conn, "/billing/promotion-codes?view=all&active=true&q=BUNDLE")

    filtered_document = Floki.parse_document!(filtered_html)
    [catalog] = Floki.find(filtered_document, "dl.ax-stat-strip")
    assert Floki.attribute(catalog, "aria-label") == ["Catalog totals"]

    catalog_totals =
      catalog
      |> Floki.find(".ax-stat")
      |> Enum.map(fn stat ->
        label = stat |> Floki.find("dt") |> Floki.text() |> String.trim()
        value = stat |> Floki.find("dd") |> Floki.text() |> String.trim()
        {label, value}
      end)

    assert catalog_totals == [
             {"All catalog promotion codes", "3"},
             {"Codes marked active", "1"},
             {"Codes with an expiry not in the past", "1"}
           ]

    assert filtered_document
           |> Floki.find("[data-ax-result-count]")
           |> Enum.map(fn node -> node |> Floki.text() |> String.trim() end) == [
             "Showing 1 promotion code"
           ]

    refute filtered_html =~ "1 promotion code loaded"
    refute filtered_html =~ "End of list"

    filtered_empty_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, filtered_empty_html} =
             live(
               filtered_empty_conn,
               "/billing/promotion-codes?view=all&active=true&q=___no_matching_code___"
             )

    assert filtered_empty_html =~ ~s(data-ax-state="filtered-empty")
    assert filtered_empty_html =~ ~s(data-ax-clear-all)
    refute filtered_empty_html =~ "Showing 0 promotion codes"
    assert filtered_empty_html =~ ~s(aria-label="Catalog totals")

    insert_promotion_code(coupon, %{
      code: "Boundary redemption",
      processor_id: "promo_boundary_redemptions",
      active: true,
      times_redeemed: 0,
      max_redemptions: 0
    })

    insert_promotion_code(coupon, %{
      code: String.duplicate("RIVERSIDE-DENTAL-", 4),
      processor_id: "promo_long_content",
      active: false
    })

    stress_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, stress_html} =
             live(stress_conn, "/billing/promotion-codes?view=all")

    stress_document = Floki.parse_document!(stress_html)

    assert stress_document
           |> Floki.find("[data-ax-result-count]")
           |> Enum.map(fn node -> node |> Floki.text() |> String.trim() end) == [
             "Showing 5 promotion codes"
           ]

    refute stress_html =~ "5 promotion codes loaded"
    refute stress_html =~ "End of list"

    {loading_key, loading_value} = ListContracts.loading_fixture()

    loading_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, "/billing/promotion-codes?#{loading_key}=#{loading_value}")

    assert loading_html =~ ~s(data-role="loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ "Loading promotion codes."
    refute loading_html =~ "Showing 0 promotion codes"

    TestRepo.delete_all(PromotionCode)

    insert_promotion_code(coupon, %{
      code: "INACTIVE ONLY",
      processor_id: "promo_inactive_only",
      active: false
    })

    queue_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, queue_html} = live(queue_conn, "/billing/promotion-codes?active=true")
    assert queue_html =~ ~s(data-ax-empty-reason="queue")
    assert queue_html =~ "View all promotion codes"
    refute queue_html =~ "Showing 0 promotion codes"

    queue_totals =
      queue_html
      |> Floki.parse_document!()
      |> Floki.find(".ax-stat")
      |> Enum.map(fn stat -> stat |> Floki.find("dd") |> Floki.text() |> String.trim() end)

    assert queue_totals == ["1", "0", "0"]

    TestRepo.delete_all(PromotionCode)
    TestRepo.delete_all(Coupon)

    first_run_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, first_run_html} =
             live(first_run_conn, "/billing/promotion-codes?view=all")

    assert first_run_html =~ "No promotion codes yet."
    refute first_run_html =~ ~s(aria-label="Catalog totals")
    refute first_run_html =~ "Showing 0 promotion codes"
  end

  test "mounted promotion-code filters preserve history, All view, and Coupon ID context", %{
    conn: conn
  } do
    coupon = TestRepo.get_by!(Coupon, processor_id: "coupon_bundle")
    org_id = Ecto.UUID.generate()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, view, html} =
             live(
               conn,
               "/billing/promotion-codes?org=allowed-org&view=all&active=true&coupon_id=#{coupon.id}&q=BUNDLE"
             )

    assert html =~ "BUNDLE10"
    refute html =~ "BUNDLEOLD"

    promotion_code_form = element(view, "[data-role='filter-form']")

    html =
      render_change(promotion_code_form, %{
        "_target" => ["q"],
        "_csrf_token" => "transport-csrf",
        "_unused_coupon_id" => "stale-transport-value",
        "q" => "BUNDLE10",
        "active" => "true",
        "coupon_id" => coupon.id,
        "view" => "all"
      })

    q_patch = assert_patch_kind(view, :replace)
    q_params = q_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert q_params == %{
             "org" => "allowed-org",
             "view" => "all",
             "active" => "true",
             "coupon_id" => coupon.id,
             "q" => "BUNDLE10"
           }

    refute Map.has_key?(q_params, "_target")
    refute Map.has_key?(q_params, "_csrf_token")
    refute Map.has_key?(q_params, "_unused_coupon_id")
    assert html =~ "BUNDLE10"
    refute html =~ "BUNDLEOLD"

    document = Floki.parse_document!(html)
    [query] = Floki.find(document, "#promotion-codes-filter-q")
    assert Floki.attribute(query, "value") == ["BUNDLE10"]
    [coupon_id] = Floki.find(document, "#promotion-codes-filter-coupon_id")
    assert Floki.attribute(coupon_id, "value") == [coupon.id]

    selected_activity =
      document
      |> Floki.find("[role='radiogroup'] input[type='radio'][checked]")
      |> hd()

    assert Floki.attribute(selected_activity, "value") == ["true"]
    [view_input] = Floki.find(document, "input[name='view']")
    assert Floki.attribute(view_input, "value") == ["all"]

    html =
      render_change(promotion_code_form, %{
        "_target" => ["active"],
        "_csrf_token" => "transport-csrf",
        "q" => "BUNDLE",
        "active" => "false",
        "coupon_id" => coupon.id,
        "view" => "all"
      })

    activity_patch = assert_patch_kind(view, :push)
    activity_params = activity_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert activity_params["org"] == "allowed-org"
    assert activity_params["view"] == "all"
    assert activity_params["q"] == "BUNDLE"
    assert activity_params["active"] == "false"
    assert activity_params["coupon_id"] == coupon.id
    assert html =~ "BUNDLEOLD"
    refute html =~ "BUNDLE10"

    selected_activity =
      html
      |> Floki.parse_document!()
      |> Floki.find("[role='radiogroup'] input[type='radio'][checked]")
      |> hd()

    assert Floki.attribute(selected_activity, "value") == ["false"]

    html =
      render_submit(promotion_code_form, %{
        "q" => "BUNDLEOLD",
        "active" => "false",
        "coupon_id" => coupon.id,
        "view" => "all"
      })

    submit_patch = assert_patch_kind(view, :push)
    submit_params = submit_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert submit_params["org"] == "allowed-org"
    assert submit_params["view"] == "all"
    assert submit_params["q"] == "BUNDLEOLD"
    assert submit_params["active"] == "false"
    assert submit_params["coupon_id"] == coupon.id
    assert html =~ "BUNDLEOLD"
    refute html =~ "BUNDLE10"
  end

  test "filtered promotion code links retain q, activity, parent and all lens context", %{
    conn: conn
  } do
    coupon = TestRepo.get_by!(Coupon, processor_id: "coupon_bundle")
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/promotion-codes?view=all&q=BUNDLE&active=true&coupon_id=#{coupon.id}"
             )

    assert html =~ "BUNDLE10"
    refute html =~ "BUNDLEOLD"

    href =
      html
      |> Floki.parse_document!()
      |> Floki.find("a")
      |> Enum.find(&(Floki.text(&1) == "BUNDLE10"))
      |> Floki.attribute("href")
      |> hd()

    return_to =
      href |> URI.parse() |> then(&URI.decode_query(&1.query)) |> Map.fetch!("return_to")

    assert URI.decode_query(URI.parse(return_to).query) == %{
             "view" => "all",
             "q" => "BUNDLE",
             "active" => "true",
             "coupon_id" => coupon.id
           }
  end

  test "renders Promotion codes through PageHeader with the Phase 197 LIST chrome", %{
    conn: conn
  } do
    contract = ListContracts.fetch!(:promotion_codes)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route <> "?view=all")

    assert_page_header_contract(html, contract)
    assert html =~ contract.page_header.title
    refute html =~ "Review customer-facing codes tied to coupons."
    assert_single_filter_form(html)
  end

  test "bare promotion codes route represents the Active codes default lens", %{conn: conn} do
    contract = ListContracts.fetch!(:promotion_codes)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route)

    assert html =~ ~s(data-ax-filter-chips)
    assert html =~ contract.default_lens.label
    assert html =~ "All promotion codes"
    assert html =~ ~s(data-ax-result-count)
    assert html =~ "Showing"
    assert html =~ "promotion codes"
    assert html =~ ~s(data-ax-clear-all)
  end

  test "promotion-code clear-all routes to All while preserving organization scope", %{conn: conn} do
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
             live(conn, "/billing/promotion-codes?org=allowed-org&active=true&q=BUNDLE")

    assert html =~ ~s(data-ax-clear-all)
    assert html =~ ~s(href="/billing/promotion-codes?org=allowed-org&amp;view=all")
    refute html =~ "active=true"
    refute html =~ "q=BUNDLE"
  end

  test "distinguishes promotion-code populated, first-run-empty, filtered-empty, queue-empty, and loading states",
       %{conn: conn} do
    contract = ListContracts.fetch!(:promotion_codes)
    {loading_key, loading_value} = ListContracts.loading_fixture()

    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, populated_html} = live(populated_conn, contract.route <> "?view=all")
    assert_list_state(populated_html, contract, "populated")
    assert populated_html =~ "BUNDLE10"

    TestRepo.delete_all(PromotionCode)
    TestRepo.delete_all(Coupon)

    first_run_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, first_run_html} =
             live(first_run_conn, contract.route <> "?view=all")

    assert_list_state(first_run_html, contract, "first-run-empty")
    assert first_run_html =~ contract.states.first_run_empty
    refute first_run_html =~ ~s(data-ax-clear-all)

    coupon =
      insert_coupon(%{
        name: "Inactive coupon",
        processor_id: "coupon_inactive_only"
      })

    insert_promotion_code(coupon, %{
      code: "INACTIVEONLY",
      processor_id: "promo_inactive_only",
      active: false
    })

    {queue_conn, org_slug} = scoped_admin_conn()

    assert {:ok, _view, queue_html} =
             live(queue_conn, contract.route <> "?org=#{org_slug}&active=true")

    assert_empty_recovery(
      queue_html,
      contract,
      "queue",
      contract.states.queue_empty,
      "View all promotion codes",
      contract.route <> "?org=#{org_slug}&view=all",
      "Showing 0 promotion codes"
    )

    {filtered_conn, org_slug} = scoped_admin_conn()

    assert {:ok, _view, filtered_html} =
             live(
               filtered_conn,
               contract.route <> "?org=#{org_slug}&view=all&q=___phase197_no_code___"
             )

    assert_empty_recovery(
      filtered_html,
      contract,
      "filter",
      contract.states.filtered_empty,
      "Reset filters",
      contract.route <> "?org=#{org_slug}",
      "Showing 0 promotion codes"
    )

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, contract.route <> "?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, contract, "loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ contract.states.loading
  end

  test "prioritizes promotion-code identity, state, value, time, and signals before raw ids", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/promotion-codes?view=all")

    assert_table_headings_in_order(html, [
      "Promotion code",
      "Status",
      "Coupon",
      "Expires",
      "Redemptions"
    ])

    identity =
      html
      |> Floki.parse_document!()
      |> Floki.find("tbody > tr[data-row-id] .ax-data-table-identity")
      |> Floki.text()

    assert identity =~ "BUNDLE10"
    assert identity =~ "promo_bundle"
  end

  test "promotion-code rows confirm the joined parent and label compact redemption facts", %{
    conn: conn
  } do
    coupon = TestRepo.get_by!(Coupon, processor_id: "coupon_bundle")

    filter =
      PromotionCodes.decode_filter(%{
        "q" => "BUNDLE10",
        "active" => "true",
        "coupon_id" => coupon.id
      })

    {[row], nil} = PromotionCodes.list(filter: filter)

    assert Map.get(row, :joined_coupon_id) == coupon.id

    capped_code =
      insert_promotion_code(coupon, %{
        code: "CARD-BUNDLE",
        processor_id: "promo_card_bundle",
        active: true,
        times_redeemed: 3,
        max_redemptions: 5
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/promotion-codes?view=all&q=CARD-BUNDLE&active=true&coupon_id=#{coupon.id}"
             )

    [card] =
      html
      |> Floki.parse_document!()
      |> Floki.find("article.ax-data-table-card[data-row-id='#{capped_code.id}']")

    card_fields =
      card
      |> Floki.find(".ax-data-table-card-fields > .ax-data-table-card-field")
      |> Map.new(fn field ->
        label = field |> Floki.find("dt") |> Floki.text() |> String.trim()
        value = field |> Floki.find("dd") |> Floki.text() |> String.trim()
        {label, value}
      end)

    assert card_fields["Redemption count"] == "3"
    assert card_fields["Redemption limit"] == "5 max"
  end

  defp insert_coupon(attrs) do
    defaults = %{
      processor: "stripe",
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %Coupon{}
    |> Coupon.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp insert_promotion_code(coupon, attrs) do
    defaults = %{
      processor: "stripe",
      coupon_id: coupon.id,
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %PromotionCode{}
    |> PromotionCode.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp assert_patch_kind(view, expected_kind) do
    {ref, topic, _proxy_pid} = view.proxy

    assert_receive {^ref, {:patch, ^topic, %{to: to, kind: ^expected_kind}}}

    to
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

  defp assert_empty_recovery(
         html,
         contract,
         reason,
         state_copy,
         action_label,
         action_href,
         zero_copy
       ) do
    document = Floki.parse_document!(html)
    [table] = Floki.find(document, "section[data-ax-list='#{contract.list_id}']")
    assert Floki.attribute(table, "data-ax-state") == ["filtered-empty"]
    assert Floki.attribute(table, "data-ax-empty-reason") == [reason]

    [empty] = Floki.find(table, "[data-role='empty-state']")
    assert Floki.text(empty) =~ state_copy
    assert length(Floki.find(empty, ".ax-empty-title")) == 1
    assert length(Floki.find(empty, ".ax-empty-copy")) == 1
    assert Floki.find(document, "[data-ax-result-count]") == []

    [action] = Floki.find(empty, "[data-role='clear-filters']")
    assert Floki.text(action) |> String.trim() == action_label
    assert Floki.attribute(action, "href") == [action_href]
    refute html =~ zero_copy
  end

  defp scoped_admin_conn do
    org_id = Ecto.UUID.generate()

    conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(),
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    {conn, "allowed-org"}
  end

  defp assert_list_state(html, contract, state) do
    assert html =~ ~s(data-ax-list="#{contract.list_id}")
    assert html =~ ~s(data-ax-state="#{state}")
  end

  defp assert_one_h1(html) do
    assert html |> Floki.parse_document!() |> Floki.find("h1") |> length() == 1
  end

  defp assert_table_headings_in_order(html, labels) do
    text =
      html
      |> Floki.parse_document!()
      |> Floki.find("th")
      |> Enum.map_join(" ", &Floki.text/1)

    assert_in_order(text, labels)
  end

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
