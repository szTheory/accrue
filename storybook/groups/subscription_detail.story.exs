defmodule AccrueAdmin.Storybook.Groups.SubscriptionDetail do
  @moduledoc """
  Subscription summary, facts, and eligible actions rendered by the production owner.

  Every variation is a static render of deterministic scenario facts. It does not
  establish mounted authorization, provider completion, persistence, or action success.
  """

  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.SubscriptionLive
  alias AccrueAdmin.Storybook.SubscriptionScenarios
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.subscription_detail_story/1

  def template, do: PreviewSurface.variation_template(width: :full)

  # Let the summary reflow at the available width and keep the source below it.
  def layout, do: :one_column

  def variations do
    [
      variation(:active, :active, "Active subscription"),
      variation(
        :scheduled_cancellation,
        :scheduled_cancellation,
        "Cancellation scheduled at the end of the current period"
      ),
      variation(
        :incomplete_evidence,
        :incomplete_evidence,
        "Price and billing period unavailable"
      ),
      variation(:braintree_pruned, :braintree_pruned, "Subscription managed through Braintree"),
      variation(:dunning_active, :dunning_active, "Past-due subscription in payment recovery")
    ]
  end

  def subscription_detail_story(assigns) do
    assigns
    |> Map.drop([:__changed__, :id])
    |> SubscriptionScenarios.assigns!()
    |> Map.put(:__changed__, nil)
    |> SubscriptionLive.subscription_area()
  end

  defp variation(id, scenario, description) do
    attributes = SubscriptionScenarios.attributes(scenario)

    %Variation{
      id: id,
      description: description,
      attributes: attributes
    }
  end
end
