defmodule AccrueAdmin.Storybook.Pages.CustomerBilling do
  @moduledoc """
  Native catalog story for customer and subscription investigation entry paths.

  Each variation renders through the shared catalog helper, which selects a fixed
  production story or collection LiveView and its validated scenario adapter.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @variations [
    %{
      id: :customers_default,
      entry_id: "screen.customer.collection",
      state: "default",
      description: "Find customers in the active owner scope"
    },
    %{
      id: :customers_filtered_empty,
      entry_id: "screen.customer.collection",
      state: "filtered_empty",
      description: "A customer search with no matching records"
    },
    %{
      id: :customers_loading,
      entry_id: "screen.customer.collection",
      state: "loading",
      description: "Customer list loading skeleton"
    },
    %{
      id: :customers_long_content,
      entry_id: "screen.customer.collection",
      state: "long_content",
      description: "Long Unicode and hostile-looking customer text"
    },
    %{
      id: :customers_duplicate_labels,
      entry_id: "screen.customer.collection",
      state: "duplicate_labels",
      description: "Distinct customers with the same display label"
    },
    %{
      id: :subscriptions_default,
      entry_id: "screen.subscription.collection",
      state: "default",
      description: "Past-due and ending subscription queue"
    },
    %{
      id: :subscriptions_all,
      entry_id: "screen.subscription.collection",
      state: "all",
      description: "All subscriptions in the active owner scope"
    },
    %{
      id: :subscriptions_filtered_empty,
      entry_id: "screen.subscription.collection",
      state: "filtered_empty",
      description: "A subscription search with no matching records"
    },
    %{
      id: :subscriptions_loading,
      entry_id: "screen.subscription.collection",
      state: "loading",
      description: "Subscription list loading skeleton"
    },
    %{
      id: :subscriptions_long_content,
      entry_id: "screen.subscription.collection",
      state: "long_content",
      description: "Long Unicode and hostile-looking subscription text"
    },
    %{
      id: :subscriptions_duplicate_labels,
      entry_id: "screen.subscription.collection",
      state: "duplicate_labels",
      description: "Distinct subscriptions with the same customer label"
    }
  ]

  def doc,
    do:
      "Customer and subscription list/detail production surfaces with source-linked state coverage."

  def function, do: &__MODULE__.render/1

  def navigation do
    Enum.map(variations(), fn variation ->
      {variation.id, variation.description, nil}
    end)
  end

  def variations do
    Enum.map(@variations, fn item ->
      %Variation{
        id: item.id,
        description: item.description,
        attributes: Map.take(item, [:entry_id, :state]),
        note:
          "Production LiveView composition with deterministic static facts; mounted authorization and provider outcomes remain unverified."
      }
    end)
  end

  def render(assigns) do
    selected = Map.get(assigns, :tab) || Map.get(assigns, :variation_id)

    variation =
      Enum.find(@variations, &(to_string(&1.id) == to_string(selected))) || hd(@variations)

    render_catalog_entry(variation.entry_id, variation.state)
  end

  def coverage_rows do
    ["screen.customer.collection", "screen.subscription.collection"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  defp render_catalog_entry(entry_id, state) do
    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{entry_id: entry_id, state: state},
        []
      )

    Phoenix.HTML.raw(html)
  end
end
