defmodule AccrueAdmin.Storybook.Areas.BillingRecords do
  @moduledoc "Invoice and payment investigation area map with source-backed anchors."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3, area_link: 4]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1

  def variations,
    do: [%Variation{id: :billing_records, description: "Billing record investigation area"}]

  def coverage_rows, do: AdminCatalog.entry!("area.billing-records").state_matrix

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Invoices",
         [
           area_link(
             "screen.invoice.collection",
             "Invoice work queue",
             "invoice_collection_default"
           ),
           area_link("screen.invoice.detail", "Invoice detail", "invoice_detail_default"),
           area_link(
             "flow.invoice-investigation",
             "Explain an open invoice balance",
             "invoice_journey"
           )
         ]},
        {"Payments and refunds",
         [
           area_link("screen.payment.collection", "Payments list", "payment_collection_default"),
           area_link("screen.payment.detail", "Payment detail", "questioned_payment"),
           area_link("screen.payment.detail", "Payment detail examples", nil,
             reference: "storybook/pages/payment.story.exs"
           ),
           area_link(
             "flow.payment-investigation",
             "Investigate a payment and refund",
             "payment_journey"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.billing-records"
      intro="Look up an invoice, explain an open balance, or investigate a payment and refund."
      groups={@groups}
    />
    """
  end
end
