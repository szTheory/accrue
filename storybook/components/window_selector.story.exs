defmodule AccrueAdmin.Storybook.Components.WindowSelector do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Components.WindowSelector
  alias PhoenixStorybook.Stories.Variation

  def function, do: &WindowSelector.window_selector/1

  def variations do
    for {id, window, label} <- [
          {:month, "30d", "Last 30 days"},
          {:week, "7d", "Last 7 days"},
          {:quarter, "90d", "Last 90 days"}
        ] do
      %Variation{
        id: id,
        description: label,
        attributes: %{current_window: window, base_path: "/billing/analytics/recovery"}
      }
    end
  end
end
