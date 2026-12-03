defmodule AccrueAdmin.Storybook.FlowStory do
  @moduledoc false

  import Phoenix.Component, only: [assign: 2, sigil_H: 2]

  alias AccrueAdmin.Storybook.Flows

  @groups [
    {"customer_billing", "Customer billing", Flows.CustomerBilling,
     [
       {"subscription_cancellation", "Investigate a subscription cancellation",
        "flow.customer-subscription-investigation"}
     ]},
    {"billing_records", "Invoices and payments", Flows.BillingRecords,
     [
       {"invoice_investigation", "Invoice investigation", "flow.invoice-investigation"},
       {"payment_investigation", "Payment and refund", "flow.payment-investigation"}
     ]},
    {"activity_development", "Recent activity", Flows.ActivityDevelopment,
     [{"invoice_payment", "Check an invoice payment", "flow.activity-development-review"}]},
    {"recovery", "Payment recovery", Flows.Recovery,
     [
       {"campaign_investigation", "Investigate a payment retry",
        "flow.recovery-campaign-investigation"}
     ]},
    {"audit_delivery", "Audit Events and Webhooks", Flows.AuditDelivery,
     [
       {"event_investigation", "Event investigation", "flow.event-investigation"},
       {"webhook_recovery", "Webhook recovery", "flow.webhook-recovery"}
     ]},
    {"commercial", "Commercial", Flows.Commercial,
     [
       {"coupon_review", "Coupon review", "flow.coupon-review"},
       {"promotion_code_review", "Promotion-code review", "flow.promotion-code-review"}
     ]},
    {"connected_accounts", "Connect", Flows.ConnectedAccounts,
     [
       {"account_investigation", "Check a connected account",
        "flow.connected-account-investigation"}
     ]}
  ]

  @flows for {group, _label, renderer, flows} <- @groups,
             {slug, _title, id} <- flows,
             into: %{},
             do: {id, {group, slug, renderer}}

  @names for {group, label, _renderer, flows} <- @groups,
             {path, name} <- [
               {group, label}
               | Enum.map(flows, fn {slug, title, _id} -> {group <> "/" <> slug, title} end)
             ],
             into: %{},
             do: {"/flows/" <> path, name}

  # Keep the backing folders distinct from the overview stories in Phoenix Storybook.
  @story_sources for {group, _, _, flows} <- @groups,
                     {slug, _, _} <- flows,
                     into: %{},
                     do: {"/flows/#{group}/#{slug}", "/flows/#{group}_stories/#{slug}"}
  @story_paths Map.new(@story_sources, fn {path, source} -> {source, path} end)

  defmacro __using__(opts) do
    quote bind_quoted: [opts: opts] do
      use PhoenixStorybook.Story, :page

      @flow_entry Keyword.fetch!(opts, :entry)

      def render(assigns), do: AccrueAdmin.Storybook.FlowStory.render_flow(assigns, @flow_entry)
    end
  end

  def groups, do: @groups
  def name(path), do: Map.get(@names, path)
  def source_path(path), do: Map.get(@story_sources, "/" <> String.trim_leading(path, "/"), path)
  def public_path(path), do: Map.get(@story_paths, path, path)
  def source_folder(group), do: "/flows/#{group}_stories"

  def path(entry_id) do
    {group, slug, _renderer} = Map.fetch!(@flows, entry_id)
    "/flows/#{group}/#{slug}"
  end

  def story_ref(entry_id), do: "storybook" <> source_path(path(entry_id)) <> ".story.exs"

  def render_group(assigns, group) do
    {^group, label, _renderer, flows} = List.keyfind(@groups, group, 0)
    assigns = assign(assigns, group: group, label: label, flows: flows)

    ~H"""
    <nav aria-label={@label <> " flows"} class="psb">
      <ul role="list" class="psb psb:divide-y psb:divide-slate-200 psb:dark:divide-slate-700">
        <li :for={{slug, title, _id} <- @flows}>
          <a
            href={@group <> "/" <> slug}
            class="psb psb:block psb:py-3 psb:font-medium psb:text-indigo-600 psb:hover:underline psb:dark:text-sky-400"
          >
            {title}
          </a>
        </li>
      </ul>
    </nav>
    """
  end

  def render_flow(assigns, entry_id) do
    {group, _slug, renderer} = Map.fetch!(@flows, entry_id)

    body =
      assigns
      |> Map.delete(:tab)
      |> Map.put(:entry_id, entry_id)
      |> renderer.render()
      |> AccrueAdmin.Storybook.AdminCatalogStory.nested_preview()

    assigns =
      assign(assigns,
        body: body,
        group_href: "../" <> group,
        group_label: name("/flows/" <> group)
      )

    ~H"""
    <template data-storybook-parent-href={@group_href} data-storybook-parent-label={@group_label}></template>
    {@body}
    """
  end
end
