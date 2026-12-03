defmodule AccrueAdmin.Storybook.PreviewSurface do
  @moduledoc false
  use Phoenix.Component

  @surface_class "ax-storybook-preview-surface"

  attr(:width, :atom, values: [:content, :full], default: :content)
  attr(:background, :atom, values: [:canvas, :sidebar], default: :canvas)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def preview_surface(assigns) do
    ~H"""
    <div class={surface_classes(@width, @background)} {@rest}>{render_slot(@inner_block)}</div>
    """
  end

  def variation_template(opts \\ []) do
    classes =
      surface_classes(Keyword.get(opts, :width, :content), Keyword.get(opts, :background, :canvas))
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    ~s(<div class="#{classes}"><.psb-variation/></div>)
  end

  defp surface_classes(width, background) do
    [
      @surface_class,
      width == :full && "ax-storybook-preview-full",
      background == :sidebar && "ax-storybook-preview-sidebar"
    ]
  end
end
