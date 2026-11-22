defmodule AccrueAdmin.Storybook.Groups.Payments.ActiveFilters do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Components.FilterChipBar
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:search, "Customer search"},
    {:multiple, "Search and date range"},
    {:long_value, "Long billing email"},
    {:empty, "No active filters"}
  ]

  def doc, do: "Active search and date filters with a clear action and a result count."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    {items, count} = specimen(to_string(assigns[:tab]))
    assigns = assign(assigns, items: items, count: count)

    ~H"""
    <PreviewSurface.preview_surface>
      <FilterChipBar.filter_chip_bar
        compact
        items={@items}
        label="Active payment filters"
        result_count={@count}
        result_label={{"payment", "payments"}}
      />
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("multiple") do
    {[
       chip(
         :q,
         "Search",
         "Riverside Dental",
         "/billing/payments?view=all&recorded_from=2026-10-01&recorded_through=2026-10-31"
       ),
       chip(
         :recorded_from,
         "Recorded from (UTC)",
         "Oct 1, 2026",
         "/billing/payments?view=all&q=Riverside+Dental&recorded_through=2026-10-31"
       ),
       chip(
         :recorded_through,
         "Recorded through (UTC)",
         "Oct 31, 2026",
         "/billing/payments?view=all&q=Riverside+Dental&recorded_from=2026-10-01"
       )
     ], 1}
  end

  defp specimen("long_value"),
    do:
      {[
         chip(
           :q,
           "Search",
           "regional.billing.operations@ste-claire-dental-associates.example",
           "?tab=empty"
         )
       ], 1}

  defp specimen("empty"), do: {[], 8}
  defp specimen(_), do: {[chip(:q, "Search", "Riverside Dental", "?tab=empty")], 2}

  defp chip(id, label, value, href),
    do: %{id: id, label: label, value: value, tone: :slate, remove_href: href}
end
