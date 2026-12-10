defmodule AccrueAdmin.Copy.Subscription do
  @moduledoc false

  # Subscription detail (SubscriptionLive) — Phase 50, ADM-04

  def subscription_breadcrumb_subscriptions, do: "Subscriptions"

  def subscription_detail_eyebrow, do: "Subscription detail"

  def subscription_scope_label, do: "Active authorization scope"
  def subscription_provider_id_label, do: "Provider subscription ID"
  def subscription_evidence_unknown, do: "Charge amount unavailable"

  def subscription_action_result_message(:confirmed),
    do: "Subscription action recorded. The provider confirmed the subscription change."

  def subscription_action_result_message(:pending),
    do:
      "The provider requires another action. The subscription change remains pending; check scoped subscription activity for the next supported step."

  def subscription_action_result_message(:failed),
    do:
      "The provider rejected the action. No change was accepted. Review scoped subscription activity before preparing a new action."

  def subscription_action_result_message(:unconfirmed),
    do:
      "Outcome not confirmed. The request may have reached the provider. Check scoped subscription activity before deciding whether another action is needed. After reviewing it, reload this subscription before starting another action. Accrue will not retry automatically."

  def subscription_action_result_heading(:confirmed), do: "Subscription change confirmed"
  def subscription_action_result_heading(:pending), do: "Subscription change pending"
  def subscription_action_result_heading(:rejected), do: "Subscription action not submitted"
  def subscription_action_result_heading(:failed), do: "Subscription change rejected"
  def subscription_action_result_heading(:unconfirmed), do: "Outcome not confirmed"

  def subscription_kpi_section_aria_label, do: "Subscription lifecycle summary"

  def subscription_proration_create, do: "Create prorations"
  def subscription_proration_none, do: "No proration"
  def subscription_proration_always_invoice, do: "Always invoice"

  def subscription_kpi_status_label, do: "Status"
  def subscription_kpi_canonical_predicates_label, do: "Canonical predicates"
  def subscription_kpi_timeline_rows_label, do: "Timeline rows"

  def subscription_action_cancel_now, do: "Cancel immediately"
  def subscription_action_confirm_cancel_now, do: "Cancel subscription now"
  def subscription_action_dispatching_label, do: "Requesting immediate cancellation…"

  def subscription_action_review_heading(subscription_id),
    do: "Cancel subscription #{subscription_id} now"

  def subscription_action_cancel_now_consequence,
    do:
      "This requests immediate cancellation. Canceling renewal at period end is a separate action that can keep the current period in place."

  def subscription_action_dispatch_message(subscription_id),
    do:
      "Sending cancellation for subscription #{subscription_id}. Duplicate confirmation is blocked."

  def subscription_action_audit_message(source_event_id),
    do: "An admin audit row will be recorded." <> source_suffix(source_event_id)

  def subscription_step_up_challenge_message("cancel_now", subscription_id),
    do: "Verify canceling subscription #{subscription_id} now"

  def subscription_action_cancel_at_period_end, do: "Cancel renewal"
  def subscription_action_resume, do: "Resume subscription"
  def subscription_action_back_to_subscription, do: "Back to subscription"
  def subscription_action_swap_plan, do: "Change plan"
  def subscription_action_update_quantity, do: "Update quantity"
  def subscription_action_add_item, do: "Add item"
  def subscription_action_update_item_quantity, do: "Update item quantity"
  def subscription_action_remove_item, do: "Remove item"
  def subscription_action_pause_collection, do: "Pause collection"
  def subscription_action_create_comp_replacement, do: "Comp this subscription"
  def subscription_action_preview_heading, do: "Preview upcoming invoice"
  def subscription_action_preview_total_label, do: "Preview total"
  def subscription_action_item_id_label, do: "Subscription item"
  def subscription_action_quantity_label, do: "Quantity"

  def subscription_action_supported_change_guidance,
    do:
      "Stripe and Fake support preview-backed plan swaps plus operator-managed quantity and subscription-item changes on the official active-subscription-change lane."

  def subscription_action_single_item_quantity_guidance,
    do:
      "Quantity changes apply to the single-item subscription lane. Once add-on items exist, use item-level actions instead of the top-level quantity mutation."

  def subscription_action_default_guidance,
    do: "Default to cancel renewal and keep access through the paid-through date."

  def subscription_action_exception_guidance,
    do: "Use Cancel now only for explicit hard-stop, support-led, or compliance flows."

  def subscription_action_braintree_guidance,
    do:
      "Braintree supports immediate cancellation through Accrue.Billing.cancel/2 and bounded first-party plan swaps when the host configures :plan_resolver. Preview is unavailable for this provider, and scheduled end-of-period, reversible cancellation, pause, and unpause semantics remain host-owned or unsupported."

  def subscription_action_braintree_swap_setup_guidance,
    do:
      "Configure :plan_resolver before exposing Braintree swap_plan/3 through admin. Accrue needs host-owned plan metadata to resolve the target Braintree plan id and amount."

  def subscription_action_braintree_quantity_item_guidance,
    do:
      "Braintree does not expose first-party quantity or subscription-item mutations through Accrue. Keep those adjustments host-owned or move the customer onto a provider that supports the official active-subscription-change lane."

  def subscription_action_stripe_guidance,
    do:
      "Stripe can natively schedule end-of-period cancellation and resume that scheduled end when the subscription remains active. Fake mirrors the supported change flow locally for merge-blocking operator proof."

  def subscription_confirm_workflow_message(action_type, opts) do
    subscription_id =
      subscription_reference(Keyword.get(opts, :subscription_id, "this subscription"))

    customer_id = Keyword.get(opts, :customer_id, "this customer")
    source_event_id = Keyword.get(opts, :source_event_id)
    source = source_suffix(source_event_id)

    "#{subscription_action_label(action_type)} #{subscription_id}: This will #{subscription_billing_effect(action_type)} for customer #{customer_id} and record an admin audit row.#{source} Confirm subscription change."
  end

  def subscription_lifecycle_ended_label, do: "ended"

  def subscription_page_title, do: "Subscription"

  def subscriptions_list_first_run_empty_title, do: "No subscriptions yet."

  def subscriptions_list_first_run_empty_body,
    do: "Subscriptions appear after a customer completes checkout."

  def subscriptions_list_queue_empty_title, do: "Nothing at risk."

  def subscriptions_list_queue_empty_body,
    do: "No past-due or canceling subscriptions. View All to see every subscription."

  def subscriptions_list_filtered_empty_title, do: "No subscriptions match these filters."

  def subscriptions_list_filtered_empty_body,
    do: "Try a different search or reset the filters."

  def subscriptions_list_loading_label, do: "Loading subscriptions."

  def subscriptions_list_plan_amount_unavailable, do: "Plan and amount unavailable"

  # Subscriptions list reign (SubscriptionsLive) — Phase 209, REIGN-01/REIGN-02

  def subscriptions_index_breadcrumb, do: "Subscriptions"

  def subscriptions_invoice_queue_cta, do: "Open invoice queue"

  def subscriptions_health_verdict_healthy, do: "Healthy"

  def subscriptions_health_verdict_action_required, do: "Action required"

  def subscriptions_route_line,
    do: "Review subscription status, plans, and scheduled changes."

  def subscriptions_kpi_section_aria_label,
    do: "Subscription summary"

  defp subscription_action_label("cancel_now"), do: "Cancel subscription now"
  defp subscription_action_label("cancel_at_period_end"), do: "Cancel renewal"
  defp subscription_action_label("pause"), do: "Pause subscription collection"
  defp subscription_action_label("resume"), do: "Resume subscription"
  defp subscription_action_label("swap_plan"), do: "Change plan"
  defp subscription_action_label("update_quantity"), do: "Update subscription quantity"
  defp subscription_action_label("add_item"), do: "Add subscription item"
  defp subscription_action_label("update_item_quantity"), do: "Update subscription item quantity"
  defp subscription_action_label("remove_item"), do: "Remove subscription item"
  defp subscription_action_label("comp_subscription"), do: "Comp this subscription"
  defp subscription_action_label(action_type), do: "Run #{humanize_action(action_type)}"

  defp subscription_reference("this subscription"), do: "this subscription"

  defp subscription_reference(subscription_id) do
    value = to_string(subscription_id)

    if String.starts_with?(value, "subscription ") do
      value
    else
      "subscription #{value}"
    end
  end

  defp subscription_billing_effect("cancel_now"),
    do:
      "end service immediately where the provider supports it, unlike canceling renewal at period end, which may preserve the current billing period"

  defp subscription_billing_effect("cancel_at_period_end"),
    do:
      "turn off renewal now and preserve access through the current billing period where the processor supports that semantic"

  defp subscription_billing_effect("pause"),
    do: "pause collection without deleting the subscription record"

  defp subscription_billing_effect("resume"),
    do: "resume billing from the current subscription state"

  defp subscription_billing_effect("swap_plan"),
    do:
      "Swap plan stages a preview before commit where the provider supports upcoming-invoice previews. This will change the plan and apply the selected proration behavior"

  defp subscription_billing_effect("update_quantity"),
    do: "change the top-level subscription quantity"

  defp subscription_billing_effect("add_item"),
    do: "add a subscription item to the billing schedule"

  defp subscription_billing_effect("update_item_quantity"),
    do: "change the selected subscription item quantity"

  defp subscription_billing_effect("remove_item"),
    do: "remove the selected subscription item from future billing"

  defp subscription_billing_effect(action_type),
    do: "run #{humanize_action(action_type)} through the subscription workflow"

  defp source_suffix(nil), do: ""
  defp source_suffix(""), do: ""
  defp source_suffix(source_event_id), do: " Source event ##{source_event_id} will be linked."

  defp humanize_action(action_type) do
    action_type
    |> to_string()
    |> String.replace("_", " ")
  end
end
