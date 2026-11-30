defmodule AccrueAdmin.Storybook.Components.FilterChip do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Components.FilterChipBar
  alias AccrueAdmin.Storybook.PreviewSurface

  def navigation do
    [{:applied, "Applied"}, {:long_value, "Long record ID"}, {:removed, "Removed"}]
  end

  def render(assigns) do
    assigns = assign(assigns, :item, chip(to_string(assigns[:tab])))

    ~H"""
    <PreviewSurface.preview_surface>
      <div class="ax-event-filter-results">
        <FilterChipBar.filter_chip :if={@item} item={@item} />
        <p :if={!@item} class="ax-body-sm" role="status">No filters applied</p>
      </div>
    </PreviewSurface.preview_surface>
    """
  end

  defp chip("removed"), do: nil

  defp chip("long_value") do
    %{
      id: :subject_id,
      label: "Record ID",
      value: "45dee226-7bd3-4d84-8c5c-7883eb488a9f",
      tone: :slate,
      remove_href: "?tab=removed"
    }
  end

  defp chip(_) do
    %{
      id: :type,
      label: "Event type",
      value: "invoice.paid",
      tone: :slate,
      remove_href: "?tab=removed"
    }
  end
end
