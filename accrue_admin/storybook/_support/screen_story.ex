defmodule AccrueAdmin.Storybook.ScreenStory do
  @moduledoc false

  defmacro __using__(opts) do
    quote bind_quoted: [opts: opts] do
      use PhoenixStorybook.Story, :page

      @screen_entry Keyword.fetch!(opts, :entry)
      @screen_state Keyword.fetch!(opts, :state)

      def screen_example, do: {@screen_entry, @screen_state}

      def render(_assigns) do
        AccrueAdmin.Storybook.AdminCatalogStory.render(%{
          entry_id: @screen_entry,
          state: @screen_state
        })
      end
    end
  end
end
