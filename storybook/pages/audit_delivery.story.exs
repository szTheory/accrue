defmodule AccrueAdmin.Storybook.Pages.AuditDelivery do
  @moduledoc "Event ledger and event detail stories rendered through their production LiveViews."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:event_collection_default, "Event results", "screen.event.collection", "default"},
    {:event_detail_default, "Event record", "screen.event.detail", "default"}
  ]

  def doc, do: "Event ledger and detail compositions rendered by the production LiveView owners."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@tabs, fn {id, label, _entry_id, _state} -> {id, label, nil} end)

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{
        id: id,
        description: label,
        attributes: %{entry_id: entry_id, state: state},
        note:
          "Synthetic local evidence only; no LiveView events or provider actions are submitted."
      }
    end)
  end

  def coverage_rows do
    ["screen.event.collection", "screen.event.detail"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(%{entry_id: entry_id, state: state}) do
    AdminCatalogStory.render(%{entry_id: entry_id, state: to_string(state)})
  end

  def render(assigns) do
    tab = Map.get(assigns, :tab, :event_collection_default)

    case Enum.find(@tabs, &(elem(&1, 0) == tab or to_string(elem(&1, 0)) == to_string(tab))) do
      {_id, _label, entry_id, state} ->
        AdminCatalogStory.render(%{entry_id: entry_id, state: state})

      nil ->
        raise ArgumentError, "unsupported audit-delivery screen tab: #{inspect(tab)}"
    end
  end
end
