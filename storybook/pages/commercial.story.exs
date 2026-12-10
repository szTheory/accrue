defmodule AccrueAdmin.Storybook.Pages.Commercial do
  @moduledoc "Production-rendered coupon and promotion-code collection and detail states."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:coupon_collection_browse, "Coupons (valid coupons)", "screen.coupon.collection", "browse"},
    {:coupon_collection_first_run_empty, "Coupons (no coupons yet)", "screen.coupon.collection",
     "first_run_empty"},
    {:coupon_collection_failure, "Coupons (load failed)", "screen.coupon.collection", "failure"},
    {:coupon_collection_default, "Coupons (search match)", "screen.coupon.collection", "default"},
    {:coupon_collection_queue_empty, "Coupons (none valid)", "screen.coupon.collection",
     "queue_empty"},
    {:coupon_collection_filtered_empty, "Coupons (no matches)", "screen.coupon.collection",
     "filtered_empty"},
    {:coupon_collection_loading, "Coupons (loading)", "screen.coupon.collection", "loading"},
    {:coupon_collection_boundary, "Coupons (one minor unit)", "screen.coupon.collection",
     "boundary"},
    {:coupon_collection_long_content, "Coupons (long Unicode)", "screen.coupon.collection",
     "long_content"},
    {:coupon_collection_duplicate_labels, "Coupons (duplicate names)", "screen.coupon.collection",
     "duplicate_labels"},
    {:coupon_detail_default, "Coupon (related code)", "screen.coupon.detail", "default"},
    {:coupon_detail_no_promotion_codes, "Coupon (no related codes)", "screen.coupon.detail",
     "no_promotion_codes"},
    {:coupon_detail_read_unavailable, "Coupon (read unavailable)", "screen.coupon.detail",
     "read_unavailable"},
    {:coupon_detail_missing_evidence, "Coupon (missing fields)", "screen.coupon.detail",
     "missing_evidence"},
    {:coupon_detail_boundary, "Coupon (one minor unit)", "screen.coupon.detail", "boundary"},
    {:coupon_detail_long_content, "Coupon (long Unicode)", "screen.coupon.detail",
     "long_content"},
    {:promotion_collection_default, "Promotion codes (active)",
     "screen.promotion-code.collection", "default"},
    {:promotion_collection_queue_empty, "Promotion codes (active queue empty)",
     "screen.promotion-code.collection", "queue_empty"},
    {:promotion_collection_filtered_empty, "Promotion codes (no matches)",
     "screen.promotion-code.collection", "filtered_empty"},
    {:promotion_collection_loading, "Promotion codes (loading)",
     "screen.promotion-code.collection", "loading"},
    {:promotion_collection_boundary, "Promotion codes (limit reached)",
     "screen.promotion-code.collection", "boundary"},
    {:promotion_collection_long_content, "Promotion codes (long Unicode)",
     "screen.promotion-code.collection", "long_content"},
    {:promotion_collection_duplicate_labels, "Promotion codes (normalized labels)",
     "screen.promotion-code.collection", "duplicate_labels"},
    {:promotion_detail_default, "Promotion code (linked coupon)", "screen.promotion-code.detail",
     "default"},
    {:promotion_detail_no_coupon, "Promotion code (no coupon)", "screen.promotion-code.detail",
     "no_coupon"},
    {:promotion_detail_read_unavailable, "Promotion code (read unavailable)",
     "screen.promotion-code.detail", "read_unavailable"},
    {:promotion_detail_missing_evidence, "Promotion code (missing fields)",
     "screen.promotion-code.detail", "missing_evidence"},
    {:promotion_detail_boundary, "Promotion code (redemption boundary)",
     "screen.promotion-code.detail", "boundary"},
    {:promotion_detail_long_content, "Promotion code (long Unicode)",
     "screen.promotion-code.detail", "long_content"}
  ]

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@tabs, fn {id, label, _entry_id, _state} -> {id, label, nil} end)

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{id: id, description: label, attributes: %{entry_id: entry_id, state: state}}
    end)
  end

  def coverage_rows do
    [
      "screen.coupon.collection",
      "screen.coupon.detail",
      "screen.promotion-code.collection",
      "screen.promotion-code.detail"
    ]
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
