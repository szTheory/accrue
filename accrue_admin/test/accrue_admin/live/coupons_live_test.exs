defmodule AccrueAdmin.CouponsLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Coupon, PromotionCode}
  alias AccrueAdmin.Copy
  alias AccrueAdmin.ListContracts
  alias AccrueAdmin.TestRepo

  defmodule SummaryReadFailureSwitch do
    use Agent

    alias Accrue.Billing.Coupon

    def start_link(_opts),
      do:
        Agent.start_link(
          fn ->
            %{
              failing?: false,
              failures: 0,
              fail_next_collection?: false,
              collection_failures: 0,
              collection_queries: []
            }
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

    def collection_queries, do: Agent.get(__MODULE__, &Enum.reverse(&1.collection_queries))

    def intercept_collection_read?(queryable) do
      query = Ecto.Queryable.to_query(queryable)

      case query.from do
        %Ecto.Query.FromExpr{source: {_table, Coupon}} ->
          Agent.get_and_update(__MODULE__, fn state ->
            next_state = %{state | collection_queries: [query | state.collection_queries]}

            if state.fail_next_collection? do
              {true,
               %{
                 next_state
                 | fail_next_collection?: false,
                   collection_failures: state.collection_failures + 1
               }}
            else
              {false, next_state}
            end
          end)

        _ ->
          false
      end
    end
  end

  defmodule ForwardingRepo do
    alias AccrueAdmin.CouponsLiveTest.SummaryReadFailureSwitch
    alias AccrueAdmin.TestRepo

    def all(queryable, opts \\ []) do
      if SummaryReadFailureSwitch.intercept_collection_read?(queryable) do
        raise DBConnection.ConnectionError, message: "selected coupon page read failed"
      end

      TestRepo.all(queryable, opts)
    end

    def one(queryable, opts \\ []), do: TestRepo.one(queryable, opts)
    def get(schema, id, opts \\ []), do: TestRepo.get(schema, id, opts)

    def aggregate(queryable, aggregate, field \\ nil, opts \\ []) do
      if SummaryReadFailureSwitch.intercept_read?() do
        raise DBConnection.ConnectionError, message: "selected coupon catalog read failed"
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
        name: "Spring 25",
        processor_id: "coupon_spring",
        percent_off: Decimal.new("25"),
        valid: true,
        times_redeemed: 4
      })

    _promotion_code =
      insert_promotion_code(coupon, %{
        code: "SPRING25",
        processor_id: "promo_spring",
        active: true
      })

    _other_coupon =
      insert_coupon(%{
        name: "Expired Deal",
        processor_id: "coupon_expired",
        valid: false
      })

    :ok
  end

  test "filters coupon rows and links to the dedicated promotion-code surface", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/coupons?q=Spring&valid=true")

    assert html =~ Copy.coupon_index_headline()
    assert html =~ "Spring 25"
    assert html =~ Copy.coupon_kpi_label_promotion_codes()
    assert html =~ "/billing/coupons/"
    assert html =~ "/billing/promotion-codes"
    refute html =~ "Expired Deal"
  end

  test "coupon catalog read failure stays mounted and retry preserves scoped filters", %{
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
        live(conn, "/billing/coupons?org=allowed-org&valid=true&q=Spring")
      rescue
        _error -> {:mount_failed, SummaryReadFailureSwitch.failures()}
      end

    assert SummaryReadFailureSwitch.failures() >= 1
    assert {:ok, view, failed_html} = result
    assert failed_html =~ ~s(data-role="unavailable-state")
    assert failed_html =~ ~s(data-role="retry-summary-read")
    assert failed_html =~ "Coupons unavailable"
    refute failed_html =~ "selected coupon catalog read failed"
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
           ) ==
             1

    refute failed_retry_html =~ ~s(data-role="empty-state")
    refute failed_retry_html =~ ~s(data-ax-result-count)
    assert SummaryReadFailureSwitch.failures() == failures_after_mount + 1

    SummaryReadFailureSwitch.allow_reads()
    recovered_html = view |> element("[data-role='retry-summary-read']") |> render_click()
    recovered_document = Floki.parse_document!(recovered_html)

    assert recovered_html =~ "Spring 25"
    refute recovered_html =~ "Expired Deal"
    refute recovered_html =~ ~s(data-role="unavailable-state")

    assert Floki.attribute(Floki.find(recovered_document, "#coupons-filter-q"), "value") == [
             "Spring"
           ]

    assert recovered_document
           |> Floki.find("[data-ax-result-count]")
           |> Enum.map(&(Floki.text(&1) |> String.trim())) == ["Showing 1 coupon"]
  end

  test "coupon first-page row failure uses collection-specific unavailable copy", %{conn: conn} do
    start_supervised!(SummaryReadFailureSwitch)
    previous_repo = Application.fetch_env!(:accrue, :repo)
    on_exit(fn -> Application.put_env(:accrue, :repo, previous_repo) end)
    Application.put_env(:accrue, :repo, ForwardingRepo)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, _initial_html} = live(conn, "/billing/coupons?view=all")
    SummaryReadFailureSwitch.fail_next_collection_read()
    html = render_patch(view, "/billing/coupons?view=all&q=Spring")

    assert SummaryReadFailureSwitch.failed_collection_reads() == 1
    [table] = Floki.find(Floki.parse_document!(html), "#coupons")
    assert Floki.attribute(table, "data-ax-state") == ["unavailable"]
    assert html =~ "Coupons unavailable"
    assert html =~ "Coupon records could not be loaded. Try again."
    refute html =~ "History unavailable"
    refute html =~ "This history could not be loaded"
    refute html =~ ~s(data-role="empty-state")
    refute html =~ ~s(data-ax-result-count)
  end

  test "coupon cursor retry uses the same filtered page and appends each row once", %{conn: conn} do
    start_supervised!(SummaryReadFailureSwitch)
    previous_repo = Application.fetch_env!(:accrue, :repo)
    on_exit(fn -> Application.put_env(:accrue, :repo, previous_repo) end)
    Application.put_env(:accrue, :repo, ForwardingRepo)

    TestRepo.delete_all(PromotionCode)
    TestRepo.delete_all(Coupon)

    for index <- 1..26 do
      insert_coupon(%{
        name: "Cursor recovery #{index}",
        processor_id: "coupon_cursor_recovery_#{index}",
        valid: true
      })
    end

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, first_page_html} =
             live(conn, "/billing/coupons?view=all&q=Cursor+recovery")

    row_ids = fn html ->
      html
      |> Floki.parse_document!()
      |> Floki.find("section[data-ax-list='coupons'] table tbody tr[data-row-id]")
      |> Enum.map(&(Floki.attribute(&1, "data-row-id") |> List.first()))
    end

    first_page_ids = row_ids.(first_page_html)
    first_page_queries = SummaryReadFailureSwitch.collection_queries()
    assert length(first_page_ids) == 25
    assert length(Enum.uniq(first_page_ids)) == 25
    assert first_page_html =~ "Showing 25 coupons"
    assert first_page_queries != []
    assert first_page_html =~ "Cursor recovery"
    refute first_page_html =~ "Spring 25"

    SummaryReadFailureSwitch.fail_next_collection_read()
    partial_html = view |> element("[data-role='load-more']") |> render_click()
    partial_document = Floki.parse_document!(partial_html)

    assert Floki.find(partial_document, "[data-role='partial-read-error']") != []
    assert Floki.find(partial_document, "[data-role='partial-read-error'][role='alert']") != []
    assert row_ids.(partial_html) == first_page_ids
    assert SummaryReadFailureSwitch.failed_collection_reads() == 1

    queries_after_failure = SummaryReadFailureSwitch.collection_queries()
    assert length(queries_after_failure) == length(first_page_queries) + 1
    failed_page_query = List.last(queries_after_failure)

    recovered_html = view |> element("[data-role='retry-read']") |> render_click()
    recovered_document = Floki.parse_document!(recovered_html)
    queries_after_retry = SummaryReadFailureSwitch.collection_queries()
    retry_query = List.last(queries_after_retry)
    recovered_ids = row_ids.(recovered_html)

    assert length(queries_after_retry) == length(queries_after_failure) + 1
    assert failed_page_query.wheres == retry_query.wheres
    assert failed_page_query.limit == retry_query.limit
    assert length(recovered_ids) == 26
    assert length(Enum.uniq(recovered_ids)) == 26
    assert Floki.find(recovered_document, "[data-role='partial-read-error']") == []

    assert Floki.find(
             recovered_document,
             "section[data-ax-list='coupons'][data-ax-state='populated']"
           ) != []

    assert recovered_document
           |> Floki.find("[data-ax-result-count]")
           |> Enum.map(&(Floki.text(&1) |> String.trim())) == ["Showing 26 coupons"]
  end

  test "catalog totals stay distinct from resolved coupon results and useful zeros", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, filtered_html} = live(conn, "/billing/coupons?view=all&q=Spring")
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
             {"All catalog coupons", "2"},
             {"Coupons marked valid locally", "1"},
             {"Catalog promotion codes", "1"}
           ]

    assert filtered_document
           |> Floki.find("[data-ax-result-count]")
           |> Enum.map(fn node -> node |> Floki.text() |> String.trim() end) == [
             "Showing 1 coupon"
           ]

    refute filtered_html =~ "1 coupon loaded"
    refute filtered_html =~ "End of list"

    filtered_empty_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, filtered_empty_html} =
             live(filtered_empty_conn, "/billing/coupons?view=all&q=___no_matching_coupon___")

    filtered_empty_document = Floki.parse_document!(filtered_empty_html)
    assert filtered_empty_html =~ ~s(data-ax-state="filtered-empty")
    assert filtered_empty_html =~ ~s(data-ax-clear-all)
    refute filtered_empty_html =~ "Showing 0 coupons"
    assert Floki.find(filtered_empty_document, "dl.ax-stat-strip") != []

    insert_coupon(%{name: "Boundary coupon", processor_id: "coupon_boundary", valid: false})
    insert_coupon(%{name: "Shared offer", processor_id: "coupon_duplicate_one", valid: true})
    insert_coupon(%{name: "Shared offer", processor_id: "coupon_duplicate_two", valid: false})

    insert_coupon(%{
      name: String.duplicate("Riverside Dental seasonal discount ", 4),
      processor_id: "coupon_long",
      valid: true
    })

    stress_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, stress_html} = live(stress_conn, "/billing/coupons?view=all")
    stress_document = Floki.parse_document!(stress_html)

    assert stress_document
           |> Floki.find("[data-ax-result-count]")
           |> Enum.map(fn node -> node |> Floki.text() |> String.trim() end) == [
             "Showing 6 coupons"
           ]

    refute stress_html =~ "6 coupons loaded"
    refute stress_html =~ "End of list"

    TestRepo.delete_all(PromotionCode)
    TestRepo.delete_all(Coupon)

    first_run_conn =
      Phoenix.ConnTest.build_conn() |> Phoenix.ConnTest.init_test_session(admin_token: "admin")

    assert {:ok, _view, first_run_html} = live(first_run_conn, "/billing/coupons?view=all")
    assert first_run_html =~ "No coupons yet."
    refute first_run_html =~ ~s(aria-label="Catalog totals")
    refute first_run_html =~ "Showing 0 coupons"
  end

  test "mounted coupon filters preserve search history and validity All semantics", %{conn: conn} do
    org_id = Ecto.UUID.generate()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, view, html} =
             live(conn, "/billing/coupons?org=allowed-org&valid=true&q=Spring")

    assert html =~ "Spring 25"
    refute html =~ "Expired Deal"

    coupon_form = element(view, "[data-role='filter-form']")

    html =
      render_change(coupon_form, %{
        "_target" => ["q"],
        "_csrf_token" => "transport-csrf",
        "_unused_valid" => "false",
        "q" => "Spring 25",
        "valid" => "true"
      })

    q_patch = assert_patch_kind(view, :replace)
    q_params = q_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert q_params == %{
             "org" => "allowed-org",
             "valid" => "true",
             "q" => "Spring 25"
           }

    refute Map.has_key?(q_params, "_target")
    refute Map.has_key?(q_params, "_csrf_token")
    refute Map.has_key?(q_params, "_unused_valid")
    assert html =~ "Spring 25"
    refute html =~ "Expired Deal"

    document = Floki.parse_document!(html)
    [query] = Floki.find(document, "#coupons-filter-q")
    assert Floki.attribute(query, "value") == ["Spring 25"]

    selected_validity =
      document
      |> Floki.find("[role='radiogroup'] input[type='radio'][checked]")
      |> hd()

    assert Floki.attribute(selected_validity, "value") == ["true"]

    html =
      render_change(coupon_form, %{
        "_target" => ["valid"],
        "_csrf_token" => "transport-csrf",
        "q" => "Expired",
        "valid" => "false"
      })

    validity_patch = assert_patch_kind(view, :push)
    validity_params = validity_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert validity_params["org"] == "allowed-org"
    assert validity_params["q"] == "Expired"
    assert validity_params["valid"] == "false"
    refute Map.has_key?(validity_params, "view")
    refute Map.has_key?(validity_params, "_unused_valid")
    assert html =~ "Expired Deal"
    refute html =~ "Spring 25"

    selected_validity =
      html
      |> Floki.parse_document!()
      |> Floki.find("[role='radiogroup'] input[type='radio'][checked]")
      |> hd()

    assert Floki.attribute(selected_validity, "value") == ["false"]

    html =
      render_change(coupon_form, %{
        "_target" => ["valid"],
        "_csrf_token" => "transport-csrf",
        "q" => "Expired",
        "valid" => ""
      })

    all_patch = assert_patch_kind(view, :push)
    all_params = all_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert all_params == %{"org" => "allowed-org", "view" => "all", "q" => "Expired"}
    assert html =~ "Expired Deal"
    refute html =~ "Spring 25"

    selected_validity =
      html
      |> Floki.parse_document!()
      |> Floki.find("[role='radiogroup'] input[type='radio'][checked]")
      |> hd()

    assert Floki.attribute(selected_validity, "value") == [""]

    html =
      render_submit(coupon_form, %{
        "q" => "Expired Deal",
        "valid" => ""
      })

    submit_patch = assert_patch_kind(view, :push)
    submit_params = submit_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert submit_params == %{"org" => "allowed-org", "view" => "all", "q" => "Expired Deal"}
    assert html =~ "Expired Deal"
    refute html =~ "Spring 25"
  end

  test "coupon identity exposes the full processor ID through a copy action", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/coupons?view=all")
    document = Floki.parse_document!(html)
    row = Floki.find(document, "tr[data-row-id]") |> Enum.find(&(Floki.text(&1) =~ "Spring 25"))

    assert row

    assert length(
             Floki.find(
               row,
               "[data-clipboard-text='coupon_spring'][aria-label='Copy coupon processor ID'][data-clipboard-label='coupon processor ID']"
             )
           ) == 1

    card =
      Floki.find(document, ".ax-data-table-card")
      |> Enum.find(&(Floki.text(&1) =~ "coupon_spring"))

    assert card

    assert length(
             Floki.find(
               card,
               "[data-clipboard-text='coupon_spring'][aria-label='Copy coupon processor ID'][data-clipboard-label='coupon processor ID']"
             )
           ) == 1

    assert length(Floki.find(card, "[data-clipboard-text]")) == 1
  end

  test "unnamed coupons keep a neutral identity and label the copied identifier", %{conn: conn} do
    processor_coupon =
      insert_coupon(%{
        name: nil,
        processor_id: "coupon_unnamed_identity",
        valid: true
      })

    local_coupon =
      insert_coupon(%{
        name: nil,
        processor_id: nil,
        valid: true
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/coupons?view=all")
    document = Floki.parse_document!(html)

    for coupon <- [processor_coupon, local_coupon] do
      [row] = Floki.find(document, "tr[data-row-id='#{coupon.id}']")
      assert row |> Floki.find(".ax-data-table-identity-primary") |> Floki.text() == "Coupon"
    end

    [processor_row] = Floki.find(document, "tr[data-row-id='#{processor_coupon.id}']")

    assert length(
             Floki.find(
               processor_row,
               "[data-clipboard-text='coupon_unnamed_identity'][aria-label='Copy coupon processor ID'][data-clipboard-label='coupon processor ID']"
             )
           ) == 1

    [local_row] = Floki.find(document, "tr[data-row-id='#{local_coupon.id}']")

    assert length(
             Floki.find(
               local_row,
               "[data-clipboard-text='#{local_coupon.id}'][aria-label='Copy local coupon ID'][data-clipboard-label='local coupon ID']"
             )
           ) == 1

    for coupon <- [processor_coupon, local_coupon] do
      detail_conn =
        Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

      assert {:ok, _detail_view, detail_html} = live(detail_conn, "/billing/coupons/#{coupon.id}")
      detail_document = Floki.parse_document!(detail_html)
      assert detail_document |> Floki.find("h1") |> Enum.map(&Floki.text/1) == ["Coupon"]
    end
  end

  test "filter patches keep the coupon name, ID, and detail link in agreement", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/coupons?view=all")
    html = render_patch(view, "/billing/coupons?q=Spring&valid=true")
    document = Floki.parse_document!(html)
    [row] = Floki.find(document, "tr[data-row-id]")
    [record_id] = Floki.attribute(row, "data-row-id")
    assert row |> Floki.find(".ax-data-table-identity-primary") |> Floki.text() == "Spring 25"

    assert row |> Floki.find("[data-clipboard-text]") |> Floki.attribute("data-clipboard-text") ==
             ["coupon_spring"]

    [href] = row |> Floki.find(".ax-data-table-identity-primary a") |> Floki.attribute("href")
    assert href =~ "/coupons/#{record_id}?"
    assert href =~ URI.encode_www_form("/billing/coupons?q=Spring&valid=true")
  end

  test "coupon detail links retain the validated query and validity lens", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/coupons?q=Spring&valid=true")

    href =
      html
      |> Floki.parse_document!()
      |> Floki.find("a")
      |> Enum.find(&(Floki.text(&1) == "Spring 25"))
      |> Floki.attribute("href")
      |> hd()

    return_to =
      href |> URI.parse() |> then(&URI.decode_query(&1.query)) |> Map.fetch!("return_to")

    assert return_to =~ "/billing/coupons?q=Spring&valid=true"
  end

  test "renders Coupons through PageHeader with the Phase 197 LIST chrome", %{conn: conn} do
    contract = ListContracts.fetch!(:coupons)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route <> "?view=all")

    assert_page_header_contract(html, contract)
    assert html =~ contract.page_header.title
    refute html =~ "Review stored terms and recorded validity for each coupon."
    assert_single_filter_form(html)
  end

  test "bare coupons route represents the Valid coupons default lens", %{conn: conn} do
    contract = ListContracts.fetch!(:coupons)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route)

    assert html =~ ~s(data-ax-filter-chips)

    assert html
           |> Floki.parse_document!()
           |> Floki.find("[role='radiogroup'] input[type='radio'][value='true'][checked]")
           |> length() == 1

    assert html =~ ~s(data-ax-result-count)
    assert html =~ "Showing"
    assert html =~ "coupons"
    assert html =~ ~s(data-ax-clear-all)
  end

  test "All and Valid coupon lenses each expose one selected state", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, valid_html} = live(conn, "/billing/coupons")

    valid_options =
      Floki.parse_document!(valid_html) |> Floki.find("[role='radiogroup'] input[type='radio']")

    assert Enum.count(valid_options, &(Floki.attribute(&1, "checked") != [])) == 1
    valid = Enum.find(valid_options, &(Floki.attribute(&1, "value") == ["true"]))
    assert Floki.attribute(valid, "checked") != []

    assert {:ok, _view, all_html} = live(conn, "/billing/coupons?view=all")

    all_options =
      Floki.parse_document!(all_html) |> Floki.find("[role='radiogroup'] input[type='radio']")

    assert Enum.count(all_options, &(Floki.attribute(&1, "checked") != [])) == 1
    all = Enum.find(all_options, &(Floki.attribute(&1, "value") == [""]))
    assert Floki.attribute(all, "checked") != []
  end

  test "coupon reset restores its default view while preserving organization scope", %{conn: conn} do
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
             live(conn, "/billing/coupons?org=allowed-org&valid=true&q=Spring")

    assert html =~ ~s(data-ax-clear-all)
    document = Floki.parse_document!(html)

    assert Floki.attribute(Floki.find(document, "[data-ax-clear-all]"), "href") == [
             "/billing/coupons?org=allowed-org"
           ]

    refute html =~ "valid=true"
    refute html =~ "q=Spring"
  end

  test "distinguishes coupon populated, first-run-empty, filtered-empty, queue-empty, and loading states",
       %{conn: conn} do
    contract = ListContracts.fetch!(:coupons)
    {loading_key, loading_value} = ListContracts.loading_fixture()

    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, populated_html} = live(populated_conn, contract.route <> "?view=all")
    assert_list_state(populated_html, contract, "populated")
    assert populated_html =~ "Spring 25"

    TestRepo.delete_all(PromotionCode)
    TestRepo.delete_all(Coupon)

    first_run_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, first_run_html} =
             live(first_run_conn, contract.route <> "?view=all")

    assert_list_state(first_run_html, contract, "first-run-empty")
    assert first_run_html =~ contract.states.first_run_empty
    refute first_run_html =~ ~s(data-ax-clear-all)

    insert_coupon(%{
      name: "Invalid only",
      processor_id: "coupon_invalid_only",
      valid: false
    })

    {queue_conn, org_slug} = scoped_admin_conn()

    assert {:ok, _view, queue_html} =
             live(queue_conn, contract.route <> "?org=#{org_slug}&valid=true")

    assert_empty_recovery(
      queue_html,
      contract,
      "queue",
      contract.states.queue_empty,
      "View all coupons",
      contract.route <> "?org=#{org_slug}&view=all",
      "Showing 0 coupons"
    )

    {filtered_conn, org_slug} = scoped_admin_conn()

    assert {:ok, _view, filtered_html} =
             live(
               filtered_conn,
               contract.route <> "?org=#{org_slug}&view=all&q=___phase197_no_coupon___"
             )

    assert_empty_recovery(
      filtered_html,
      contract,
      "filter",
      contract.states.filtered_empty,
      "Reset filters",
      contract.route <> "?org=#{org_slug}",
      "Showing 0 coupons"
    )

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, contract.route <> "?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, contract, "loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ contract.states.loading
  end

  test "prioritizes coupon identity, state, value, time, and signals before raw ids", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/coupons?view=all")

    assert_table_headings_in_order(html, [
      "Coupon",
      "Status",
      "Discount",
      "Redeem by",
      "Redemptions"
    ])

    assert_before(html, "Spring 25", "coupon_spring")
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
