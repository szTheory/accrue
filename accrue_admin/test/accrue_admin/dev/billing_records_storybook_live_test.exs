defmodule AccrueAdmin.Dev.BillingRecordsStorybookLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios
  alias AccrueAdmin.Storybook.AdminCatalogTestFixtures
  alias AccrueAdmin.Storybook.PaymentPageScenarios

  @payment_detail_states ~w(
    questioned_payment
    missing_evidence
    zero_refundable
    fully_refunded
    braintree_capability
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
  test "payment detail adapter resolves only the declared string states" do
    for state <- @payment_detail_states do
      attributes = AdminCatalogBillingRecordsScenarios.attributes("screen.payment.detail", state)
      assert attributes.scenario |> Atom.to_string() == state
    end

    assert_raise ArgumentError, ~r/unsupported billing catalog state/, fn ->
      AdminCatalogBillingRecordsScenarios.attributes("screen.payment.detail", "unlisted_state")
    end
  end
end
