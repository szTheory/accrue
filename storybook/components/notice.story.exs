defmodule AccrueAdmin.Storybook.Components.Notice do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Components.FlashGroup
  alias AccrueAdmin.Copy
  alias PhoenixStorybook.Stories.Variation

  def function, do: &FlashGroup.notice/1

  def variations do
    [
      %Variation{id: :info, description: "Information", attributes: Copy.webhook_replay_queued_notice()},
      %Variation{
        id: :success,
        description: "Success",
        attributes: %{kind: :success, title: "Invoice sent", message: "The invoice was sent to the billing contact."}
      },
      %Variation{
        id: :warning,
        description: "Warning",
        attributes: %{kind: :warning, title: "Some deliveries couldn’t load", message: "Deliveries already loaded are still available."}
      },
      %Variation{
        id: :error,
        description: "Error",
        attributes: %{kind: :error, title: "Replay couldn’t be queued", message: "Check the delivery’s current status before trying again."}
      }
    ]
  end
end
