defmodule AccrueAdmin.Dev.BillingRecordsStorybookLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios
  alias AccrueAdmin.Storybook.AdminCatalogTestFixtures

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
  test "native payment storybook flow and detail mount with one connected catalog marker", %{
    conn: conn
  } do
    AdminCatalogTestFixtures.seed!()
    conn = init_test_session(conn, %{admin_token: "admin"})

    assert {:ok, flow_view, _html} =
             live(conn, "/billing/dev/storybook/flows/billing_records?tab=payment_journey")

    flow_selector =
      ~s([data-flow-entry="flow.payment-investigation"][data-flow-state="journey"])

    assert has_element?(flow_view, flow_selector)

    flow_html = flow_view |> render() |> Floki.parse_document!()
    assert length(Floki.find(flow_html, flow_selector)) == 1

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
