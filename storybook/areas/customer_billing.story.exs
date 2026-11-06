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
    <section id={@area.id} class="ax-stack-lg" data-catalog-entry={@area.id} data-catalog-state="catalog" data-catalog-tier="Area">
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
        <section id="section.customer-billing.customer-search" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Customer search">
          <h3 class="ax-heading">Search and filter</h3>
          <p>Name, contact, owner ID, and processor ID can narrow the list. Owner types and default payment method state remain distinct filters.</p>
          <code>CustomersLive.customer_filter_fields/2 · DataTable.filter_toolbar/1</code>
        </section>
        <section id="section.customer-billing.customer-results" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Customer results">
          <h3 class="ax-heading">Customer results</h3>
          <p>Each row links to the customer detail and carries the current scoped return path. The same display label may belong to different customer IDs.</p>
          <code>CustomersLive.customer_link/5 · Queries.Customers.list/1</code>
        </section>
        <section id="section.customer-billing.customer-empty" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Customer empty state">
          <h3 class="ax-heading">Empty results</h3>
          <p>A filtered-empty list keeps its query context and offers a reset destination. The customer detail story also covers empty related record groups.</p>
          <code>CustomersLive.empty_reason/2 · CustomerPageScenarios.empty_records</code>
        </section>
        <section id="section.customer-billing.customer-identity" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer identity">
          <h3 class="ax-heading">Customer identity and owner</h3>
          <p>The billed customer, raw billed-owner ID, current Admin, and event actor occupy separate roles. Host identity for the owner ID remains unknown.</p>
          <code>CustomerLive.customer_page/1 · OwnerScope</code>
        </section>
        <section id="section.customer-billing.customer-record-sets" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer record sets">
          <h3 class="ax-heading">Related billing records</h3>
          <p>Subscriptions, invoices, and charges remain visible as separate groups, including an explicit empty-record scenario.</p>
          <code>section[aria-label='Customer record sets']</code>
        </section>
        <section id="section.customer-billing.customer-evidence" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer evidence">
          <h3 class="ax-heading">Evidence and activity</h3>
          <p>Incomplete or unavailable projections are shown with their source and observation limits; they do not infer a payment failure.</p>
          <code>CustomerLive.load_activity/2 · CustomerPageScenarios.incomplete_evidence</code>
        </section>
        <section id="section.customer-billing.customer-actions" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customer_live.ex" aria-label="Customer actions">
          <h3 class="ax-heading">Payment-method actions</h3>
          <p>Supported actions have a review and confirmation boundary. The story renders states without dispatching an action.</p>
          <code>open_payment_method_action · confirm_payment_method_action</code>
        </section>
      </section>

      <section id="section.customer-billing.subscriptions" class="ax-card ax-stack-sm" aria-label="Subscription investigation">
        <h2 class="ax-heading-md">Subscription records</h2>
        <p>Review the past-due or ending work queue, widen to all subscriptions, and follow the scoped customer and subscription links.</p>
        <a href="/pages/customer-billing" data-catalog-child={@subscriptions.id}>Open the subscription queue states</a>
        <a href="/pages/subscription" data-catalog-child={@subscription_detail.id}>Open the existing subscription detail story</a>
        <section id="section.customer-billing.subscription-filters" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Subscription filters">
          <h3 class="ax-heading">Queue filters</h3>
          <p>Search by customer or processor and narrow the queue by supported subscription status.</p>
          <code>SubscriptionsLive.subscription_filter_fields/0 · data_table_filter</code>
        </section>
        <section id="section.customer-billing.subscription-queue" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Subscription queue">
          <h3 class="ax-heading">Past-due or ending queue</h3>
          <p>The default view preserves locally projected status and owner information; event freshness remains a detail-level evidence question.</p>
          <code>SubscriptionsLive.default_queue_status/0 · Queries.Subscriptions.list/1</code>
        </section>
        <section id="section.customer-billing.subscription-empty" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Subscription empty state">
          <h3 class="ax-heading">Empty queue or filtered results</h3>
          <p>The story distinguishes the default work queue, all-subscriptions view, and a query with no matches.</p>
          <code>SubscriptionsLive.empty_reason/2 · filtered-empty state</code>
        </section>
      </section>

      <section id="section.customer-billing.investigation-flow" class="ax-card ax-stack-sm" aria-label="Customer to subscription flow">
        <h2 class="ax-heading-md">Customer to subscription investigation</h2>
        <p>Keep the support actor, billed customer, billed owner, and unknown event actor distinct while following review and recovery steps.</p>
        <a href="/flows/customer-billing" data-catalog-child={@flow.id}>Inspect the ordered investigation flow</a>
        <section id="section.customer-billing.flow-entry" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/customers_live.ex" aria-label="Flow entry">
          <h3 class="ax-heading">Entry and customer review</h3>
          <p>Start from a customer or subscription list and carry organization scope into the destination.</p>
        </section>
        <section id="section.customer-billing.flow-review" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/subscription_live.ex" aria-label="Flow review">
          <h3 class="ax-heading">Review and step-up</h3>
          <p>Review the target facts and complete step-up only in the mounted Admin interaction.</p>
        </section>
        <section id="section.customer-billing.flow-action" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/subscription_live.ex" aria-label="Flow action">
          <h3 class="ax-heading">Dispatch and result</h3>
          <p>Confirmed, pending, failed, and unconfirmed outcomes have separate meanings.</p>
        </section>
        <section id="section.customer-billing.flow-recovery" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/subscription_live.ex" aria-label="Flow recovery">
          <h3 class="ax-heading">Recovery</h3>
          <p>Check scoped activity after an unconfirmed outcome before choosing another action.</p>
        </section>
        <section id="section.customer-billing.flow-return" class="ax-stack-sm" data-source-path="accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" aria-label="Flow return">
          <h3 class="ax-heading">Return context</h3>
          <p>Return with the organization scope and queue view intact.</p>
        </section>
      </section>

      <p class="ax-body-sm">Static scenario facts do not establish mounted authorization, live host identity, action dispatch, persistence, provider completion, or operator comprehension.</p>
    </section>
    """
  end
end
