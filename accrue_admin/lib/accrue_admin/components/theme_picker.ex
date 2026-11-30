defmodule AccrueAdmin.Components.ThemePicker do
  @moduledoc """
  Color-theme picker with Auto, Light, and Dark options.

  One recessed track holding three segments (icon + label); the active segment
  renders as a contained, raised "thumb" with a subtle accent ring. The control
  is purely presentational: persistence and the live `data-theme` swap are owned
  by the `accrue_theme` JS hook (delegated click + arrow-key nav), keyed off the
  stable `data-theme-target` attribute. Server-rendered `@theme` sets the initial
  active segment so there is no flash before the hook syncs.

      <ThemePicker.theme_picker theme={@theme} />

  Accessibility: `role="radiogroup"` with `role="radio"` segments, roving
  `tabindex`, and a per-segment `aria-label`. The sidebar uses a compact
  icon-and-label presentation.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.Icon

  @options [
    {"system", "Auto", :computer_desktop},
    {"light", "Light", :sun},
    {"dark", "Dark", :moon}
  ]

  attr(:theme, :string, default: "system", values: ~w(light dark system))
  attr(:class, :any, default: nil)

  def theme_picker(assigns) do
    assigns = assign(assigns, :options, @options)

    ~H"""
    <div class={["ax-theme-picker", @class]} role="radiogroup" aria-label="Color theme">
      <button
        :for={{value, label, icon} <- @options}
        type="button"
        role="radio"
        aria-checked={to_string(@theme == value)}
        aria-label={label}
        title={label}
        tabindex={if @theme == value, do: "0", else: "-1"}
        data-theme-target={value}
        class={["ax-theme-picker-option", @theme == value && "ax-theme-picker-option-active"]}
      >
        <Icon.icon name={icon} size="sm" />
        <span class="ax-theme-picker-label"><%= label %></span>
      </button>
    </div>
    """
  end
end
