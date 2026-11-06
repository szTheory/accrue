defmodule AccrueAdmin.Storybook.Areas.CustomerBilling do
  @moduledoc "Source-linked customer billing area map with links to its screens and investigation flow."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog

  def doc,
    do:
      "Customer and subscription routes, user-facing groups, and evidence-bounded investigation flow."

  def function, do: &__MODULE__.render/1
  def navigation, do: [{:customer_billing, "Customer billing", nil}]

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
      Phoenix.Component.assign(assigns,
        area: AdminCatalog.entry!("area.customer-billing"),
        customers: AdminCatalog.entry!("screen.customer.collection"),
        customer_detail: AdminCatalog.entry!("screen.customer.detail"),
        subscriptions: AdminCatalog.entry!("screen.subscription.collection"),
        subscription_detail: AdminCatalog.entry!("screen.subscription.detail"),
        flow: AdminCatalog.entry!("flow.customer-subscription-investigation")
      )

    ~H"""
    <section id="section.customer-billing" class="ax-stack-lg" data-catalog-entry={@area.id} data-catalog-state="catalog" data-catalog-tier="Area">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@area.audience}</p>
        <h1 class="ax-heading-xl">Customer billing investigation</h1>
        <p class="ax-body">{@area.job}</p>
      </header>

      <section id="section.customer-billing.customers" class="ax-card ax-stack-sm" aria-label="Customer investigation">
        <h2 class="ax-heading-md">Customer records</h2>
        <p>Search by customer name, contact, owner ID, or processor ID. The displayed owner ID is observed data; the host identity mapping is not known here.</p>
        <a href="/pages/customer-billing" data-catalog-child={@customers.id}>Open the customer list and detail states</a>
        <a href="/pages/customer" data-catalog-child={@customer_detail.id}>Open the existing customer detail story</a>
      </section>

      <section id="section.customer-billing.subscriptions" class="ax-card ax-stack-sm" aria-label="Subscription investigation">
        <h2 class="ax-heading-md">Subscription records</h2>
        <p>Review the past-due or ending work queue, widen to all subscriptions, and follow the scoped customer and subscription links.</p>
        <a href="/pages/customer-billing" data-catalog-child={@subscriptions.id}>Open the subscription queue states</a>
        <a href="/pages/subscription" data-catalog-child={@subscription_detail.id}>Open the existing subscription detail story</a>
      </section>

      <section id="section.customer-billing.investigation-flow" class="ax-card ax-stack-sm" aria-label="Customer to subscription flow">
        <h2 class="ax-heading-md">Customer to subscription investigation</h2>
        <p>Keep the support actor, billed customer, billed owner, and unknown event actor distinct while following review and recovery steps.</p>
        <a href="/flows/customer-billing" data-catalog-child={@flow.id}>Inspect the ordered investigation flow</a>
      </section>

      <p class="ax-body-sm">Static scenario facts do not establish mounted authorization, live host identity, action dispatch, persistence, provider completion, or operator comprehension.</p>
    </section>
    """
  end
end
