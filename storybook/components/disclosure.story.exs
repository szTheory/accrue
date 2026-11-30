defmodule AccrueAdmin.Storybook.Components.Disclosure do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Components.Disclosure
  alias PhoenixStorybook.Stories.Variation

  def function, do: &Disclosure.summary/1

  def template, do: disclosure_template(false)

  def variations do
    [
      %Variation{
        id: :collapsed,
        description: "Collapsed",
        attributes: %{label: "Billing references"}
      },
      %Variation{
        id: :expanded,
        description: "Expanded",
        attributes: %{label: "Billing references"},
        template: disclosure_template(true)
      },
      %Variation{
        id: :long_label,
        description: "Long label",
        attributes: %{
          label: "Billing references for Riverside Dental’s October invoice adjustment"
        }
      }
    ]
  end

  defp disclosure_template(open?) do
    """
    <details class="ax-detail-section" open={#{open?}} data-role="disclosure-specimen">
      <.psb-variation/>
      <p class="ax-body">Riverside Dental requested a $31.60 adjustment to invoice INV-2026-1048.</p>
    </details>
    """
  end
end
