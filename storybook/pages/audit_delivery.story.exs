defmodule AccrueAdmin.Storybook.Pages.AuditDelivery do
  @moduledoc "Event and webhook delivery stories rendered through their production LiveViews."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:event_collection_default, "Event results", "screen.event.collection", "default"},
    {:event_collection_loading, "Event loading", "screen.event.collection", "loading"},
    {:event_collection_empty, "Event filtered empty", "screen.event.collection", "empty"},
    {:event_collection_unavailable, "Event summary unavailable", "screen.event.collection",
     "summary_unavailable"},
    {:event_collection_long_content, "Long event content", "screen.event.collection",
     "long_content"},
    {:event_collection_duplicate_labels, "Duplicate event labels", "screen.event.collection",
     "duplicate_labels"},
    {:event_detail_default, "Event record", "screen.event.detail", "default"},
    {:event_detail_unavailable, "Event unavailable", "screen.event.detail", "unavailable"},
    {:event_detail_long_content, "Long event payload", "screen.event.detail", "long_content"},
    {:webhook_collection_default, "Needs replay queue", "screen.webhook.collection", "default"},
    {:webhook_collection_loading, "Delivery loading", "screen.webhook.collection", "loading"},
    {:webhook_collection_empty, "Delivery filtered empty", "screen.webhook.collection", "empty"},
    {:webhook_collection_queue_empty, "Needs replay queue empty", "screen.webhook.collection",
     "queue_empty"},
    {:webhook_collection_bulk_review, "Bulk replay review", "screen.webhook.collection",
     "bulk_review"},
    {:webhook_collection_replay_result_unknown, "Replay result unknown",
     "screen.webhook.collection", "replay_result_unknown"},
    {:webhook_collection_long_content, "Long delivery content", "screen.webhook.collection",
     "long_content"},
    {:webhook_collection_duplicate_labels, "Duplicate delivery labels",
     "screen.webhook.collection", "duplicate_labels"},
    {:webhook_detail_default, "Replayable delivery", "screen.webhook.detail", "default"},
    {:webhook_detail_replay_confirmation, "Replay confirmation", "screen.webhook.detail",
     "replay_confirmation"},
    {:webhook_detail_non_replayable, "Non-replayable delivery", "screen.webhook.detail",
     "non_replayable"},
    {:webhook_detail_unavailable, "Delivery unavailable", "screen.webhook.detail", "unavailable"},
    {:webhook_detail_ambiguous, "Owner scope ambiguous", "screen.webhook.detail", "ambiguous"},
    {:webhook_detail_activity_empty, "Empty delivery activity", "screen.webhook.detail",
     "activity_empty"},
    {:webhook_detail_raw_payload, "Stored raw payload", "screen.webhook.detail", "raw_payload"},
    {:webhook_detail_long_content, "Long delivery payload", "screen.webhook.detail",
     "long_content"}
  ]

  def doc,
    do: "Event and webhook delivery compositions rendered by their production LiveView owners."

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@tabs, fn {id, label, _entry_id, _state} -> {id, label, nil} end)

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{
        id: id,
        description: label,
        attributes: %{entry_id: entry_id, state: state},
        note:
          "Synthetic local evidence only; no LiveView events, replay requests, step-up checks, or provider actions are submitted."
      }
    end)
  end

  def coverage_rows do
    [
      "screen.event.collection",
      "screen.event.detail",
      "screen.webhook.collection",
      "screen.webhook.detail"
    ]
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
