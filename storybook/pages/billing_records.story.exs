defmodule AccrueAdmin.Storybook.Pages.BillingRecords do
  @moduledoc "Production-rendered invoice and payment screens selected by stable catalog ID and state."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:invoice_collection_default, "Invoice queue", "screen.invoice.collection", "default"},
    {:invoice_detail_default, "Invoice detail", "screen.invoice.detail", "default"}
  ]

  def doc, do: "Source-linked billing screens rendered by their production LiveView components."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@tabs, fn {id, label, _entry, _state} -> {id, label, nil} end)

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{id: id, description: label, attributes: %{entry_id: entry_id, state: state}}
    end)
  end

  def coverage_rows do
    ["screen.invoice.collection", "screen.invoice.detail"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(assigns) do
    {entry_id, state} = resolve(assigns)
    AdminCatalogStory.render(%{entry_id: entry_id, state: state})
  end

  defp resolve(%{entry_id: entry_id, state: state}), do: {entry_id, to_string(state)}

  defp resolve(assigns) do
    tab = Map.get(assigns, :tab, :invoice_collection_default)

    case Enum.find(@tabs, &(elem(&1, 0) == tab or to_string(elem(&1, 0)) == to_string(tab))) do
      {_id, _label, entry_id, state} -> {entry_id, state}
      nil -> raise ArgumentError, "unsupported billing screen tab: #{inspect(tab)}"
    end
  end
end
