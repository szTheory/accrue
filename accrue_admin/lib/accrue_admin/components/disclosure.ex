defmodule AccrueAdmin.Components.Disclosure do
  @moduledoc """
  Summary trigger for an inline disclosure. Render it as the first child of
  a native details element and let that element own its open state.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.Icon

  attr(:label, :string, required: true)
  attr(:rest, :global)

  def summary(assigns) do
    ~H"""
    <summary class="ax-detail-section-head ax-disclosure-summary" {@rest}>
      <Icon.icon name={:chevron_right} size="sm" class="ax-disclosure-icon" />
      <span class="ax-detail-section-title ax-disclosure-label">{@label}</span>
    </summary>
    """
  end
end
