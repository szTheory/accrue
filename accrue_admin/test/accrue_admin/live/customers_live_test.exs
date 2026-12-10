defmodule AccrueAdmin.CustomersLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Customer, PaymentMethod}
  alias Accrue.Test.Factory
  alias AccrueAdmin.Copy
  alias AccrueAdmin.ListContracts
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

  setup do
    prior = Application.get_env(:accrue, :auth_adapter)
    Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    on_exit(fn -> Application.put_env(:accrue, :auth_adapter, prior) end)

    %{customer: customer} =
      Factory.customer(%{owner_type: "Team", owner_id: "team_001", email: "captain@example.com"})

    %{customer: other_customer} =
      Factory.customer(%{owner_type: "User", owner_id: "user_002", email: "other@example.com"})

    payment_method =
      TestRepo.insert!(
        PaymentMethod.changeset(%PaymentMethod{}, %{
          customer_id: customer.id,
          processor: "fake",
          processor_id: "pm_team_default",
          type: "card",
          card_brand: "visa",
          card_last4: "4242",
          exp_month: 12,
          exp_year: 2030
        })
      )

    customer
    |> Customer.changeset(%{
      default_payment_method_id: payment_method.id,
      name: "Captain Customer"
    })
    |> TestRepo.update!()

    other_customer
    |> Customer.changeset(%{name: "Other Customer"})
    |> TestRepo.update!()

    :ok
  end

  test "filters customer rows through the shared query layer", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, html} =
             live(
               conn,
               "/billing/customers?q=Captain&owner_type=Team&has_default_payment_method=true"
             )

    # The heading names the find-and-open task.
    assert html =~ Copy.customers_index_heading()
    refute html =~ Copy.customers_list_subtitle()
    refute html =~ "Searchable customer projections"

    assert html =~ ~s(<caption)
    assert html =~ Copy.customers_index_table_caption()
    assert html =~ "Captain Customer"

    # Payment-method column relabelled and softened (no raw pm id leaked into the list).
    assert html =~ "Default payment method"
    assert html =~ "On file"
    assert html =~ "On file (1)"
    assert html =~ "Missing (0)"
    refute html =~ "pm_team_default"

    # Billing-signals column dropped from the list (always-Off, belongs on detail).
    refute html =~ "Billing signals"

    # Owner-type totals do not belong in the customer lookup header.
    refute html =~ "Distinct host billable types"

    assert has_element?(view, "[name='owner_type']")

    assert has_element?(
             view,
             ".ax-segmented-flat[aria-label='Default payment method'] input[value='true'][checked]"
           )

    # Copyable ID chip rendered via the registered Clipboard hook.
    assert html =~ "ax-id-badge"
    assert html =~ ~s(phx-hook="Clipboard")

    refute html =~ "Other Customer"
    assert html =~ "/billing/customers/"
  end

  test "customer identity labels the selected provider or local record value in table and card rows",
       %{conn: conn} do
    stripe_customer =
      identity_customer(%{
        name: "Northstar Research",
        email: "phase2574-identity-stripe@example.test",
        processor: "stripe",
        processor_id: "cus_phase2574_stripe"
      })

    braintree_customer =
      identity_customer(%{
        name: "Northstar Research",
        email: "phase2574-identity-braintree@example.test",
        processor: "braintree",
        processor_id: "bt_cus_phase2574"
      })

    generic_customer =
      identity_customer(%{
        name: "Generic Provider Account",
        email: "phase2574-identity-generic@example.test",
        processor: "fake",
        processor_id: "provider_cus_phase2574"
      })

    local_customer =
      identity_customer(%{
        name: "Local fallback account",
        email: "phase2574-identity-local@example.test",
        processor: "stripe",
        processor_id: nil
      })

    unnamed_customer =
      identity_customer(%{
        name: nil,
        email: nil,
        processor: "stripe",
        processor_id: "cus_phase2574-identity-no-contact"
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, _view, html} = live(conn, "/billing/customers?q=phase2574-identity")
    document = Floki.parse_document!(html)

    for {customer, label, value} <- [
          {stripe_customer, "Stripe customer ID", "cus_phase2574_stripe"},
          {braintree_customer, "Braintree customer ID", "bt_cus_phase2574"},
          {generic_customer, "Processor customer ID", "provider_cus_phase2574"},
          {local_customer, "Customer record ID", to_string(local_customer.id)},
          {unnamed_customer, "Stripe customer ID", "cus_phase2574-identity-no-contact"}
        ] do
      for surface <- ["table", "card"] do
        badge =
          Floki.find(document, "#ax-id-badge-customer-#{surface}-#{customer.id}")

        assert length(badge) == 1
        assert Floki.attribute(hd(badge), "data-clipboard-text") == [value]
        assert Floki.attribute(hd(badge), "aria-label") == ["Copy #{label}"]
        assert Floki.attribute(hd(badge), "data-clipboard-label") == [label]
        assert Floki.text(hd(badge)) == value

        identity_secondary =
          document
          |> Floki.find(".ax-data-table-identity-secondary .ax-customer-id")
          |> Enum.find(&(Floki.find(&1, "#ax-id-badge-customer-#{surface}-#{customer.id}") != []))

        assert identity_secondary
        assert Floki.text(Floki.find(identity_secondary, ".ax-label")) == "ID"
        assert Floki.attribute(identity_secondary, ".ax-label", "title") == [label]
      end
    end

    for surface <- ["table", "card"] do
      identity_row =
        document
        |> Floki.find("[data-row-id='#{unnamed_customer.id}']")
        |> Enum.find(
          &(Floki.find(&1, "#ax-id-badge-customer-#{surface}-#{unnamed_customer.id}") != [])
        )

      assert identity_row

      primary = Floki.find(identity_row, ".ax-data-table-identity-primary a") |> hd()
      assert Floki.text(primary) == "Customer record"
      refute Floki.text(primary) =~ "cus_phase2574-identity-no-contact"
    end

    duplicate_links =
      document
      |> Floki.find("a.ax-link")
      |> Enum.filter(&(Floki.text(&1) == "Northstar Research"))

    assert length(
             Enum.map(duplicate_links, &(Floki.attribute(&1, "href") |> hd()))
             |> Enum.uniq()
           ) == 2

    assert Enum.any?(
             duplicate_links,
             &(Floki.attribute(&1, "href") |> hd() =~ stripe_customer.id)
           )

    assert Enum.any?(
             duplicate_links,
             &(Floki.attribute(&1, "href") |> hd() =~ braintree_customer.id)
           )
  end

  test "customer filter patches omit form transport metadata and preserve organization scope", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()

    %{customer: scoped_customer} =
      Factory.customer(%{
        owner_type: "Organization",
        owner_id: org_id,
        email: "billing@northstar-research.example"
      })

    scoped_customer =
      scoped_customer
      |> Customer.changeset(%{name: "Northstar Research"})
      |> TestRepo.update!()

    %{customer: foreign_customer} =
      Factory.customer(%{
        owner_type: "Organization",
        owner_id: Ecto.UUID.generate(),
        email: "foreign@example.test"
      })

    foreign_customer =
      foreign_customer
      |> Customer.changeset(%{name: "Foreign research account"})
      |> TestRepo.update!()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "customer-filter-scope",
        admin_organization_ids: [org_id]
      )

    assert {:ok, view, html} = live(conn, "/billing/customers?org=customer-filter-scope")
    assert html =~ "Northstar Research"
    refute html =~ "Foreign research account"

    render_change(element(view, "[data-role='filter-form']"), %{
      "_target" => ["q"],
      "_csrf_token" => "transport-csrf",
      "_unused_owner_type" => ["stale", "transport"],
      "q" => "Northstar"
    })

    patch = assert_patch_kind(view, :replace)
    query = patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert query == %{"org" => "customer-filter-scope", "q" => "Northstar"}
    refute Map.has_key?(query, "_target")
    refute Map.has_key?(query, "_csrf_token")
    refute Map.has_key?(query, "_unused_owner_type")
    assert has_element?(view, "[data-row-id='#{scoped_customer.id}']")
    refute has_element?(view, "[data-row-id='#{foreign_customer.id}']")
  end

  test "customer results have one accessible count without a repeated footer summary",
       %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, html} = live(conn, "/billing/customers?q=Captain")
    document = Floki.parse_fragment!(html)
    assert Floki.text(Floki.find(document, "thead")) =~ "Default payment method"
    assert Floki.find(document, "tbody .ax-status-badge-amber") == []
    assert Floki.text(Floki.find(document, "tbody")) =~ "On file"
    assert has_element?(view, "[data-ax-result-count][role='status']", "Showing 1 customer")
    refute has_element?(view, "[data-role='pagination-progress']")
    refute has_element?(view, "[data-role='end-of-list']")
    refute has_element?(view, "#customers-scroll-container")

    html =
      render_patch(
        view,
        "/billing/customers?q=other@example.com&has_default_payment_method=false"
      )

    warnings = Floki.find(Floki.parse_fragment!(html), "tbody .ax-status-badge-amber")
    assert length(warnings) == 1
    assert Floki.text(warnings) == "Missing"
    assert has_element?(view, "[data-ax-result-count]", "Showing 1 customer")
    refute has_element?(view, "[data-role='pagination-progress']")

    total = TestRepo.aggregate(Customer, :count, :id)
    render_patch(view, "/billing/customers")

    assert has_element?(
             view,
             "[data-ax-result-count]",
             "Showing #{min(total, 25)} customers"
           )
  end

  test "owner type is hidden for a single organization and active URL filters stay removable", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "customer-filter-scope",
        admin_organization_ids: [org_id]
      )

    {:ok, empty_view, _html} = live_list(conn, "/billing/customers?org=customer-filter-scope")
    refute has_element?(empty_view, "[name='owner_type']")

    Factory.customer(%{owner_type: "Organization", owner_id: org_id})
    {:ok, view, _html} = live_list(conn, "/billing/customers?org=customer-filter-scope")
    refute has_element?(view, "[name='owner_type']")

    render_patch(view, "/billing/customers?org=customer-filter-scope&owner_type=User")
    assert has_element?(view, "input[name='owner_type'][value='User'][checked]")
    refute has_element?(view, "[data-ax-result-count]")
    refute has_element?(view, "[data-role='clear-filters']")

    render_change(element(view, "[data-role='filter-form']"), %{"owner_type" => ""})
    assert_patch(view, "/billing/customers?org=customer-filter-scope")
    refute has_element?(view, "[name='owner_type']")
    refute has_element?(view, "[data-role='clear-filters']")
    assert has_element?(view, "[data-ax-result-count]", "Showing 1 customer")
  end

  test "provider choices and results stay in the active organization", %{conn: conn} do
    org_id = Ecto.UUID.generate()
    route = "/billing/customers?org=customer-filter-scope"

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "customer-filter-scope",
        admin_organization_ids: [org_id]
      )

    for {processor, name} <- [
          {"stripe", "Riverside Dental"},
          {"braintree", "Oakwood Orthodontics"},
          {"custom", "Cedar Grove Dental"}
        ] do
      identity_customer(%{
        owner_type: "Organization",
        owner_id: org_id,
        processor: processor,
        name: name
      })
    end

    identity_customer(%{processor: "custom", name: "Outside Practice"})

    {:ok, view, _html} = live_list(conn, route <> "&provider=other")

    assert has_element?(view, "details[open] summary", "More filters")
    assert has_element?(view, "select[name='provider'] option[value='stripe']", "Stripe")
    assert has_element?(view, "select[name='provider'] option[value='braintree']", "Braintree")
    assert has_element?(view, "select[name='provider'] option[value='other'][selected]", "Other")
    assert has_element?(view, "[data-ax-result-count]", "Showing 1 customer")
    assert has_element?(view, "td a", "Cedar Grove Dental")
    refute has_element?(view, "td a", "Riverside Dental")
    refute has_element?(view, "td a", "Outside Practice")

    render_change(element(view, "[data-role='filter-form']"), %{"provider" => "braintree"})
    assert_patch(view, route <> "&provider=braintree")
    assert has_element?(view, "td a", "Oakwood Orthodontics")
    refute has_element?(view, "td a", "Cedar Grove Dental")

    render_change(element(view, "[data-role='filter-form']"), %{"provider" => ""})
    assert_patch(view, route)
    assert has_element?(view, "[data-ax-result-count]", "Showing 3 customers")
  end

  test "choosing All clears the payment-method filter in the same organization", %{conn: conn} do
    org_id = Ecto.UUID.generate()
    foreign_org_id = Ecto.UUID.generate()

    %{customer: scoped_customer} =
      Factory.customer(%{
        owner_type: "Organization",
        owner_id: org_id,
        name: "Northstar Research",
        email: "billing@northstar-research.example"
      })

    %{customer: foreign_customer} =
      Factory.customer(%{
        owner_type: "Organization",
        owner_id: foreign_org_id,
        name: "Foreign research account",
        email: "foreign@example.test"
      })

    payment_method =
      TestRepo.insert!(
        PaymentMethod.changeset(%PaymentMethod{}, %{
          customer_id: scoped_customer.id,
          processor: "fake",
          processor_id: "pm_northstar_default",
          type: "card",
          card_brand: "visa",
          card_last4: "4242",
          exp_month: 11,
          exp_year: 2029
        })
      )

    scoped_customer
    |> Customer.changeset(%{default_payment_method_id: payment_method.id})
    |> TestRepo.update!()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "customer-filter-scope",
        active_organization_name: "Northstar Research",
        admin_organization_ids: [org_id]
      )

    route = "/billing/customers?org=customer-filter-scope"
    {:ok, view, _html} = live_list(conn, route)
    assert has_element?(view, "[data-row-id='#{scoped_customer.id}']")
    refute has_element?(view, "[data-row-id='#{foreign_customer.id}']")
    assert has_element?(view, "[data-ax-result-count][role='status']", "Showing 1 customer")
    refute has_element?(view, "[data-role='clear-filters']")

    render_patch(view, route <> "&has_default_payment_method=true")
    assert_patch(view, route <> "&has_default_payment_method=true")
    assert has_element?(view, "input[name='has_default_payment_method'][value='true'][checked]")
    assert has_element?(view, "[data-row-id='#{scoped_customer.id}']")
    refute has_element?(view, "[data-row-id='#{foreign_customer.id}']")
    assert has_element?(view, "[data-ax-result-count][role='status']", "Showing 1 customer")
    refute has_element?(view, "[data-role='clear-filters']")

    render_change(element(view, "[data-role='filter-form']"), %{
      "has_default_payment_method" => ""
    })

    assert_patch(view, route)
    assert has_element?(view, "[data-row-id='#{scoped_customer.id}']")
    refute has_element?(view, "[data-row-id='#{foreign_customer.id}']")
    assert has_element?(view, "[data-ax-result-count][role='status']", "Showing 1 customer")
    refute has_element?(view, "[data-role='clear-filters']")
  end

  test "customer search uses customer-facing labels and accepts exact owner references", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live_list(conn, "/billing/customers?q=team_001")
    parsed = Floki.parse_document!(html)
    search = Floki.find(parsed, "#customers-filter-q") |> hd()

    assert Floki.attribute(search, "placeholder") == ["Customer name, email, or ID"]

    assert html =~ "Captain Customer"
    refute html =~ "Other Customer"

    assert {:ok, _view, exact_only_html} = live_list(conn, "/billing/customers?q=pm_team_default")
    refute exact_only_html =~ "Captain Customer"
    refute exact_only_html =~ "Other Customer"
  end

  test "renders Copy-backed empty index when search excludes all customers", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(conn, "/billing/customers?q=___accrue_empty_fixture___")

    assert html =~ Copy.customers_list_filtered_empty_title()
    assert html =~ Copy.customers_list_filtered_empty_body()
  end

  test "renders Customers through PageHeader with the Phase 197 LIST chrome", %{conn: conn} do
    contract = ListContracts.fetch!(:customers)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live_list(conn, contract.route <> "?view=all")

    assert_page_header_contract(html, contract)
    assert html =~ contract.page_header.title
    refute html =~ "Look up a customer and inspect their billing state."
    assert_single_filter_form(html)
  end

  test "shows payment method counts in the filter and keeps one visible result count", %{
    conn: conn
  } do
    contract = ListContracts.fetch!(:customers)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live_list(conn, contract.route)

    refute html =~ ~s(data-ax-filter-chips)
    refute html =~ "All customers"
    refute html =~ "Missing default method"
    refute html =~ "With default method"
    assert html =~ "On file ("
    assert html =~ "Missing ("
    assert html =~ ~s(data-ax-result-count)
    assert html =~ "Showing"
    assert html =~ "customers"
    refute html =~ "total customers"
  end

  test "payment method choices count both options while a method filter is selected", %{
    conn: conn
  } do
    Factory.customer(%{
      owner_type: "Team",
      owner_id: "team_001_missing",
      name: "Captain Missing",
      email: "counts-missing@example.test"
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, html} =
             live(
               conn,
               "/billing/customers?q=team_001&owner_type=Team&has_default_payment_method=false"
             )

    assert html =~ "On file (1)"
    assert html =~ "Missing (1)"

    html =
      render_patch(
        view,
        "/billing/customers?q=captain@example.com&owner_type=Team&has_default_payment_method=false"
      )

    assert html =~ "On file (1)"
    assert html =~ "Missing (0)"
    refute has_element?(view, "tbody", "Captain Customer")
  end

  test "customer search and payment method can both be cleared in the same organization", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()

    conn =
      conn
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, view, html} =
             live_list(
               conn,
               "/billing/customers?org=allowed-org&q=Captain&has_default_payment_method=false"
             )

    refute html =~ ~s(data-ax-clear-all)
    assert html =~ "On file (0)"
    assert html =~ "Missing (0)"

    render_change(element(view, "[data-role='filter-form']"), %{
      "q" => "",
      "has_default_payment_method" => ""
    })

    assert_patch(view, "/billing/customers?org=allowed-org")
  end

  test "distinguishes customer populated, first-run-empty, filtered-empty, and loading states",
       %{conn: conn} do
    contract = ListContracts.fetch!(:customers)
    {loading_key, loading_value} = ListContracts.loading_fixture()

    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, populated_html} =
             live_list(populated_conn, contract.route <> "?view=all&q=Captain")

    assert_list_state(populated_html, contract, "populated")
    populated_document = Floki.parse_document!(populated_html)
    [customer_row] = Floki.find(populated_document, "tbody > tr[data-row-id]")
    assert Floki.text(customer_row) =~ "Captain Customer"

    assert [result_count] =
             Floki.find(populated_document, "[data-ax-result-count][role='status']")

    assert String.trim(Floki.text(result_count)) == "Showing 1 customer"

    empty_org = Ecto.UUID.generate()

    first_run_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: empty_org,
        active_organization_slug: "empty-customers",
        admin_organization_ids: [empty_org]
      )

    assert {:ok, _view, first_run_html} =
             live_list(first_run_conn, contract.route <> "?org=empty-customers&view=all")

    assert_list_state(first_run_html, contract, "first-run-empty")
    assert first_run_html =~ contract.states.first_run_empty
    refute first_run_html =~ ~s(data-ax-clear-all)
    assert Floki.find(Floki.parse_document!(first_run_html), "[data-ax-result-count]") == []

    filtered_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live_list(filtered_conn, contract.route <> "?q=___phase197_no_customer___")

    assert_list_state(filtered_html, contract, "filtered-empty")
    assert filtered_html =~ contract.states.filtered_empty
    refute filtered_html =~ ~s(data-ax-clear-all)
    assert Floki.find(Floki.parse_document!(filtered_html), "[data-ax-result-count]") == []

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live_list(loading_conn, contract.route <> "?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, contract, "loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ contract.states.loading
    loading_document = Floki.parse_document!(loading_html)

    assert Floki.find(loading_document, "[data-role='loading-skeleton'] [data-skeleton-row]") !=
             []

    assert Floki.find(loading_document, "[data-ax-result-count]") == []
  end

  test "prioritizes customer identity and payment state before plumbing ids", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live_list(conn, "/billing/customers?view=all")

    assert_table_headings_in_order(html, ["Customer", "Default payment method"])

    identity =
      html
      |> Floki.parse_document!()
      |> Floki.find("tbody > tr[data-row-id] .ax-data-table-identity")
      |> Floki.text()

    assert identity =~ "Captain Customer"
    assert identity =~ "captain@example.com"
    assert identity =~ "cus_fake_00001"
    assert identity =~ "Captain Customer"
  end

  test "customer result carries bounded list filters into the detail return", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live_list(
               conn,
               "/billing/customers?q=Captain&owner_type=Team&has_default_payment_method=true"
             )

    [href | _] =
      html
      |> Floki.parse_document!()
      |> Floki.find("a.ax-link")
      |> Enum.map(&Floki.attribute(&1, "href"))
      |> List.flatten()
      |> Enum.filter(&String.contains?(&1, "/billing/customers/"))
      |> Enum.uniq()

    params = href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    return_path = URI.decode_www_form(params["return_to"])
    return_query = return_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert URI.parse(return_path).path == "/billing/customers"
    assert return_query["q"] == "Captain"
    assert return_query["owner_type"] == "Team"
    assert return_query["has_default_payment_method"] == "true"
  end

  defp live_list(conn, path), do: live(conn, path, on_error: :warn)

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

  defp identity_customer(attrs) do
    email =
      Map.get(attrs, :email) ||
        "phase2574-identity-#{System.unique_integer([:positive])}@example.test"

    %{customer: customer} =
      Factory.customer(%{
        owner_type: "Team",
        owner_id: "phase2574-identity-team-#{System.unique_integer([:positive])}",
        email: email,
        name: Map.get(attrs, :name)
      })

    customer
    |> Customer.changeset(attrs)
    |> TestRepo.update!()
  end
end
