defmodule AccrueAdmin.Storybook.Pages.Subscription do
  @moduledoc """
  Whole subscription detail page rendered by SubscriptionLive's production component.

  Variations carry deterministic story facts only. They do not establish mounted
  authorization, persistence, action dispatch, or provider completion.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Live.SubscriptionLive
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.SubscriptionPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @page_states %{
    active: {:active, :canonical},
    scheduled_cancellation: {:scheduled_cancellation, :canonical},
    incomplete_evidence: {:incomplete_evidence, :canonical},
    review_cancel_now: {:active, :review_cancel_now},
    awaiting_step_up: {:active, :awaiting_step_up},
    dispatching: {:active, :dispatching},
    result_confirmed: {:active, :result_confirmed},
    result_pending: {:active, :result_pending},
    result_failed: {:active, :result_failed},
    result_unconfirmed: {:active, :result_unconfirmed}
  }

  def doc do
    "Complete subscription detail page rendered through its production LiveView owner."
  end

  # PhoenixStorybook page stories select their supported presentations through
  # navigation tabs. The `variation_id` query parameter is only read for
  # component/live_component stories by PhoenixStorybook 1.2.
  def navigation do
    [
      {:active, "Active"},
      {:scheduled_cancellation, "Scheduled cancellation"},
      {:incomplete_evidence, "Incomplete evidence"},
      {:review_cancel_now, "Cancel review"},
      {:awaiting_step_up, "Step-up review"},
      {:dispatching, "Dispatching"},
      {:result_confirmed, "Confirmed result"},
      {:result_pending, "Pending result"},
      {:result_failed, "Failed result"},
      {:result_unconfirmed, "Outcome not confirmed"}
    ]
  end

  def variations do
    [
      variation(:active, :active, :canonical, "Active subscription with supported actions"),
      variation(
        :scheduled_cancellation,
        :scheduled_cancellation,
        :canonical,
        "Cancellation scheduled for the current period end"
      ),
      variation(
        :incomplete_evidence,
        :incomplete_evidence,
        :canonical,
        "Active subscription with honest incomplete projections"
      ),
      variation(
        :review_cancel_now,
        :active,
        :review_cancel_now,
        "Cancel-now review using current production copy and facts"
      ),
      variation(
        :awaiting_step_up,
        :active,
        :awaiting_step_up,
        "Cancel-now review waiting for the production step-up challenge"
      ),
      variation(:dispatching, :active, :dispatching, "Cancel-now confirmation while dispatching"),
      variation(:result_confirmed, :active, :result_confirmed, "Confirmed action result state"),
      variation(:result_pending, :active, :result_pending, "Pending result remains unconfirmed"),
      variation(:result_failed, :active, :result_failed, "Definitive provider rejection result"),
      variation(
        :result_unconfirmed,
        :active,
        :result_unconfirmed,
        "Outcome may have reached the provider; check scoped activity before deciding whether another action is needed. Accrue will not retry automatically."
      )
    ]
  end

  def render(assigns) do
    state = Map.get(assigns, :tab) || :active

    body =
      assigns
      |> render_content()
      |> Phoenix.HTML.safe_to_string()

    AdminCatalogStory.render_page("screen.subscription.detail", to_string(state), body)
  end

  def render_content(assigns) do
    storybook_static_preview? = Map.get(assigns, :storybook_static_preview?, false)
    investigation_context = Map.get(assigns, :investigation_context)

    page_assigns =
      if storybook_static_preview? and is_map(investigation_context) do
        SubscriptionPageScenarios.investigation_assigns!(
          investigation_context,
          Map.get(assigns, :tab, "active")
        )
      else
        page_attributes =
          case Map.get(assigns, :tab) do
            nil when is_map_key(assigns, :scenario) ->
              Map.drop(assigns, [:__changed__, :id])

            nil ->
              SubscriptionPageScenarios.attributes(:active, :canonical)

            tab ->
              {scenario, snapshot} = page_state_for_tab!(tab)
              SubscriptionPageScenarios.attributes(scenario, snapshot)
          end

        SubscriptionPageScenarios.assigns!(page_attributes)
      end

    production_assigns =
      if storybook_static_preview? do
        Map.merge(page_assigns, %{
          drawer_action_type: nil,
          pending_action: nil,
          dispatch_state: :idle,
          step_up_pending: false,
          step_up_challenge: nil,
          step_up_error: nil
        })
      else
        page_assigns
      end

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &SubscriptionLive.subscription_page/1,
        production_assigns,
        []
      )

    previews =
      if storybook_static_preview? do
        page_assigns
        |> static_overlay_previews()
        |> Phoenix.HTML.Safe.to_iodata()
        |> IO.iodata_to_binary()
      else
        ""
      end

    Phoenix.HTML.raw(html <> previews <> ~s(<div id="ax-overlay-root"></div>))
  end

  defp static_overlay_previews(page_assigns) do
    assigns = %{
      show_action_review:
        is_map(page_assigns[:pending_action]) and page_assigns[:dispatch_state] != :dispatching,
      show_dispatching: page_assigns[:dispatch_state] == :dispatching,
      show_step_up: page_assigns[:step_up_pending] == true,
      challenge_message:
        get_in(page_assigns, [:step_up_challenge, :message]) || "Verify admin action",
      customer_email: page_assigns.customer.email,
      subscription_id: page_assigns.subscription.id,
      organization_id: page_assigns.current_owner_scope.organization_id,
      organization_name:
        page_assigns.current_owner_scope.organization_display_name ||
          page_assigns.current_owner_scope.organization_slug
    }

    ~H"""
    <section
      :if={@show_action_review}
      class="ax-card ax-stack-sm"
      data-static-overlay-preview="action-review"
      data-target-subscription-id={@subscription_id}
      data-target-organization-id={@organization_id}
      aria-label="Static action review preview"
    >
      <p class="ax-eyebrow">Static action review</p>
      <h2 class="ax-heading-md">Review the staged subscription action</h2>
      <p class="ax-body-sm">Target subscription record <code>{@subscription_id}</code> in {@organization_name}.</p>
      <p class="ax-body-sm">Billed customer email {@customer_email}</p>
      <p class="ax-body-sm">This is the source-backed review state. Storybook does not submit or confirm the action.</p>
    </section>

    <section
      :if={@show_dispatching}
      class="ax-card ax-stack-sm"
      data-static-overlay-preview="dispatching"
      data-target-subscription-id={@subscription_id}
      data-target-organization-id={@organization_id}
      aria-label="Static dispatching preview"
    >
      <p class="ax-eyebrow">Static dispatching illustration</p>
      <h2 class="ax-heading-md">The subscription action is shown as dispatching</h2>
      <p class="ax-body-sm">This example does not send a request or contact a billing provider.</p>
    </section>

    <section
      :if={@show_step_up}
      class="ax-card ax-stack-sm"
      data-static-overlay-preview="step-up"
      data-target-subscription-id={@subscription_id}
      data-target-organization-id={@organization_id}
      aria-label="Static step-up preview"
    >
      <p class="ax-eyebrow">Static step-up state</p>
      <h2 class="ax-heading-md">Step-up required</h2>
      <p class="ax-body"><%= @challenge_message %></p>
      <p class="ax-body-sm">A mounted Admin action asks for fresh identity verification before dispatch. This Storybook example does not request or verify a code.</p>
    </section>
    """
  end

  defp page_state_for_tab!(tab) do
    Enum.find_value(@page_states, fn
      {^tab, state} -> state
      {id, state} -> if to_string(id) == to_string(tab), do: state
    end) || raise ArgumentError, "unsupported subscription page navigation tab: #{inspect(tab)}"
  end

  def function, do: &__MODULE__.render/1

  defp variation(id, scenario, snapshot, description) do
    attributes = SubscriptionPageScenarios.attributes(scenario, snapshot)

    %Variation{
      id: id,
      description: description,
      attributes: attributes,
      note:
        [:actor, :job, :input_source, :production_renderer, :proof_lane]
        |> Enum.map_join("; ", &Map.fetch!(attributes, &1))
        |> Kernel.<>(".")
    }
  end
end
