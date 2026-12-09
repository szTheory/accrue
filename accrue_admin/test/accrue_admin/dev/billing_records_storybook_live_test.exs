defmodule AccrueAdmin.Dev.BillingRecordsStorybookLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias AccrueAdmin.Storybook.AdminCatalogTestFixtures
  alias AccrueAdmin.Storybook.PaymentPageScenarios

  @payment_detail_states ~w(
    questioned_payment
    missing_evidence
    zero_refundable
    fully_refunded
    braintree_capability
    unsupported_processor
    review_refund
    awaiting_step_up
    dispatching
    result_confirmed
    result_pending
    result_failed
    result_unconfirmed
    long_content
  )

  @tag :billing_storybook_live
  @tag :billing_storybook_flow
  @tag :phase265_shared
  test "native payment storybook flow mounts with one connected catalog marker", %{conn: conn} do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, flow_view, _html} =
             live(
               conn,
               "/billing/dev/storybook/flows/billing_records?tab=payment_journey",
               on_error: :warn
             )

    flow_selector =
      ~s([data-flow-entry="flow.payment-investigation"][data-flow-state="journey"])

    assert has_element?(flow_view, flow_selector)

    flow_html = flow_view |> render() |> Floki.parse_document!()
    assert_payment_document_references(flow_html)
    assert length(Floki.find(flow_html, flow_selector)) == 1
    stage_links = Floki.find(flow_html, "nav[aria-label='Payment investigation steps'] a")

    assert Floki.attribute(stage_links, "href") ==
             ~w(#payment-browse #payment-entry #payment-review #refund-request #refund-result)

    browse = Floki.find(flow_html, "#payment-browse")
    assert Floki.find(browse, "[aria-label='Payment summary']") == []

    assert Floki.text(Floki.find(browse, "label[for='payments-payment-browse-filter-q']")) ==
             "Search"

    assert Floki.text(Floki.find(browse, "select[name='status'] option[value='succeeded']")) =~
             "Succeeded (36)"

    assert Floki.find(browse, "select[name='status'] option[selected]") == []
    assert length(Floki.find(browse, "table tbody tr")) == 25
    assert Floki.text(browse) =~ "25 of 37 payments loaded"
    assert Floki.text(browse) =~ "Alder Creek Dental"
    assert Floki.text(browse) =~ "Failed"
    refute Floki.text(browse) =~ "ch_T5nR8kM2pV6qL9"
    assert Floki.find(browse, "[data-role='load-more']") == []
    refute Floki.text(browse) =~ "ch_duplicate_customer_label"
    refute Floki.text(browse) =~ "phase257-payment"

    specimen = Floki.find(flow_html, "#payment-entry")

    assert Floki.text(Floki.find(specimen, "select[name='status'] option[value='']")) =~
             "All statuses (37)"

    entry = Floki.text(specimen, sep: " ")
    assert length(Floki.find(specimen, "table tbody tr")) == 5
    assert entry =~ "Showing 5 payments"
    assert entry =~ "$126.40"
    assert entry =~ "$94.80"
    refute entry =~ "Alder Creek Dental"

    assert [_] =
             Floki.find(
               specimen,
               "table a[data-role='payment-detail-link'][href='#payment-review']"
             )

    history = AccrueAdmin.Storybook.PaymentInvestigationHistory
    {first_page, cursor} = history.list(limit: 25)
    {remaining, nil} = history.list(limit: 25, cursor: cursor)
    assert length(first_page) == 25
    assert length(remaining) == 12
    assert Enum.any?(remaining, &(&1.processor_id == "ch_T5nR8kM2pV6qL9"))
    refute entry =~ "ch_duplicate_customer_label"
    refute entry =~ "phase257-payment"

    refute has_element?(flow_view, "#payment-review [data-role='refund-feedback']")

    assert has_element?(
             flow_view,
             "#refund-result [data-role='refund-feedback']",
             "$31.60 refund succeeded."
           )

    assert has_element?(flow_view, "#refund-result [data-role='refund-outcome']", "$31.60")

    flow_html = flow_view |> render() |> Floki.parse_document!()

    [refund_entry] =
      Floki.find(flow_html, "#payment-review a[data-role='storybook-static-refund-action']")

    assert Floki.attribute(refund_entry, "href") == ["#refund-request"]

    [request] =
      Floki.find(flow_html, "#refund-request [data-role='storybook-static-refund-request']")

    assert [_] =
             Floki.find(
               request,
               "dialog[data-preview-fragment='#refund-request'][data-preview-staged][inert]:not([open])"
             )

    assert Floki.attribute(request, "input[name='amount'][readonly]", "value") == ["31.60"]

    assert Floki.attribute(request, "select[name='reason'][disabled] option[selected]", "value") ==
             [
               "requested_by_customer"
             ]

    assert Floki.find(request, "form, [phx-submit]") == []

    assert Floki.attribute(request, "a[data-role='storybook-refund-request-confirm']", "href") ==
             ["#refund-result"]

    assert Floki.find(request, "button[aria-label='Close'] svg") != []
    assert Floki.attribute(refund_entry, "phx-click") == []
    assert Floki.find(flow_html, "#refund-review, [aria-label='Payment patterns']") == []

    assert Floki.find(
             flow_html,
             "#refund-result .ax-payment-refund-list > li:first-child[data-new-refund]"
           ) != []

    assert Floki.text(Floki.find(flow_html, "#refund-result")) =~ "$31.60"

    assert Floki.attribute(flow_html, "#refund-result .ax-breadcrumbs a", "href") == [
             "#payment-entry"
           ]

    assert Floki.find(flow_html, "#payment-return") == []

    payment_detail_events =
      Floki.find(
        flow_html,
        ".ax-payment-page [phx-click], .ax-payment-page [phx-change], .ax-payment-page [phx-submit], .ax-payment-page [phx-window-keydown]"
      )

    assert payment_detail_events == []

    flow_events =
      flow_html
      |> Floki.find(
        "[data-catalog-production-renderer] [phx-click], [data-catalog-production-renderer] [phx-change], [data-catalog-production-renderer] [phx-submit], [data-catalog-production-renderer] [phx-window-keydown]"
      )
      |> Enum.flat_map(fn node ->
        Enum.flat_map(
          ["phx-click", "phx-change", "phx-submit", "phx-window-keydown"],
          &Floki.attribute(node, &1)
        )
      end)
      |> MapSet.new()

    assert MapSet.subset?(flow_events, MapSet.new(["data_table_filter"]))

    stage_ids =
      flow_html
      |> Floki.find("li[data-flow-step]")
      |> Floki.attribute("id")

    assert stage_ids ==
             ~w(payment-browse payment-entry payment-review refund-request refund-result)

    assert length(stage_ids) == length(Enum.uniq(stage_ids))

    refute has_element?(flow_view, "a[href='../pages/payment?tab=dispatching']")

    refute has_element?(flow_view, ".phx-server-error")
  end

  test "group flow routes list the child stories and each child opens its own walkthrough", %{
    conn: conn
  } do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})
    root = "/billing/dev/storybook/flows"

    assert {:ok, overview, _html} = live(conn, root <> "/commercial", on_error: :warn)

    assert has_element?(
             overview,
             ~s(nav[aria-label="Commercial flows"] a[href="commercial/coupon_review"]),
             "Coupon review"
           )

    assert has_element?(
             overview,
             ~s(nav[aria-label="Commercial flows"] a[href="commercial/promotion_code_review"]),
             "Promotion-code review"
           )

    refute has_element?(overview, "[data-flow-entry]")

    for {slug, entry, prefix, query} <- [
          {"coupon_review", "flow.coupon-review", "coupon", "Annual discount"},
          {"promotion_code_review", "flow.promotion-code-review", "promotion-code", "ANNUAL15"}
        ] do
      assert {:ok, child, _html} = live(conn, root <> "/commercial/" <> slug, on_error: :warn)
      assert has_element?(child, ~s([data-flow-entry="#{entry}"] li[data-flow-step]))
      refute has_element?(child, "[data-catalog-return]")

      document = child |> render() |> Floki.parse_document!()
      steps = Floki.attribute(document, "[data-flow-step]", "id")
      assert Enum.take(steps, 2) == ["#{prefix}-browse", "#{prefix}-entry"]

      [search] = Floki.find(document, ~s(##{prefix}-browse input[name="q"]))
      assert Floki.attribute(search, "value") in [[], [""]]
      assert has_element?(child, ~s(##{prefix}-entry input[name="q"][value="#{query}"]))

      if prefix == "coupon" do
        assert steps == ~w(coupon-browse coupon-entry coupon-review)
      else
        active_codes =
          document
          |> Floki.find("#promotion-code-browse table tbody tr td:first-child a")
          |> Enum.map(&(Floki.text(&1) |> String.trim()))

        assert Enum.sort(active_codes) == ~w(LOCATION2 PRACTICE25 TEAMSETUP)

        assert has_element?(
                 child,
                 "#promotion-code-browse [data-ax-result-count]",
                 "Showing 3 promotion codes"
               )

        assert steps == ~w(promotion-code-browse promotion-code-entry promotion-code-review)
        assert has_element?(child, "#promotion-code-browse .ax-data-table-filter-disclosure")

        refute has_element?(
                 child,
                 "#promotion-code-browse .ax-data-table-filter-disclosure[open]"
               )
      end

      assert has_element?(
               child,
               ~s(template[data-storybook-parent-href="../commercial"][data-storybook-parent-label="Commercial"])
             )

      assert has_element?(child, ~s(#psb-sidebar a[href="#{root}/commercial/#{slug}"]))
      refute has_element?(child, ~s(#psb-sidebar a[href="#{root}/commercial"]))
    end

    assert {:ok, old_tool, _html} =
             live(
               conn,
               root <> "/activity_development?tab=development_tool_inspection",
               on_error: :warn
             )

    assert has_element?(
             old_tool,
             ~s(nav[aria-label="Recent activity flows"] a[href="activity_development/invoice_payment"])
           )

    refute has_element?(old_tool, "[data-flow-entry]")
  end

  @tag :phase264_handoff
  test "native activity Storybook flow mounts the matching invoice and scoped local return", %{
    conn: conn
  } do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, flow_view, _html} =
             live(
               conn,
               "/billing/dev/storybook/flows/activity_development?tab=activity_development_review",
               on_error: :warn
             )

    flow_selector =
      ~s([data-flow-entry="flow.activity-development-review"][data-flow-state="journey"])

    assert has_element?(flow_view, flow_selector)
    flow_html = flow_view |> render() |> Floki.parse_document!()
    [flow] = Floki.find(flow_html, flow_selector)

    assert Floki.find(flow, "li[data-flow-step]")
           |> Enum.map(&Floki.attribute(&1, "id"))
           |> List.flatten() ==
             ~w(activity-overview event-detail activity-invoice activity-return)

    scope = AdminCatalogCustomerBillingScenarios.owner_scope()
    dashboard_origin = AccrueAdmin.ScopedPath.build("/billing", "", scope)

    event =
      AccrueAdmin.TestRepo.get_by!(Accrue.Events.Event,
        type: "invoice.paid",
        subject_id: PaymentPageScenarios.invoice_id()
      )

    [event_entry] =
      Floki.find(flow, "#activity-overview a[data-static-action='activity-event-handoff']")

    assert Floki.attribute(event_entry, "href") == ["#event-detail"]
    [event_source_href] = Floki.attribute(event_entry, "data-source-href")
    event_source = URI.parse(event_source_href)
    event_source_query = URI.decode_query(event_source.query)
    assert event_source.path == "/billing/events/#{event.id}"
    assert event_source_query["org"] == scope.organization_slug
    assert event_source_query["return"] == dashboard_origin

    [invoice_link] =
      Floki.find(flow, "#event-detail a[data-static-action='activity-invoice-handoff']")

    assert Floki.attribute(invoice_link, "href") == ["#activity-invoice"]
    [invoice_source_href] = Floki.attribute(invoice_link, "data-source-href")
    invoice_source = URI.parse(invoice_source_href)
    assert invoice_source.path == "/billing/invoices/#{event.subject_id}"

    assert URI.decode_query(invoice_source.query) == %{
             "org" => scope.organization_slug,
             "return_to" => dashboard_origin
           }

    assert has_element?(flow_view, "#activity-invoice .ax-invoice-detail-page", "INV-2026-1048")

    assert has_element?(
             flow_view,
             "#activity-invoice .ax-invoice-detail-page",
             "Riverside Dental"
           )

    assert has_element?(flow_view, "#activity-invoice .ax-invoice-detail-page", "$126.40")
    refute has_element?(flow_view, "#activity-invoice", "INV-2026-0042")

    assert has_element?(
             flow_view,
             "nav[aria-label='Activity investigation steps'] a[href='#activity-event-unavailable']"
           )

    assert has_element?(
             flow_view,
             "#activity-event-unavailable [data-role='event-unavailable']",
             "Event record unavailable"
           )

    assert has_element?(
             flow_view,
             "#activity-event-unavailable",
             "Its identity and related evidence are unknown until the read succeeds."
           )

    assert has_element?(
             flow_view,
             "#activity-event-unavailable button[data-role='retry-event-read'][disabled]",
             "Retry read"
           )

    assert has_element?(
             flow_view,
             "#activity-event-unavailable",
             "Static example; retry is not connected."
           )

    [retry_read] =
      Floki.find(flow, "#activity-event-unavailable button[data-role='retry-event-read']")

    assert Floki.attribute(retry_read, "phx-click") == []
    assert Floki.attribute(retry_read, "data-static-action") == ["activity-retry-read"]

    [unavailable_return] =
      Floki.find(flow, "#activity-event-unavailable a[data-static-action='activity-return']")

    assert Floki.attribute(unavailable_return, "href") == ["#activity-return"]
    assert Floki.attribute(unavailable_return, "data-source-href") == [dashboard_origin]
    refute has_element?(flow_view, "#activity-event-unavailable", "INV-2026-1048")
    refute has_element?(flow_view, "#activity-event-unavailable", "invoice.paid")

    for selector <- [
          "#event-detail article[data-catalog-state='default'] a[data-static-action='activity-return']",
          "#activity-invoice a[data-static-action='activity-return']"
        ] do
      [return_link] = Floki.find(flow, selector)
      assert Floki.attribute(return_link, "href") == ["#activity-return"]
      assert Floki.attribute(return_link, "data-source-href") == [dashboard_origin]
    end

    for target <- ~w(event-detail activity-invoice activity-return) do
      assert Floki.find(flow, "##{target}") != []
    end

    for action <- Floki.find(flow, "a[data-static-action^='activity-']") do
      assert Floki.attribute(action, "phx-click") == []
      assert Floki.attribute(action, "phx-submit") == []
      assert Floki.attribute(action, "phx-change") == []
    end

    refute has_element?(flow_view, ".phx-server-error")
  end

  @tag :phase265_shared
  @tag :phase264_handoff
  test "native invoice Storybook flow shows the open queue and its local return", %{
    conn: conn
  } do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, flow_view, _html} =
             live(
               conn,
               "/billing/dev/storybook/flows/billing_records?tab=invoice_journey",
               on_error: :warn
             )

    flow_selector =
      ~s([data-flow-entry="flow.invoice-investigation"][data-flow-state="journey"])

    assert has_element?(flow_view, flow_selector)
    flow_html = flow_view |> render() |> Floki.parse_document!()
    [flow] = Floki.find(flow_html, flow_selector)

    assert Enum.any?(Floki.find(flow, "header > p"), fn flow_intro ->
             intro = Floki.text(flow_intro)

             intro =~ "Riverside Dental" and intro =~ "INV-2026-0042" and
               intro =~ "$125.00 balance"
           end)

    assert Floki.attribute(Floki.find(flow, "li[data-flow-step]"), "id") ==
             ~w(invoice-entry invoice-review)

    scope = AdminCatalogCustomerBillingScenarios.owner_scope()
    invoice_id = AdminCatalogBillingRecordsScenarios.invoice_id()

    expected_origin =
      AccrueAdmin.ScopedPath.build("/billing", "/invoices", scope, %{
        "status" => "open"
      })

    entry_step = Floki.find(flow, "#invoice-entry") |> hd()
    invoice_step = Floki.find(flow, "#invoice-review") |> hd()

    [filter_toolbar] =
      Floki.find(entry_step, "form[data-static-preview='filter-toolbar']")

    assert Floki.find(entry_step, "[data-role='invoice-filter-preview-label']") == []
    refute Floki.text(Floki.find(entry_step, ".ax-page")) =~ "Preview only"

    [view_nav] = Floki.find(entry_step, "nav[data-static-preview='view-nav'][inert]")

    assert Floki.find(filter_toolbar, "[data-role='filter-primary'] nav.ax-segmented-flat") == [
             view_nav
           ]

    assert Floki.text(view_nav) =~ "Needs collection (3)"
    assert Floki.text(view_nav) =~ "All invoices (6)"
    assert Floki.find(view_nav, "a[href]") == []

    [search_label] = Floki.find(filter_toolbar, "label[for='invoices-preview-filter-q']")
    assert String.trim(Floki.text(search_label)) == "Search"

    assert Floki.find(filter_toolbar, ".ax-data-table-filter[inert] #invoices-preview-filter-q") !=
             []

    assert Floki.find(filter_toolbar, "details.ax-data-table-filter-disclosure:not([open])") != []

    assert Floki.find(
             filter_toolbar,
             "#invoices-preview-filter-secondary-content:not([inert]) .ax-data-table-filter[inert]"
           ) != []

    assert Floki.find(entry_step, "[data-ax-filter-chips]") == []

    assert Floki.attribute(
             Floki.find(filter_toolbar, "#invoices-preview-filter-q") |> hd(),
             "value"
           ) == []

    [status_picker] =
      Floki.find(filter_toolbar, "#invoices-preview-filter-status-picker:not([open])")

    assert Floki.text(status_picker) =~ "Open (3)"
    assert Floki.text(status_picker) =~ "Paid (1)"
    assert Floki.text(status_picker) =~ "Draft (1)"
    assert Floki.find(status_picker, "fieldset[inert]") != []
    assert Floki.find(filter_toolbar, "#invoices-preview-filter-collection_method") != []
    refute Floki.find(filter_toolbar, "#invoices-preview-filter-customer_id") != []
    refute Floki.text(filter_toolbar) =~ "Customer id"
    assert Floki.attribute(filter_toolbar, "phx-change") == []
    assert Floki.attribute(filter_toolbar, "phx-submit") == []
    refute Floki.find(filter_toolbar, "a[data-ax-clear-all]") != []

    assert Floki.find(invoice_step, ".ax-invoice-collection h2") == []
    assert Floki.find(invoice_step, "[data-ax-action-overflow-menu]") == []

    assert length(
             Floki.find(invoice_step, "[data-ax-action-band] button.ax-button-danger[disabled]")
           ) == 2

    [hint] = Floki.find(invoice_step, ".ax-invoice-action-hint[tabindex='0']")
    [tooltip] = Floki.find(hint, "[role='tooltip']")
    assert Floki.attribute(hint, "aria-describedby") == Floki.attribute(tooltip, "id")
    assert Floki.text(tooltip) =~ "Payments are disabled in Storybook."
    assert Floki.find(hint, "button[disabled][phx-click]") == []

    assert Floki.text(entry_step) =~ "No due date"
    refute Floki.text(entry_step) =~ "Due date unavailable"
    assert Floki.text(entry_step) =~ "Showing 3 matching invoices"
    assert Floki.text(entry_step) =~ "INV-2026-0042"
    assert Floki.text(entry_step) =~ "INV-2026-0043"
    assert Floki.text(entry_step) =~ "INV-2026-0044"
    assert Floki.text(entry_step) =~ "Riverside Dental"
    assert Floki.text(entry_step) =~ "Paid $400.00 of $2,340.00 total"
    refute Floki.text(entry_step) =~ "static sample"
    refute Floki.text(entry_step) =~ "Ownership and tax"
    refute Floki.text(entry_step) =~ "in_Q8mL3pV7kR2nT6"
    refute Floki.text(flow) =~ "All invoices in this account"
    assert Floki.find(entry_step, ".ax-stat-strip") == []
    refute Floki.text(flow) =~ "Sample data · controls are not connected"

    assert Floki.find(
             entry_step,
             ".ax-page [phx-click], .ax-page [phx-submit], .ax-page [phx-change]"
           ) == []

    assert Enum.all?(Floki.find(entry_step, ".ax-page [phx-hook]"), fn hook ->
             Enum.any?(Floki.attribute(hook, "phx-hook"), &(&1 in ["TimeDisplay", "Clipboard"]))
           end)

    collection_links = Floki.find(entry_step, ".ax-page a[data-static-action='invoice-entry']")
    assert collection_links != []

    assert Enum.all?(collection_links, fn link ->
             Floki.attribute(link, "data-static-action") == ["invoice-entry"] and
               Floki.attribute(link, "href") == ["#invoice-review"]
           end)

    entry_links = Floki.find(entry_step, "a[data-static-action='invoice-entry']")
    assert entry_links != []

    for entry_link <- entry_links do
      assert Floki.attribute(entry_link, "href") == ["#invoice-review"]
      [source_href] = Floki.attribute(entry_link, "data-source-href")
      source = URI.parse(source_href)
      source_query = URI.decode_query(source.query)
      assert source.path == "/billing/invoices/#{invoice_id}"
      assert source_query["org"] == scope.organization_slug
      return_origin = URI.parse(source_query["return_to"])
      assert return_origin.path == "/billing/invoices"

      assert URI.decode_query(return_origin.query) == %{
               "org" => scope.organization_slug,
               "status" => "open"
             }
    end

    invoice_text = Floki.text(invoice_step)
    assert Floki.raw_html(invoice_step) =~ invoice_id
    assert invoice_text =~ "INV-2026-0042"
    assert invoice_text =~ "Riverside Dental"
    assert invoice_text =~ "$125.00"
    assert invoice_text =~ "No due date"
    refute invoice_text =~ "due Unavailable"
    refute invoice_text =~ "static sample"
    refute invoice_text =~ "deterministic static"

    [invoice_return] = Floki.find(invoice_step, "a[data-static-action='invoice-return']")
    assert Floki.attribute(invoice_return, "href") == ["#invoice-entry"]
    assert Floki.attribute(invoice_return, "data-source-href") == [expected_origin]
    assert has_element?(flow_view, "#invoice-entry", "INV-2026-0042")

    assert Floki.find(flow, "details[aria-label='Other invoice states']") == []

    detail_controls =
      Floki.find(invoice_step, "[phx-click], [phx-submit], [phx-change], [phx-window-keydown]")

    assert detail_controls == []
    refute has_element?(flow_view, ".phx-server-error")
  end

  @tag :phase265_shared
  test "invoice search scenario narrows the queue to the requested invoice", %{conn: conn} do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, view, _html} =
             live(
               conn,
               "/billing/dev/storybook/pages/billing_records?tab=invoice_collection_search",
               on_error: :warn
             )

    collection =
      view
      |> render()
      |> Floki.parse_document!()
      |> Floki.find(
        ~s([data-catalog-entry="screen.invoice.collection"][data-catalog-state="search"])
      )
      |> hd()

    assert Floki.text(collection) =~ "Showing 1 matching invoice"
    assert Floki.text(collection) =~ "INV-2026-0042"
    refute Floki.text(collection) =~ "INV-2026-0043"
    refute Floki.text(collection) =~ "All invoices in this account"
    [status_picker] = Floki.find(collection, "#invoices-preview-filter-status-picker")
    assert Floki.text(status_picker) =~ "Open (3)"
    assert Floki.find(collection, "nav[data-static-preview='view-nav'][inert]") != []
    assert Floki.find(collection, "form[data-static-preview='filter-toolbar']") != []
    refute Floki.find(collection, "#invoices-preview-filter-customer_id") != []
  end

  @tag :phase265_shared
  test "invoice collection shows the send-invoice deadline scenario", %{conn: conn} do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, view, _html} =
             live(
               conn,
               "/billing/dev/storybook/pages/billing_records?tab=invoice_collection_send_invoice",
               on_error: :warn
             )

    document = view |> render() |> Floki.parse_document!()

    collection =
      Floki.find(
        document,
        ~s([data-catalog-entry="screen.invoice.collection"][data-catalog-state="send_invoice"])
      )
      |> hd()

    collection_text = Floki.text(collection)

    assert collection_text =~ "INV-2026-0043"
    assert collection_text =~ "Riverside Dental"
    assert collection_text =~ "Send invoice"
    assert collection_text =~ "Showing 1 matching invoice"
    refute collection_text =~ "No due date"
    refute collection_text =~ "static sample"
    assert Floki.find(collection, "time[datetime='2026-12-15T12:00:00.000000Z']") != []
    assert Floki.find(collection, "form[data-role='filter-form']") != []
  end

  @tag :billing_storybook_live
  @tag :billing_storybook_detail
  test "native questioned payment detail mounts with one connected catalog marker", %{conn: conn} do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, detail_view, _html} =
             live(
               conn,
               "/billing/dev/storybook/pages/billing_records?tab=payment_detail_questioned_payment"
             )

    detail_selector =
      ~s([data-catalog-entry="screen.payment.detail"][data-catalog-state="questioned_payment"])

    assert has_element?(detail_view, detail_selector)

    detail_html = detail_view |> render() |> Floki.parse_document!()
    assert length(Floki.find(detail_html, detail_selector)) == 1
  end

  @tag :billing_storybook_live
  test "static payment refund entry links to the named review route", %{conn: conn} do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, view, _html} =
             live(conn, "/billing/dev/storybook/pages/payment?tab=questioned_payment")

    assert has_element?(view, "a[data-role='storybook-static-refund-action']", "Refund charge")

    [entry] =
      view
      |> render()
      |> Floki.parse_document!()
      |> Floki.find("a[data-role='storybook-static-refund-action']")

    assert Floki.attribute(entry, "href") == [PaymentPageScenarios.refund_action_href()]
    assert Floki.attribute(entry, "phx-click") == []
    refute has_element?(view, "#charge-refund-drawer")
    refute has_element?(view, "button[data-role='confirm-refund']")
  end

  @tag :billing_storybook_states
  test "payment refund selectors render unavailable and distinct outcome states", %{conn: conn} do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert Enum.any?(AccrueAdmin.Storybook.Pages.Payment.navigation(), fn
             {:unsupported_processor, "Unsupported processor", _icon} -> true
             _ -> false
           end)

    assert Enum.any?(AccrueAdmin.Storybook.Pages.Payment.navigation(), fn
             {:result_failed, "Refund declined", _icon} -> true
             _ -> false
           end)

    assert Enum.any?(AccrueAdmin.Storybook.Pages.BillingRecords.navigation(), fn
             {:payment_detail_unsupported_processor, "Payment (unsupported processor)", _icon} ->
               true

             _ ->
               false
           end)

    assert Enum.any?(AccrueAdmin.Storybook.Pages.BillingRecords.navigation(), fn
             {:payment_detail_result_failed, "Refund (declined)", _icon} -> true
             _ -> false
           end)

    for {page, tab, selector, message} <- [
          {"payment", "unsupported_processor", "[data-role='refund-unavailable']",
           "Refunds are not available for this payment processor."},
          {"payment", "result_pending", "[data-new-refund][data-status='pending']", "Pending"},
          {"payment", "result_pending", "[data-role='refund-feedback']", "is still processing"},
          {"payment", "result_failed", "[data-role='refund-outcome-message']",
           "The payment processor declined this refund. No refund was accepted."},
          {"payment", "result_unconfirmed", "[data-role='refund-outcome-message']",
           "The request may have reached the payment processor."},
          {"billing_records", "payment_detail_unsupported_processor",
           "[data-role='refund-unavailable']",
           "Refunds are not available for this payment processor."},
          {"billing_records", "payment_detail_result_failed",
           "[data-role='refund-outcome-message']",
           "The payment processor declined this refund. No refund was accepted."}
        ] do
      assert {:ok, view, _html} =
               live(conn, "/billing/dev/storybook/pages/#{page}?tab=#{tab}")

      assert has_element?(view, selector, message)

      document = view |> render() |> Floki.parse_document!()

      assert Floki.find(
               document,
               ".ax-payment-page [phx-click], .ax-payment-page [phx-change], .ax-payment-page [phx-submit]"
             ) == []

      if tab == "unsupported_processor" or tab == "payment_detail_unsupported_processor" do
        refute has_element?(view, "[data-role='storybook-static-refund-action']")
      end
    end
  end

  @tag :billing_storybook_states
  test "payment detail adapter resolves only the declared string states" do
    for state <- @payment_detail_states do
      attributes = AdminCatalogBillingRecordsScenarios.attributes("screen.payment.detail", state)
      assert attributes.scenario |> Atom.to_string() == state
    end

    assert_raise ArgumentError, ~r/unsupported billing catalog state/, fn ->
      AdminCatalogBillingRecordsScenarios.attributes("screen.payment.detail", "unlisted_state")
    end
  end

  defp assert_payment_document_references(document) do
    ids = document |> Floki.find("[id]") |> Floki.attribute("id")

    duplicate_ids =
      ids
      |> Enum.frequencies()
      |> Enum.filter(fn {_id, count} -> count > 1 end)
      |> Enum.map(&elem(&1, 0))
      |> Enum.sort()

    assert Enum.all?(ids, &(&1 != ""))
    assert duplicate_ids == [], "duplicate Payment document IDs: #{inspect(duplicate_ids)}"

    id_counts = Enum.frequencies(ids)

    for node <-
          Floki.find(
            document,
            "[for], [aria-controls], [aria-labelledby], [aria-describedby], [href^='#'], [data-focus-trap-fallback], [data-focus-trap-return-to]"
          ) do
      for attribute <- [
            "for",
            "aria-controls",
            "aria-labelledby",
            "aria-describedby",
            "href",
            "data-focus-trap-fallback",
            "data-focus-trap-return-to"
          ] do
        for value <- Floki.attribute(node, attribute) do
          targets =
            if attribute in ["href", "data-focus-trap-fallback", "data-focus-trap-return-to"] do
              if String.starts_with?(value, "#") do
                case String.trim_leading(value, "#") do
                  "" -> []
                  target -> [target]
                end
              else
                []
              end
            else
              String.split(value)
            end

          for target <- targets do
            assert Map.get(id_counts, target, 0) == 1,
                   "#{attribute}=#{inspect(value)} must resolve to exactly one ID"
          end
        end
      end
    end

    for step_id <-
          ~w(payment-browse payment-entry payment-review refund-request refund-result) do
      [step] = Floki.find(document, "li[data-flow-step='#{step_id}']")
      step_ids = step |> Floki.find("[id]") |> Floki.attribute("id")
      suffix = "-#{step_id}"

      for id <- [
            "accrue-admin-shell#{suffix}",
            "accrue-admin-connection-status#{suffix}",
            "main-content#{suffix}",
            "admin-time-preference#{suffix}",
            "search-trigger#{suffix}",
            "admin-navigation-toggle#{suffix}",
            "admin-navigation#{suffix}"
          ] do
        assert id in step_ids
      end

      for group <- ~w(audit catalog connect customer-billing developer recovery) do
        assert "sidebar-group-section-#{group}#{suffix}" in step_ids
        assert "sidebar-group-links-#{group}#{suffix}" in step_ids
      end

      assert "storybook-flow-#{step_id}-search" in step_ids

      [skip_link] = Floki.find(step, ".ax-skip-link")
      assert Floki.attribute(skip_link, "href") == ["#main-content#{suffix}"]

      assert Floki.attribute(
               Floki.find(step, "[data-focus-trap-fallback]"),
               "data-focus-trap-fallback"
             ) == ["#search-trigger#{suffix}"]

      for node <-
            Floki.find(
              step,
              "[for], [aria-controls], [aria-labelledby], [aria-describedby], [data-focus-trap-fallback], [data-focus-trap-return-to]"
            ) do
        for attribute <- [
              "for",
              "aria-controls",
              "aria-labelledby",
              "aria-describedby",
              "data-focus-trap-fallback",
              "data-focus-trap-return-to"
            ] do
          for value <- Floki.attribute(node, attribute) do
            targets =
              if attribute in ["data-focus-trap-fallback", "data-focus-trap-return-to"] do
                if String.starts_with?(value, "#"),
                  do: [String.trim_leading(value, "#")],
                  else: []
              else
                String.split(value)
              end

            for target <- targets do
              assert target in step_ids,
                     "#{attribute}=#{inspect(value)} must stay inside #{step_id}"
            end
          end
        end
      end
    end
  end
end
