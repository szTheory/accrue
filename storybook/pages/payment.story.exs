defmodule AccrueAdmin.Storybook.Pages.Payment do
  @moduledoc """
  Whole payment detail page rendered by ChargeLive's production component.

  The variation uses deterministic story facts. It does not establish mounted
  authorization, persistence, action dispatch, or provider completion.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @labels %{
    questioned_payment: "Payment investigation",
    missing_evidence: "Missing evidence",
    zero_refundable: "Zero-amount record",
    fully_refunded: "Fully refunded",
    unsupported_processor: "Unsupported processor",
    review_refund: "Refund review",
    awaiting_step_up: "Verify identity",
    dispatching: "Dispatch boundary",
    result_confirmed: "Refund result sample",
    result_pending: "Pending refund",
    result_failed: "Refund declined",
    result_unconfirmed: "Outcome not confirmed",
    long_content: "Long customer name",
    localized_content: "Chinese customer name",
    escaped_text: "Text with markup"
  }

  @descriptions %{
    questioned_payment: "Stored payment evidence with a related partial refund",
    missing_evidence:
      "Accrue has a local payment record with a stored status. The processor ID, fees, and event details are missing.",
    zero_refundable: "A zero-amount record has no refundable balance.",
    fully_refunded: "A stored full refund leaves no refundable amount",
    unsupported_processor:
      "A succeeded payment from an unsupported processor shows why a refund cannot be started.",
    review_refund: "Exact charge, customer, owner, actor and amount remain in the staged review",
    awaiting_step_up:
      "A billing operator has confirmed Riverside Dental’s refund and must enter an authenticator code before it can be sent.",
    dispatching:
      "One-minor-unit refund review at the dispatch boundary before mounted dispatch; static and does not send a provider request",
    result_confirmed: "A stored succeeded refund remains distinct from the charge state",
    result_pending: "A pending refund row does not claim settlement",
    result_failed: "The existing provider-decline copy says no refund was accepted",
    result_unconfirmed:
      "Outcome may have reached the provider; check scoped activity before deciding; no automatic retry",
    long_content: "A long practice name wraps alongside a standard payment ID and invoice.",
    localized_content: "A Chinese customer name appears alongside the usual payment details.",
    escaped_text: "Markup entered in a customer name appears as text."
  }

  def navigation do
    Enum.map(PaymentPageScenarios.list(), &{&1, Map.fetch!(@labels, &1), nil})
  end

  def variations do
    Enum.map(PaymentPageScenarios.list(), &variation/1)
  end

  def render(assigns) do
    page_attributes =
      case Map.get(assigns, :tab) do
        nil when is_map_key(assigns, :scenario) ->
          Map.drop(assigns, [:__changed__, :id])

        nil ->
          PaymentPageScenarios.attributes(:questioned_payment)

        tab ->
          PaymentPageScenarios.attributes(scenario_for_tab!(tab))
      end

    page_assigns =
      PaymentPageScenarios.assigns!(page_attributes)
      |> Map.put(:storybook_static_preview?, true)

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &ChargeLive.payment_page/1,
        page_assigns,
        []
      )

    Phoenix.HTML.raw(html <> ~s(<div id="ax-overlay-root"></div>))
  end

  def function, do: &__MODULE__.render/1

  defp scenario_for_tab!(tab) do
    Enum.find_value(PaymentPageScenarios.list(), fn scenario ->
      if to_string(scenario) == to_string(tab), do: scenario
    end) || raise ArgumentError, "unsupported payment page navigation tab: #{inspect(tab)}"
  end

  defp variation(id) do
    attributes = PaymentPageScenarios.attributes(id)

    %Variation{
      id: id,
      description: Map.fetch!(@descriptions, id),
      attributes: attributes,
      note:
        [:actor, :job, :input_source, :production_renderer, :proof_lane]
        |> Enum.map_join("; ", &Map.fetch!(attributes, &1))
        |> Kernel.<>(".")
    }
  end
end
