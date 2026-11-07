defmodule AccrueAdmin.Storybook.Pages.ConnectedAccounts do
  @moduledoc "Production-rendered connected-account collection and detail screens."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:collection_default, "Connect · all accounts", "screen.connected-account.collection",
     "default"},
    {:collection_first_run_empty, "Connect · no accounts yet",
     "screen.connected-account.collection", "first_run_empty"},
    {:collection_queue_empty, "Connect · attention queue clear",
     "screen.connected-account.collection", "queue_empty"},
    {:collection_filtered_empty, "Connect · no matches", "screen.connected-account.collection",
     "filtered_empty"},
    {:collection_loading, "Connect · loading", "screen.connected-account.collection", "loading"},
    {:collection_stale_unknown, "Connect · unknown stored fields",
     "screen.connected-account.collection", "stale_unknown"},
    {:collection_boundary, "Connect · deauthorized record", "screen.connected-account.collection",
     "boundary"},
    {:collection_long_content, "Connect · long Unicode", "screen.connected-account.collection",
     "long_content"},
    {:collection_duplicate_labels, "Connect · repeated email",
     "screen.connected-account.collection", "duplicate_labels"},
    {:detail_default, "Connected account · stored snapshot", "screen.connected-account.detail",
     "default"},
    {:detail_review_override, "Connected account · local override review",
     "screen.connected-account.detail", "review_override"},
    {:detail_stale_unknown, "Connected account · unknown snapshot fields",
     "screen.connected-account.detail", "stale_unknown"},
    {:detail_boundary, "Connected account · absent contact data",
     "screen.connected-account.detail", "boundary"},
    {:detail_owner_identity_unknown, "Connected account · owner identity absent",
     "screen.connected-account.detail", "owner_identity_unknown"},
    {:detail_long_content, "Connected account · long Unicode", "screen.connected-account.detail",
     "long_content"}
  ]

  def doc,
    do: "Connected-account screens rendered through their existing production LiveView owners."

  def function, do: &__MODULE__.render/1

  def navigation do
    Enum.map(@tabs, fn {id, label, _entry_id, _state} -> {id, label, nil} end)
  end

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{id: id, description: label, attributes: %{entry_id: entry_id, state: state}}
    end)
  end

  def coverage_rows do
    ["screen.connected-account.collection", "screen.connected-account.detail"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(%{entry_id: entry_id, state: state}) do
    AdminCatalogStory.render(%{entry_id: entry_id, state: to_string(state)})
  end

  def render(assigns) do
    tab = Map.get(assigns, :tab, :collection_default)

    case Enum.find(@tabs, &(elem(&1, 0) == tab or to_string(elem(&1, 0)) == to_string(tab))) do
      {_id, _label, entry_id, state} ->
        AdminCatalogStory.render(%{entry_id: entry_id, state: state})

      nil ->
        raise ArgumentError, "unsupported connected-account page tab: #{inspect(tab)}"
    end
  end
end
