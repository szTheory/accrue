defmodule AccrueAdmin.Storybook.Components.PageHeader do
  @moduledoc false
  use PhoenixStorybook.Story, :component
  use Phoenix.Component

  alias AccrueAdmin.Components.PageHeader
  alias AccrueAdmin.Copy

  alias AccrueAdmin.Live.{
    ChargesLive,
    ConnectAccountsLive,
    CouponsLive,
    CustomersLive,
    DashboardLive,
    EventsLive,
    InvoicesLive,
    PromotionCodesLive,
    SubscriptionsLive,
    WebhookLive,
    WebhooksLive
  }

  alias AccrueAdmin.Storybook.{
    AdminCatalogActivityDevelopmentScenarios,
    AdminCatalogAuditDeliveryScenarios,
    AdminCatalogBillingRecordsScenarios,
    AdminCatalogCommercialScenarios,
    AdminCatalogConnectedAccountsScenarios,
    AdminCatalogCustomerBillingScenarios,
    PreviewSurface
  }

  alias PhoenixStorybook.Stories.Variation

  @headers [
    {:recent_activity, Copy.home_intro_headline(), DashboardLive,
     AdminCatalogActivityDevelopmentScenarios, "screen.activity-development.dashboard",
     "success"},
    {:customers, Copy.customers_list_heading(), CustomersLive,
     AdminCatalogCustomerBillingScenarios, "screen.customer.collection", "default"},
    {:stat_strip, Copy.subscriptions_index_breadcrumb(), SubscriptionsLive,
     AdminCatalogCustomerBillingScenarios, "screen.subscription.collection", "default"},
    {:invoices, Copy.invoices_list_heading(), InvoicesLive, AdminCatalogBillingRecordsScenarios,
     "screen.invoice.collection", "default"},
    {:payments, Copy.payments_list_heading(), ChargesLive, AdminCatalogBillingRecordsScenarios,
     "screen.payment.collection", "default"},
    {:audit_events, Copy.events_list_heading(), EventsLive, AdminCatalogAuditDeliveryScenarios,
     "screen.event.collection", "default"},
    {:webhooks, Copy.webhooks_list_heading(), WebhooksLive, AdminCatalogAuditDeliveryScenarios,
     "screen.webhook.collection", "default"},
    {:webhook_delivery, "Webhook delivery", WebhookLive, AdminCatalogAuditDeliveryScenarios,
     "screen.webhook.detail", "default"},
    {:connected_accounts, Copy.connect_accounts_list_heading(), ConnectAccountsLive,
     AdminCatalogConnectedAccountsScenarios, "screen.connected-account.collection", "default"},
    {:coupons, Copy.coupons_list_heading(), CouponsLive, AdminCatalogCommercialScenarios,
     "screen.coupon.collection", "default"},
    {:promotion_codes, Copy.promotion_codes_list_heading(), PromotionCodesLive,
     AdminCatalogCommercialScenarios, "screen.promotion-code.collection", "default"}
  ]

  def function, do: &__MODULE__.page_header_story/1
  def template, do: PreviewSurface.variation_template()

  def variations do
    [
      %Variation{
        id: :actions,
        description: "Subscriptions with page actions",
        attributes: %{page: :actions}
      }
      | Enum.map(@headers, fn {id, title, _screen, _scenarios, _entry, _state} ->
          %Variation{id: id, description: title, attributes: %{page: id}}
        end)
    ]
  end

  attr(:page, :atom, default: :actions)

  def page_header_story(%{page: :actions} = assigns) do
    ~H"""
    <PageHeader.page_header
      breadcrumb_group="Billing"
      breadcrumbs={[%{label: Copy.subscriptions_index_breadcrumb()}]}
      title={Copy.subscriptions_index_breadcrumb()}
    >
      <:description>
        <p class="ax-body"><%= Copy.subscriptions_route_line() %></p>
      </:description>
      <:actions>
        <a href="/billing/subscriptions?view=all" class="ax-button ax-button-secondary">
          View all subscriptions
        </a>
        <a href="/billing/customers" class="ax-button ax-button-primary">
          Find customer
        </a>
      </:actions>
    </PageHeader.page_header>
    """
  end

  def page_header_story(assigns) do
    {_id, _title, screen, scenarios, entry, state} =
      Enum.find(@headers, &(elem(&1, 0) == assigns.page))

    scenarios.assigns!(entry, state)
    |> Map.merge(%{
      storybook_header_preview?: true,
      storybook_static_preview?: true,
      storybook_static_sample?: false,
      summary_error?: false,
      payment_dom_suffix: "-header",
      events_dom_id: "events-header",
      __changed__: nil
    })
    |> screen.page_header()
  end
end
