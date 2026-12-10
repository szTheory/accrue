defmodule AccrueAdmin.Components.FilterChipBar do
  @moduledoc """
  Shared chip-style filter state for URL-synced admin list pages.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.Icon

  attr(:items, :list, required: true)
  attr(:label, :string, default: "Active filters")
  attr(:empty_label, :string, default: "No filters applied")
  attr(:class, :string, default: nil)
  attr(:result_count, :integer, default: nil)
  attr(:result_label, :any, default: nil)
  attr(:result_singular_label, :string, default: "result")
  attr(:result_plural_label, :string, default: "results")
  attr(:clear_all_href, :string, default: nil)
  attr(:clear_all_label, :string, default: "Clear filters")
  attr(:compact, :boolean, default: false)

  def filter_chip_bar(assigns) do
    assigns =
      assigns
      |> assign(:active_items, Enum.filter(assigns.items, &chip_active?/1))
      |> assign(:has_items, Enum.any?(assigns.items, &chip_active?/1))
      |> assign(:result_label_pair, result_label_pair(assigns))

    ~H"""
    <section class={["ax-filter-chip-bar", @compact && "ax-filter-chip-bar-compact", @class]} aria-label={@label} data-phase191-focus="filter-chip-bar">
      <header :if={!@compact} class="ax-filter-chip-header">
        <p class="ax-eyebrow">Filters</p>
        <p class="ax-body"><%= @label %></p>
      </header>

      <div :if={@has_items || !is_nil(@result_count)} class="ax-filter-chip-content">
        <.result_count count={@result_count} labels={@result_label_pair} />
        <div class="ax-filter-chip-list" data-ax-filter-chips>
          <.filter_chip :for={item <- @active_items} item={item} />
        </div>
        <a
          :if={@clear_all_href}
          href={@clear_all_href}
          class="ax-filter-chip-clear-all"
          data-ax-clear-all
          data-phase191-focus="filter-chip-clear-all"
        >
          <%= @clear_all_label %>
        </a>
      </div>

      <p :if={!@has_items && is_nil(@result_count)} class="ax-body ax-filter-chip-empty"><%= @empty_label %></p>
    </section>
    """
  end

  attr(:count, :integer, required: true)
  attr(:labels, :any, required: true)

  def result_count(assigns) do
    ~H"""
    <p
      :if={!is_nil(@count)}
      class="ax-body-sm ax-filter-chip-count"
      data-ax-result-count
      role="status"
      aria-live="polite"
      aria-atomic="true"
    >
      <%= result_count_label(@count, @labels) %>
    </p>
    """
  end

  attr(:item, :map, required: true)

  def filter_chip(assigns) do
    assigns =
      assigns
      |> assign(:tone, chip_tone(assigns.item))
      |> assign(:label_text, chip_label(assigns.item))
      |> assign(:value_text, chip_value(assigns.item))

    assigns =
      assign(assigns, :activation_href, chip_activation_href(assigns.item))

    ~H"""
    <span class={["ax-filter-chip", "ax-filter-chip-" <> @tone]} data-filter={Map.get(@item, :id)}>
      <span class="ax-filter-chip-text">
        <a
          :if={@activation_href}
          href={@activation_href}
          class="ax-filter-chip-label ax-filter-chip-activation"
          data-phase191-focus="filter-chip-apply"
          aria-label={"Apply #{chip_accessible_label(@item)} filter"}
        ><%= @label_text %></a>
        <span :if={!@activation_href} class={["ax-filter-chip-label", @value_text && "ax-filter-chip-key"]}><%= @label_text %></span>
        <span :if={@value_text} class="ax-filter-chip-value"><%= @value_text %></span>
      </span>
      <a
        :if={Map.get(@item, :remove_href)}
        href={Map.get(@item, :remove_href)}
        class="ax-filter-chip-action"
        data-phase191-focus="filter-chip-clear"
        aria-label={"Remove #{chip_accessible_label(@item)} filter"}
      >
        <Icon.icon name={:x_mark} size="sm" />
      </a>
    </span>
    """
  end

  # Returns activation href only when the chip has an :href and no :remove_href.
  # When :remove_href is set, the Clear link already provides navigation — the :href is not rendered.
  defp chip_activation_href(item) do
    case {Map.get(item, :href), Map.get(item, :remove_href)} do
      {href, nil} when is_binary(href) -> href
      _ -> nil
    end
  end

  defp chip_active?(item), do: Map.get(item, :active, true)

  defp chip_tone(item) do
    case Map.get(item, :tone) do
      tone when tone in ["moss", "cobalt", "amber", "slate", "ink"] -> tone
      tone when tone in [:moss, :cobalt, :amber, :slate, :ink] -> Atom.to_string(tone)
      _ -> "cobalt"
    end
  end

  defp chip_label(item), do: Map.get(item, :label) || humanize(Map.get(item, :id)) || "Filter"
  defp chip_value(item), do: present_value(Map.get(item, :value))

  defp chip_accessible_label(item) do
    [chip_label(item), chip_value(item)]
    |> Enum.reject(&is_nil/1)
    |> Enum.join(" ")
  end

  defp result_label_pair(%{result_label: {singular, plural}}), do: {singular, plural}
  defp result_label_pair(%{result_label: label}) when is_binary(label), do: {label, label}

  defp result_label_pair(assigns),
    do: {assigns.result_singular_label, assigns.result_plural_label}

  defp result_count_label(1, {singular, _plural}), do: "Showing 1 #{singular}"
  defp result_count_label(count, {_singular, plural}), do: "Showing #{count} #{plural}"

  defp present_value(nil), do: nil
  defp present_value(""), do: nil
  defp present_value(value) when is_binary(value), do: value
  defp present_value(value) when is_atom(value), do: humanize(value)
  defp present_value(%Date{} = value), do: Date.to_iso8601(value)
  defp present_value(%DateTime{} = value), do: DateTime.to_iso8601(value)
  defp present_value(value), do: to_string(value)

  defp humanize(nil), do: nil
  defp humanize(value) when is_atom(value), do: value |> Atom.to_string() |> humanize()

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end
end
