Code.ensure_compiled!(AccrueAdmin.Storybook.SubscriptionScenarios)
Code.ensure_compiled!(AccrueAdmin.Storybook.CustomerBillingInvestigationRecords)

defmodule AccrueAdmin.Storybook.SubscriptionPageScenarios do
  @moduledoc false

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Live.SubscriptionLive
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Storybook.CustomerBillingInvestigationRecords
  alias AccrueAdmin.Storybook.SubscriptionScenarios

  @scenarios [:active, :scheduled_cancellation, :incomplete_evidence]
  @snapshots [
    :canonical,
    :review_cancel_now,
    :awaiting_step_up,
    :dispatching,
    :result_confirmed,
    :result_pending,
    :result_failed,
    :result_unconfirmed
  ]
  @attribution %{
    actor: "vendor billing support operator",
    job: "understand subscription state and choose a supported next action",
    input_source: "deterministic Cadence scenario facts",
    production_renderer: "AccrueAdmin.Live.SubscriptionLive.subscription_page/1",
    proof_lane:
      "static whole-page render; organization names from matching scope; no host person lookup"
  }
  @allowed_attributes Map.keys(@attribution) ++ [:scenario, :snapshot]

  @doc "Lists the canonical whole subscription detail situations."
  def list, do: @scenarios

  @doc "Returns the page-level static-review attribution for a supported scenario."
  def attributes(scenario), do: attributes(scenario, :canonical)

  def attributes(scenario, :canonical) when scenario in @scenarios do
    Map.merge(@attribution, %{scenario: scenario, snapshot: :canonical})
  end

  def attributes(:active, snapshot) when snapshot in @snapshots do
    Map.merge(@attribution, %{scenario: :active, snapshot: snapshot})
  end

  def attributes(scenario, snapshot),
    do:
      raise(
        ArgumentError,
        "unsupported whole subscription page scenario/snapshot: #{inspect({scenario, snapshot})}"
      )

  @doc "Builds production renderer assigns from validated facts without starting Repo."
  def assigns!(input) do
    {scenario, snapshot} = scenario!(input)
    base = SubscriptionScenarios.assigns!(scenario)
    subscription = base.subscription
    customer = base.customer
    scope = base.current_owner_scope
    mount_path = base.admin_mount_path

    destination =
      ScopedPath.return_destination(
        mount_path,
        nil,
        scope,
        subscription.customer_id,
        "/subscriptions"
      )

    page =
      Map.merge(base, %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/subscriptions", scope),
        page_title: Copy.subscription_page_title(),
        theme: "system",
        active_organization_name:
          scope.organization_display_name || scope.organization_slug || "selected organization",
        return_path: destination.path,
        return_label: destination.label,
        related_items: SubscriptionLive.related_items(subscription, mount_path, scope, destination.path),
        timeline_events: if(scenario == :incomplete_evidence, do: [], else: [creation_event(subscription)]),
        timeline_events_loaded?: true,
        raw_json_loaded?: false,
        proration_options: proration_options(),
        drawer_action_type: nil,
        pending_action: nil,
        dispatch_state: :idle,
        step_up_pending: false,
        step_up_challenge: nil,
        step_up_error: nil
      })
      |> Map.put(:customer, customer)

    apply_snapshot(page, snapshot)
  end

  @doc "Builds the static subscription panel from the same Riverside customer and owner scope."
  def investigation_assigns!(context, snapshot) when is_binary(snapshot) do
    case Enum.find(@snapshots, &(Atom.to_string(&1) == snapshot)) do
      nil ->
        raise ArgumentError,
              "unsupported Riverside subscription snapshot: #{inspect(snapshot)}"

      snapshot_atom ->
        investigation_assigns!(context, snapshot_atom)
    end
  end

  def investigation_assigns!(context, snapshot) when snapshot in @snapshots do
    %{customer: customer, subscription: subscription, owner_scope: scope} =
      CustomerBillingInvestigationRecords.records!(context)

    base = assigns!(:active)
    mount_path = base.admin_mount_path

    return_path =
      ScopedPath.build(mount_path, "/subscriptions", scope, %{
        "view" => "all",
        "q" => customer.email,
        "customer_id" => customer.id
      })

    page =
      Map.merge(base, %{
        subscription: subscription,
        customer: customer,
        current_owner_scope: scope,
        current_admin: scope.current_admin,
        active_organization_name: scope.organization_display_name,
        current_path: ScopedPath.build(mount_path, "/subscriptions/#{subscription.id}", scope),
        return_path: return_path,
        return_label: "Back to Riverside Dental subscriptions",
        related_items: SubscriptionLive.related_items(subscription, mount_path, scope, return_path),
        timeline_events: [creation_event(subscription)],
        timeline_events_loaded?: true,
        raw_json_loaded?: false,
        drawer_action_type: nil,
        pending_action: nil,
        dispatch_state: :idle,
        step_up_pending: false,
        step_up_challenge: nil,
        step_up_error: nil
      })

    apply_snapshot(page, snapshot)
  end

  def investigation_assigns!(_context, snapshot),
    do: raise(ArgumentError, "unsupported Riverside subscription snapshot: #{inspect(snapshot)}")

  defp scenario!(scenario) when scenario in @scenarios, do: {scenario, :canonical}

  defp scenario!(attributes) when is_map(attributes) do
    scenario = Map.fetch!(attributes, :scenario)
    snapshot = Map.get(attributes, :snapshot, :canonical)
    expected = attributes(scenario, snapshot)
    unknown = Map.keys(attributes) -- @allowed_attributes

    mismatch =
      Enum.find(expected, fn {key, value} ->
        Map.has_key?(attributes, key) and Map.get(attributes, key) != value
      end)

    cond do
      unknown != [] ->
        raise ArgumentError, "whole page input contains unsupported fields: #{inspect(unknown)}"

      mismatch ->
        raise ArgumentError, "whole page attribution does not match the static review contract"

      attributes != expected ->
        raise ArgumentError, "whole page attribution is incomplete"

      true ->
        {scenario, snapshot}
    end
  end

  defp scenario!(input),
    do:
      raise(
        ArgumentError,
        "whole page input must be a supported scenario or attribution map: #{inspect(input)}"
      )

  defp apply_snapshot(page, :canonical), do: page

  defp apply_snapshot(page, :review_cancel_now),
    do: put_review(page, :staged)

  defp apply_snapshot(page, :awaiting_step_up) do
    page
    |> put_review(:awaiting_step_up)
    |> Map.merge(%{
      step_up_pending: true,
      step_up_challenge: %{
        kind: :totp,
        message:
          Copy.Subscription.subscription_step_up_challenge_message(
            "cancel_now",
            page.subscription.id
          )
      }
    })
  end

  defp apply_snapshot(page, :dispatching), do: put_review(page, :dispatching)
  defp apply_snapshot(page, :result_confirmed), do: put_result(page, :confirmed)
  defp apply_snapshot(page, :result_pending), do: put_result(page, :pending)
  defp apply_snapshot(page, :result_failed), do: put_result(page, :failed)
  defp apply_snapshot(page, :result_unconfirmed), do: put_result(page, :unconfirmed)

  defp put_review(page, state) do
    subscription = page.subscription
    scope = page.current_owner_scope

    action = %{
      type: "cancel_now",
      new_price_id: nil,
      new_quantity: nil,
      item_id: nil,
      pause_behavior: "void",
      proration: "create_prorations",
      source_event_id: nil,
      source_webhook_event_id: nil,
      subscription_id: subscription.id,
      review_actor_id: scope.current_admin.id,
      review_scope:
        {scope.mode, scope.organization_id, scope.organization_slug, scope.platform_admin?,
         scope.admin_org_ids}
    }

    Map.merge(page, %{
      drawer_action_type: action.type,
      pending_action: action,
      dispatch_state: state
    })
  end

  defp put_result(page, :confirmed) do
    ended_at = ~U[2026-11-23 15:44:00Z]
    subscription = %{page.subscription | status: :canceled, ended_at: ended_at, cancel_at_period_end: false}

    event = %{
      id: "48306",
      type: "subscription.canceled",
      actor_type: "admin",
      actor_id: nil,
      inserted_at: ended_at
    }

    page
    |> Map.put(:subscription, subscription)
    |> Map.update!(:timeline_events, &[event | &1])
    |> show_result(:confirmed)
  end

  defp put_result(page, kind), do: show_result(page, kind)

  defp show_result(page, kind) do
    subscription = page.subscription
    scope = page.current_owner_scope

    result = %{
      kind: kind,
      message: SubscriptionLive.action_result_message(kind),
      href:
        SubscriptionLive.action_activity_path(
          page.admin_mount_path,
          scope,
          subscription.id
        ),
      link_label: Copy.subscription_action_activity_link_label()
    }

    Map.merge(page, %{
      action_result: result,
      drawer_action_type: nil,
      pending_action: nil,
      dispatch_state: :submitted
    })
  end

  defp default_brand do
    AccrueAdmin.Storybook.PreviewBrand.brand()
  end

  defp proration_options do
    [
      %{value: "create_prorations", label: Copy.subscription_proration_create()},
      %{value: "none", label: Copy.subscription_proration_none()},
      %{value: "always_invoice", label: Copy.subscription_proration_always_invoice()}
    ]
  end

  defp creation_event(subscription) do
    %{
      id: "48112",
      type: "subscription.created",
      actor_type: "webhook",
      actor_id: nil,
      inserted_at: subscription.inserted_at || subscription.current_period_start
    }
  end
end
