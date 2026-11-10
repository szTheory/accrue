defmodule AccrueAdmin.Storybook.Areas.CustomerBilling do
  @moduledoc "Source-linked customer billing area map with links to its screens and investigation flow."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory

  def doc, do: "Screen and flow index for customer billing support work."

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
    <section id={@area.id} class="ax-stack-lg ax-area-catalog" data-catalog-entry={@area.id} data-catalog-state="catalog" data-catalog-tier="Area">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@area.audience}</p>
        <h1 class="ax-heading-xl">Find a customer or review a subscription</h1>
        <p class="ax-body">Choose a screen to inspect its production-backed UI, or follow the investigation from customer to supported next step.</p>
      </header>

      <section class="ax-stack-sm" aria-label="Customer billing screens">
        <div>
          <h2 class="ax-heading-md">Screens</h2>
          <p class="ax-body-sm">Open a screen story to inspect its sample state and production-shared interface.</p>
        </div>
        <nav class="ax-area-story-grid" aria-label="Customer billing screens">
          <a class="ax-area-story-link" href={AdminCatalogStory.area_child_href(@customers)} data-catalog-child={@customers.id} data-area-screen={@customers.id}>
            <span class="ax-area-story-title">Customer list</span>
            <span class="ax-area-story-action" aria-hidden="true">Open screen →</span>
            <span class="ax-area-story-description">Search, filter, and open a customer within the active owner scope.</span>
          </a>
          <a class="ax-area-story-link" href={AdminCatalogStory.area_child_href(@customer_detail)} data-catalog-child={@customer_detail.id} data-area-screen={@customer_detail.id}>
            <span class="ax-area-story-title">Customer details</span>
            <span class="ax-area-story-action" aria-hidden="true">Open screen →</span>
            <span class="ax-area-story-description">Review identity, owner scope, related billing records, and activity.</span>
          </a>
          <a class="ax-area-story-link" href={AdminCatalogStory.area_child_href(@subscriptions)} data-catalog-child={@subscriptions.id} data-area-screen={@subscriptions.id}>
            <span class="ax-area-story-title">Subscription list</span>
            <span class="ax-area-story-action" aria-hidden="true">Open screen →</span>
            <span class="ax-area-story-description">Review the past-due or ending queue, or broaden to all subscriptions.</span>
          </a>
          <a class="ax-area-story-link" href={AdminCatalogStory.area_child_href(@subscription_detail)} data-catalog-child={@subscription_detail.id} data-area-screen={@subscription_detail.id}>
            <span class="ax-area-story-title">Subscription details</span>
            <span class="ax-area-story-action" aria-hidden="true">Open screen →</span>
            <span class="ax-area-story-description">Inspect subscription status, evidence, and supported next actions.</span>
          </a>
        </nav>
      </section>

      <section class="ax-stack-sm" aria-label="Customer billing investigation flow">
        <h2 class="ax-heading-md">Flow</h2>
        <a class="ax-area-story-link ax-area-flow-link" href={AdminCatalogStory.area_child_href(@flow)} data-catalog-child={@flow.id} data-area-flow={@flow.id}>
          <span class="ax-area-story-title">Customer to subscription investigation</span>
          <span class="ax-area-story-action" aria-hidden="true">Open flow →</span>
          <span class="ax-area-story-description">Follow the review, supported action, outcome, and scoped return.</span>
        </a>
      </section>

      <details class="ax-area-map-details">
        <summary>Maintainer reference</summary>
        <div class="ax-area-map-content">
          <p class="ax-area-map-intro">Source notes for the screens and investigation flow above.</p>

      <section id="section.customer-billing.customers" class="ax-card ax-stack-sm" aria-label="Customer investigation">
        <h2 class="ax-heading-md">Customer records</h2>
        <p>Search by customer name, contact, owner ID, or processor ID. The displayed owner ID is observed data; the host identity mapping is not known here.</p>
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

        </div>
      </details>

    </section>
    """
  end
end
