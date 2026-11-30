defmodule AccrueAdmin.Storybook.Components.FilterChip do
  @moduledoc false
  use PhoenixStorybook.Story, :component
  use Phoenix.Component

  alias AccrueAdmin.Components.FilterChipBar
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.filter_chip_example/1

  def variations do
    [
      %Variation{id: :applied, description: "Applied", attributes: %{item: event_type_chip()}},
      %Variation{
        id: :long_value,
        description: "Long record ID",
        attributes: %{item: record_id_chip()}
      },
      %Variation{id: :removed, description: "Removed", attributes: %{item: nil}}
    ]
  end

  attr(:item, :map, default: nil)

  def filter_chip_example(assigns) do
    ~H"""
    <div class="ax-event-filter-results">
      <FilterChipBar.filter_chip :if={@item} item={@item} />
      <p :if={!@item} class="ax-body-sm" role="status">No filters applied</p>
    </div>
    """
  end

  defp record_id_chip do
    %{
      id: :subject_id,
      label: "Record ID",
      value: "45dee226-7bd3-4d84-8c5c-7883eb488a9f",
      tone: :slate,
      remove_href: "#removed"
    }
  end

  defp event_type_chip do
    %{
      id: :type,
      label: "Event type",
      value: "invoice.paid",
      tone: :slate,
      remove_href: "#removed"
    }
  end
end
