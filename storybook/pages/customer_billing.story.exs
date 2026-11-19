defmodule AccrueAdmin.Storybook.Pages.CustomerBilling do
  @moduledoc """
  Native catalog story for customer and subscription investigation entry paths.

  Each variation renders through the shared catalog helper, which selects a fixed
  production story or collection LiveView and its validated scenario adapter.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias PhoenixStorybook.Stories.Variation

  @variations [
    %{
      id: :customers_default,
      entry_id: "screen.customer.collection",
      state: "default",
      description: "Customer · Find one"
    },
    %{
      id: :customers_filtered_empty,
      entry_id: "screen.customer.collection",
      state: "filtered_empty",
      description: "Customer · No matches"
    },
    %{
      id: :customers_loading,
      entry_id: "screen.customer.collection",
      state: "loading",
      description: "Customer · Loading"
    },
    %{
      id: :customers_long_content,
      entry_id: "screen.customer.collection",
      state: "long_content",
      description: "Customer · Long text"
    },
    %{
      id: :customers_duplicate_labels,
      entry_id: "screen.customer.collection",
      state: "duplicate_labels",
      description: "Customer · Same name"
    },
    %{
      id: :subscriptions_default,
      entry_id: "screen.subscription.collection",
      state: "default",
      description: "Subscriptions · Past-due queue"
    },
    %{
      id: :subscriptions_all,
      entry_id: "screen.subscription.collection",
      state: "all",
      description: "Subscriptions · All records"
    },
    %{
      id: :subscriptions_customer_return,
      entry_id: "screen.subscription.collection",
      state: "all",
      queue_projection: :investigation_return,
      description: "Subscriptions · Riverside customer return"
    },
    %{
      id: :subscriptions_filtered_empty,
      entry_id: "screen.subscription.collection",
      state: "filtered_empty",
      description: "Subscriptions · No matches"
    },
    %{
      id: :subscriptions_loading,
      entry_id: "screen.subscription.collection",
      state: "loading",
      description: "Subscriptions · Loading"
    },
    %{
      id: :subscriptions_long_content,
      entry_id: "screen.subscription.collection",
      state: "long_content",
      description: "Subscriptions · Long text"
    },
    %{
      id: :subscriptions_duplicate_labels,
      entry_id: "screen.subscription.collection",
      state: "duplicate_labels",
      description: "Subscriptions · Same name"
    }
  ]

  def doc,
    do: "Customer and subscription lists for billing support."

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

    case Map.get(variation, :queue_projection) do
      :investigation_return ->
        projection = AdminCatalogCustomerBillingScenarios.investigation_queue_projection()
        render_catalog_entry(variation.entry_id, variation.state, projection)

      nil ->
        render_catalog_entry(variation.entry_id, variation.state)
    end
  end

  def coverage_rows do
    ["screen.customer.collection", "screen.subscription.collection"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  defp render_catalog_entry(entry_id, state, queue_projection \\ nil) do
    input = %{entry_id: entry_id, state: state, compact_preview: true}

    input =
      if queue_projection, do: Map.put(input, :queue_projection, queue_projection), else: input

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        input,
        []
      )

    Phoenix.HTML.raw(html)
  end
end
