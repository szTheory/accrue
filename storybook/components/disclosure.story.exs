defmodule AccrueAdmin.Storybook.Components.Disclosure do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Components.Disclosure
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:collapsed, "Collapsed"},
    {:expanded, "Expanded"},
    {:long_label, "Long label"}
  ]

  def doc, do: "Reveal optional information inline using the label and chevron."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    tab = to_string(assigns[:tab])

    assigns =
      assign(assigns,
        opened?: tab == "expanded",
        label:
          if(tab == "long_label",
            do: "Billing references for Riverside Dental’s October invoice adjustment",
            else: "Billing references"
          )
      )

    ~H"""
    <PreviewSurface.preview_surface>
      <details class="ax-card ax-detail-section" open={@opened?} data-role="disclosure-specimen">
        <Disclosure.summary label={@label} />
        <p class="ax-body">Riverside Dental requested a $31.60 adjustment to invoice INV-2026-1048.</p>
      </details>
    </PreviewSurface.preview_surface>
    """
  end
end
