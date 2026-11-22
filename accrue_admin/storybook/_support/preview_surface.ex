defmodule AccrueAdmin.Storybook.PreviewSurface do
  @moduledoc false
  use Phoenix.Component

  @surface_class "ax-storybook-preview-surface"

  slot(:inner_block, required: true)

  def preview_surface(assigns) do
    assigns = assign(assigns, :surface_class, @surface_class)

    ~H"""
    <div class={@surface_class}>{render_slot(@inner_block)}</div>
    """
  end

  def variation_template do
    ~s(<div class="#{@surface_class}"><.psb-variation/></div>)
  end
end
