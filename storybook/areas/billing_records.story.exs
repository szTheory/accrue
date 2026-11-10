defmodule AccrueAdmin.Storybook.Areas.BillingRecords do
  @moduledoc "Invoice and payment investigation area map with source-backed anchors."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc, do: "Billing work queues, source-linked invoice sections and investigation flow."
  def function, do: &__MODULE__.render/1
  def navigation, do: [{:billing_records, "Billing records", nil}]

  def variations,
    do: [%Variation{id: :billing_records, description: "Billing record investigation area"}]

  def coverage_rows, do: AdminCatalog.entry!("area.billing-records").state_matrix

  def render(assigns) do
    area = AdminCatalog.entry!("area.billing-records")

    assigns =
      Phoenix.Component.assign(assigns,
        area: area,
        sections: area.section_records,
        invoice_collection: AdminCatalog.entry!("screen.invoice.collection"),
        invoice_detail: AdminCatalog.entry!("screen.invoice.detail"),
        invoice_flow: AdminCatalog.entry!("flow.invoice-investigation"),
        payment_collection: AdminCatalog.entry!("screen.payment.collection"),
        payment_detail: AdminCatalog.entry!("screen.payment.detail"),
        payment_flow: AdminCatalog.entry!("flow.payment-investigation")
      )

    ~H"""
    <section id={@area.id} class="ax-stack-lg" data-catalog-entry={@area.id} data-catalog-state="catalog" data-catalog-tier="Area">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@area.audience}</p>
        <h1 class="ax-heading-xl">Billing record investigation</h1>
        <p class="ax-body">{@area.job}</p>
        <p class="ax-body-sm">The billed customer, billed owner, current Admin, and event actor remain distinct. Host identity for a raw owner ID is unknown.</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Invoice investigation">
        <h2 class="ax-heading-md">Invoice investigation</h2>
        <p>Find an invoice by its stored identity and billing facts, review evidence and supported next steps, then return to the scoped queue.</p>
        <a href={AdminCatalogStory.area_child_href(@invoice_collection, %{"tab" => "invoice_collection_default"})} data-catalog-child={@invoice_collection.id}>Open the invoice work queue</a>
        <a href={AdminCatalogStory.area_child_href(@invoice_detail, %{"tab" => "invoice_detail_default"})} data-catalog-child={@invoice_detail.id}>Open the invoice detail state</a>
        <a href={AdminCatalogStory.area_child_href(@invoice_flow, %{"tab" => "invoice_journey"})} data-catalog-child={@invoice_flow.id}>Inspect the invoice investigation flow</a>
        <section :for={section <- Enum.filter(@sections, &String.starts_with?(&1.id, "section.billing-records.invoice-"))} id={section.id} class="ax-stack-sm" data-catalog-section={section.id} data-source-path={section.source_ref.path} aria-label={section.label}>
          <h3 class="ax-heading">{section.label}</h3>
          <p>{section.job}</p>
          <code>{section.source_ref.path} · {section.source_ref.locator}</code>
        </section>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Payment investigation">
        <h2 class="ax-heading-md">Payment and refund investigation</h2>
        <p>Keep the local charge, provider identity, billed customer and unknown event actor distinct. Review processor-specific capability and the exact refundable balance before any mounted action.</p>
        <a href={AdminCatalogStory.area_child_href(@payment_collection, %{"tab" => "payment_collection_default"})} data-catalog-child={@payment_collection.id}>Open the payment work queue</a>
        <a href={AdminCatalogStory.area_child_href(@payment_detail, %{"tab" => "questioned_payment"})} data-catalog-child={@payment_detail.id}>Open the payment detail states</a>
        <a href={AdminCatalogStory.area_child_href(@payment_detail)} data-catalog-reference="storybook/pages/payment.story.exs">Open the existing whole-payment story</a>
        <a href={AdminCatalogStory.area_child_href(@payment_flow, %{"tab" => "payment_journey"})} data-catalog-child={@payment_flow.id}>Inspect the ordered refund investigation flow</a>
        <section :for={section <- Enum.filter(@sections, &String.starts_with?(&1.id, "section.billing-records.payment-"))} id={section.id} class="ax-stack-sm" data-catalog-section={section.id} data-source-path={section.source_ref.path} aria-label={section.label}>
          <h3 class="ax-heading">{section.label}</h3>
          <p>{section.job}</p>
          <code>{section.source_ref.path} · {section.source_ref.locator}</code>
        </section>
      </section>

      <p class="ax-body-sm">Static scenario facts do not establish mounted authorization, live host identity, action dispatch, persistence, provider completion, or operator comprehension.</p>
    </section>
    """
  end
end
