defmodule AccrueAdmin.Storybook.Areas.CustomerBilling do
  @moduledoc "Source-linked customer billing area map with links to its screens and investigation flow."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 2, area_screen: 3]

  def function, do: &__MODULE__.render/1

  def variations do
    [
      %PhoenixStorybook.Stories.Variation{
        id: :customer_billing,
        description: "Customer billing investigation area"
      }
    ]
  end

  def coverage_rows, do: AdminCatalog.entry!("area.customer-billing").state_matrix

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Customers",
         [
           area_screen("screen.customer.collection", "Customer list", "customers/overview"),
           area_screen("screen.customer.detail", "Customer details", "customers/customer_detail")
         ]},
        {"Subscriptions",
         [
           area_screen(
             "screen.subscription.collection",
             "Subscription list",
             "subscriptions/overview"
           ),
           area_screen(
             "screen.subscription.detail",
             "Subscription details",
             "subscriptions/subscription_detail"
           )
         ]},
        {"Flows",
         [
           area_link(
             "flow.customer-subscription-investigation",
             "Customer to subscription investigation"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.customer-billing"
      intro="Find a customer, check their billing details, or follow a subscription request."
      groups={@groups}
    >
      <:reference>
        <div class="psb psb:space-y-4 psb:pl-4">
          <section id="section.customer-billing.customers" aria-label="Customer investigation">
            <h3 class="psb psb:font-semibold">Customer records</h3>
            <section id="section.customer-billing.customer-search" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Customer search">
              <p>Search and filter</p>
            </section>
            <section id="section.customer-billing.customer-results" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Customer results">
              <p>Customer results</p>
            </section>
            <section id="section.customer-billing.customer-empty" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Customer empty state">
              <p>Empty results</p>
            </section>
            <section id="section.customer-billing.customer-identity" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer identity">
              <p>Customer identity and owner</p>
            </section>
            <section id="section.customer-billing.customer-record-sets" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer record sets">
              <p>Related billing records</p>
            </section>
            <section id="section.customer-billing.customer-evidence" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer evidence">
              <p>Evidence and activity</p>
            </section>
            <section id="section.customer-billing.customer-actions" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer actions">
              <p>Payment-method actions</p>
            </section>
          </section>

          <section id="section.customer-billing.subscriptions" aria-label="Subscription investigation">
            <h3 class="psb psb:font-semibold">Subscription records</h3>
            <section id="section.customer-billing.subscription-filters" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Subscription filters">
              <p>Queue filters</p>
            </section>
            <section id="section.customer-billing.subscription-queue" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Subscription queue">
              <p>Past-due or ending queue</p>
            </section>
            <section id="section.customer-billing.subscription-empty" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Subscription empty state">
              <p>Empty queue or filtered results</p>
            </section>
          </section>

          <section id="section.customer-billing.investigation-flow" aria-label="Customer to subscription flow">
            <h3 class="psb psb:font-semibold">Customer to subscription investigation</h3>
            <section id="section.customer-billing.flow-entry" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Flow entry">
              <p>Entry and customer review</p>
            </section>
            <section id="section.customer-billing.flow-review" data-source-path="accrue_admin/lib/accrue_admin/live/subscription_live.ex" aria-label="Flow review">
              <p>Review and step-up</p>
            </section>
            <section id="section.customer-billing.flow-action" data-source-path="accrue_admin/lib/accrue_admin/live/subscription_live.ex" aria-label="Flow action">
              <p>Dispatch and result</p>
            </section>
            <section id="section.customer-billing.flow-recovery" data-source-path="accrue_admin/lib/accrue_admin/live/subscription_live.ex" aria-label="Flow recovery">
              <p>Recovery</p>
            </section>
            <section id="section.customer-billing.flow-return" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Flow return">
              <p>Return context</p>
            </section>
          </section>
        </div>
      </:reference>
    </AdminCatalogStory.area_index>
    """
  end
end
