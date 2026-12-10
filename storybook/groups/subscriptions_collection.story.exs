defmodule AccrueAdmin.Storybook.Groups.SubscriptionsCollection do
  @moduledoc """
  The production subscription collection with a connected DataTable LiveComponent.

  The collection query is a deterministic development adapter over validated Cadence
  subscription facts. The routed billing page continues to use the scoped Repo query.
  """

  use PhoenixStorybook.Story, :live_component

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Storybook.SubscriptionCollection
  alias PhoenixStorybook.Stories.{Attr, Variation}

  def component, do: SubscriptionCollection

  def template, do: PreviewSurface.variation_template(width: :full)

  def attributes do
    [
      %Attr{
        id: :scenario,
        type: :atom,
        default: :launch,
        values: [:launch, :growing_team],
        doc: "Validated source facts for the collection preview."
      },
      %Attr{
        id: :collection_state,
        type: :atom,
        default: :one_row,
        values: [
          :new_host_empty,
          :filtered_empty,
          :queue_empty,
          :one_row,
          :multiple_rows,
          :page_boundary,
          :loading,
          :unavailable,
          :partial_cursor_error,
          :incomplete_projection
        ],
        doc: "Production collection states backed by the connected DataTable."
      }
    ]
  end

  def layout, do: :one_column

  # Each state owns a LiveComponent subtree with source-derived DOM IDs.
  # Isolating variations keeps those real IDs unique while preserving the connected preview.
  def container, do: :iframe

  def variations do
    [
      %Variation{
        id: :new_host_empty,
        description: "First subscription has yet to be created",
        attributes: %{collection_state: :new_host_empty}
      },
      %Variation{
        id: :filtered_empty,
        description: "Search returns no subscriptions",
        attributes: %{collection_state: :filtered_empty}
      },
      %Variation{
        id: :queue_empty,
        description: "No past-due or ending subscriptions",
        attributes: %{collection_state: :queue_empty}
      },
      %Variation{
        id: :one_row,
        description: "A research team has one subscription",
        attributes: %{scenario: :launch, collection_state: :one_row}
      },
      %Variation{
        id: :multiple_rows,
        description: "Browse the subscriptions for two research teams",
        attributes: %{collection_state: :multiple_rows}
      },
      %Variation{
        id: :page_boundary,
        description: "Continue to the next page",
        attributes: %{collection_state: :page_boundary}
      },
      %Variation{
        id: :loading,
        description: "Wait for subscriptions to load",
        attributes: %{collection_state: :loading}
      },
      %Variation{
        id: :unavailable,
        description: "Retry when subscriptions fail to load",
        attributes: %{collection_state: :unavailable}
      },
      %Variation{
        id: :partial_cursor_error,
        description: "Retry the next page while keeping loaded subscriptions",
        attributes: %{collection_state: :partial_cursor_error}
      },
      %Variation{
        id: :incomplete_projection,
        description: "A subscription is missing billing details",
        attributes: %{collection_state: :incomplete_projection}
      }
    ]
  end
end
