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
             ~w(#payment-entry #payment-review #refund-review #refund-result #payment-return)

    for step <- ["payment-entry", "payment-return"] do
      entry = Floki.find(flow_html, "##{step}") |> Floki.text(sep: " ")
      assert entry =~ "$126.40"
      assert entry =~ "$94.80"
      refute entry =~ "ch_duplicate_customer_label"
      refute entry =~ "phase257-payment"
    end

    assert has_element?(flow_view, "#refund-result [data-role='refund-outcome']", "$31.60")

    flow_html = flow_view |> render() |> Floki.parse_document!()

    [refund_entry] =
      Floki.find(flow_html, "#payment-review a[data-role='storybook-static-refund-action']")

    assert Floki.attribute(refund_entry, "href") == ["#refund-review"]
    assert Floki.attribute(refund_entry, "phx-click") == []

    [review_result_link] =
      Floki.find(flow_html, "#refund-review a[data-role='storybook-refund-result-example']")

    assert Floki.attribute(review_result_link, "href") == ["#refund-result"]
    assert Floki.attribute(review_result_link, "phx-click") == []
    assert Floki.text(Floki.find(flow_html, "#refund-review")) =~ "$31.60"
    assert Floki.text(Floki.find(flow_html, "#refund-result")) =~ "$31.60"
    assert Floki.text(Floki.find(flow_html, "#payment-return")) =~ "Riverside Dental"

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
             ~w(payment-entry payment-review refund-review refund-result payment-return)

    assert length(stage_ids) == length(Enum.uniq(stage_ids))

    assert has_element?(
             flow_view,
             "a[href='../pages/payment?tab=dispatching']",
             "One-cent refund"
           )

    assert has_element?(
             flow_view,
             "a[href='../pages/payment?tab=result_pending']",
             "Refund pending"
           )

    refute has_element?(flow_view, ".phx-server-error")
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
  test "native invoice Storybook flow mounts the filtered exact invoice and local return", %{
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
             Floki.text(flow_intro) == "Review the outstanding balance on INV-2026-0042."
           end)

    assert Floki.attribute(Floki.find(flow, "li[data-flow-step]"), "id") ==
             ~w(invoice-entry invoice-review)

    scope = AdminCatalogCustomerBillingScenarios.owner_scope()
    invoice_id = AdminCatalogBillingRecordsScenarios.invoice_id()

    expected_origin =
      AccrueAdmin.ScopedPath.build("/billing", "/invoices", scope, %{
        "q" => "INV-2026-0042"
      })

    entry_step = Floki.find(flow, "#invoice-entry") |> hd()
    invoice_step = Floki.find(flow, "#invoice-review") |> hd()

    assert Floki.find(entry_step, "[data-static-preview='invoice-collection']") != []

    assert Floki.text(entry_step) =~
             "This static sample does not apply invoice filters or open mounted records."

    assert Floki.find(
             entry_step,
             ".ax-page form, .ax-page input, .ax-page select, .ax-page button, .ax-page [phx-click], .ax-page [phx-submit], .ax-page [phx-change], .ax-page [phx-hook]"
           ) == []

    collection_links = Floki.find(entry_step, ".ax-page a")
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
               "q" => "INV-2026-0042"
             }
    end

    invoice_text = Floki.text(invoice_step)
    assert Floki.raw_html(invoice_step) =~ invoice_id
    assert invoice_text =~ "INV-2026-0042"
    assert invoice_text =~ "Riverside Dental"
    assert invoice_text =~ "$125.00"

    [invoice_return] = Floki.find(invoice_step, "a[data-static-action='invoice-return']")
    assert Floki.attribute(invoice_return, "href") == ["#invoice-entry"]
    assert Floki.attribute(invoice_return, "data-source-href") == [expected_origin]
    assert has_element?(flow_view, "#invoice-entry", "INV-2026-0042")

    alternate_tabs =
      Floki.find(flow, "details[aria-label='Other invoice states'] a")
      |> Enum.map(&(Floki.attribute(&1, "href") |> hd()))

    assert length(alternate_tabs) == 7
    assert Enum.all?(alternate_tabs, &String.starts_with?(&1, "../pages/billing_records?tab="))

    detail_controls =
      Floki.find(invoice_step, "[phx-click], [phx-submit], [phx-change], [phx-window-keydown]")

    assert detail_controls == []
    refute has_element?(flow_view, ".phx-server-error")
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
             {:payment_detail_unsupported_processor, "Payment · unsupported processor", _icon} ->
               true

             _ ->
               false
           end)

    assert Enum.any?(AccrueAdmin.Storybook.Pages.BillingRecords.navigation(), fn
             {:payment_detail_result_failed, "Refund · declined", _icon} -> true
             _ -> false
           end)

    for {page, tab, selector, message} <- [
          {"payment", "unsupported_processor", "[data-role='refund-unavailable']",
           "Refunds are not available for this payment processor."},
          {"payment", "result_pending", "[data-role='refund-outcome-message']",
           "The payment processor is still processing this refund."},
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

    for step_id <- ~w(payment-entry payment-review refund-review refund-result payment-return) do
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
