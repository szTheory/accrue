defmodule AccrueAdmin.Storybook.ScreenStory do
  @moduledoc false
  import Phoenix.Component, only: [assign: 2, sigil_H: 2]

  defmacro __using__(opts) do
    quote bind_quoted: [opts: opts] do
      use PhoenixStorybook.Story, :page

      @screen_entry Keyword.fetch!(opts, :entry)
      @screen_state Keyword.fetch!(opts, :state)
      @screen_examples Keyword.get(opts, :examples, [])

      def screen_example, do: {@screen_entry, @screen_state}

      def navigation, do: Enum.map(@screen_examples, fn {id, label} -> {id, label, nil} end)

      def render(assigns) do
        tab = to_string(assigns[:tab])
        example = Enum.find(@screen_examples, fn {id, _label} -> to_string(id) == tab end)
        state = if example, do: to_string(elem(example, 0)), else: @screen_state

        AccrueAdmin.Storybook.ScreenStory.render_screen(assigns, @screen_entry, state)
      end
    end
  end

  def render_screen(assigns, entry_id, state) do
    preview = AccrueAdmin.Storybook.AdminCatalogStory.render(%{entry_id: entry_id, state: state})

    assigns = assign(assigns, section_id: "story-screen-" <> entry_id, preview: preview)

    ~H"""
    <div id={@section_id}>
      {@preview}
    </div>
    """
  end
end
