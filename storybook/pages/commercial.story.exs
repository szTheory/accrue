defmodule AccrueAdmin.Storybook.Pages.Commercial do
  @moduledoc "Production-rendered coupon collection and definition states."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:coupon_collection_default, "Coupons · all rows", "screen.coupon.collection", "default"},
    {:coupon_collection_queue_empty, "Coupons · valid lens empty", "screen.coupon.collection",
     "queue_empty"},
    {:coupon_collection_filtered_empty, "Coupons · no matches", "screen.coupon.collection",
     "filtered_empty"},
    {:coupon_collection_loading, "Coupons · loading", "screen.coupon.collection", "loading"},
    {:coupon_collection_boundary, "Coupons · one minor unit", "screen.coupon.collection",
     "boundary"},
    {:coupon_collection_long_content, "Coupons · long Unicode", "screen.coupon.collection",
     "long_content"},
    {:coupon_collection_duplicate_labels, "Coupons · duplicate names", "screen.coupon.collection",
     "duplicate_labels"},
    {:coupon_detail_default, "Coupon · related code", "screen.coupon.detail", "default"},
    {:coupon_detail_no_promotion_codes, "Coupon · no related codes", "screen.coupon.detail",
     "no_promotion_codes"},
    {:coupon_detail_read_unavailable, "Coupon · read unavailable", "screen.coupon.detail",
     "read_unavailable"},
    {:coupon_detail_missing_evidence, "Coupon · missing fields", "screen.coupon.detail",
     "missing_evidence"},
    {:coupon_detail_boundary, "Coupon · one minor unit", "screen.coupon.detail", "boundary"},
    {:coupon_detail_long_content, "Coupon · long Unicode", "screen.coupon.detail", "long_content"}
  ]

  def doc,
    do: "Coupon collection and detail stories rendered by their production LiveView owners."

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@tabs, fn {id, label, _entry_id, _state} -> {id, label, nil} end)

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{id: id, description: label, attributes: %{entry_id: entry_id, state: state}}
    end)
  end

  def coverage_rows do
    ["screen.coupon.collection", "screen.coupon.detail"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(%{entry_id: entry_id, state: state}) do
    AdminCatalogStory.render(%{entry_id: entry_id, state: to_string(state)})
  end

  def render(assigns) do
    tab = Map.get(assigns, :tab, :coupon_collection_default)

    case Enum.find(@tabs, &(elem(&1, 0) == tab or to_string(elem(&1, 0)) == to_string(tab))) do
      {_id, _label, entry_id, state} ->
        AdminCatalogStory.render(%{entry_id: entry_id, state: state})

      nil ->
        raise ArgumentError, "unsupported commercial screen tab: #{inspect(tab)}"
    end
  end
end
