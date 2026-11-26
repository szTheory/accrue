defmodule AccrueAdmin.Storybook.Pages.BillingRecords do
  @moduledoc "Production-rendered invoice and payment screens selected by stable catalog ID and state."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:invoice_collection_default, "Invoice queue", "screen.invoice.collection", "default"},
    {:invoice_collection_search, "Invoice queue · one search result", "screen.invoice.collection",
     "search"},
    {:invoice_collection_send_invoice, "Invoice queue · payment deadline",
     "screen.invoice.collection", "send_invoice"},
    {:invoice_collection_filtered_empty, "Invoice queue · no matches",
     "screen.invoice.collection", "filtered_empty"},
    {:invoice_collection_loading, "Invoice queue · loading", "screen.invoice.collection",
     "loading"},
    {:invoice_collection_long_content, "Invoice queue · long content",
     "screen.invoice.collection", "long_content"},
    {:invoice_collection_duplicate_labels, "Invoice queue · duplicate labels",
     "screen.invoice.collection", "duplicate_labels"},
    {:invoice_detail_default, "Invoice detail", "screen.invoice.detail", "default"},
    {:invoice_detail_partial_payment, "Partially paid invoice", "screen.invoice.detail",
     "partial_payment"},
    {:invoice_detail_action_review, "Invoice action review", "screen.invoice.detail",
     "action_review"},
    {:invoice_detail_tax_failure, "Invoice tax failure", "screen.invoice.detail", "tax_failure"},
    {:invoice_detail_missing_evidence, "Invoice · missing evidence", "screen.invoice.detail",
     "missing_evidence"},
    {:invoice_detail_boundary, "Invoice · one minor unit", "screen.invoice.detail", "boundary"},
    {:invoice_detail_success, "Invoice · paid", "screen.invoice.detail", "success"},
    {:invoice_detail_long_content, "Invoice · long content", "screen.invoice.detail",
     "long_content"},
    {:invoice_detail_step_up, "Invoice · step-up", "screen.invoice.detail", "step_up"},
    {:payment_collection_default, "Payment list", "screen.payment.collection", "default"},
    {:payment_collection_filtered_empty, "Payment list · no matches", "screen.payment.collection",
     "filtered_empty"},
    {:payment_collection_loading, "Payment list · loading", "screen.payment.collection",
     "loading"},
    {:payment_collection_long_content, "Payment list · long content", "screen.payment.collection",
     "long_content"},
    {:payment_collection_duplicate_labels, "Payment list · duplicate labels",
     "screen.payment.collection", "duplicate_labels"},
    {:payment_detail_questioned_payment, "Payment investigation", "screen.payment.detail",
     "questioned_payment"},
    {:payment_detail_missing_evidence, "Payment · missing evidence", "screen.payment.detail",
     "missing_evidence"},
    {:payment_detail_zero_refundable, "Payment · zero refundable", "screen.payment.detail",
     "zero_refundable"},
    {:payment_detail_fully_refunded, "Payment · fully refunded", "screen.payment.detail",
     "fully_refunded"},
    {:payment_detail_braintree_capability, "Payment · Braintree capability",
     "screen.payment.detail", "braintree_capability"},
    {:payment_detail_unsupported_processor, "Payment · unsupported processor",
     "screen.payment.detail", "unsupported_processor"},
    {:payment_detail_review_refund, "Refund review", "screen.payment.detail", "review_refund"},
    {:payment_detail_awaiting_step_up, "Refund · verify identity", "screen.payment.detail",
     "awaiting_step_up"},
    {:payment_detail_dispatching, "Refund · dispatch boundary", "screen.payment.detail",
     "dispatching"},
    {:payment_detail_result_confirmed, "Refund · result sample", "screen.payment.detail",
     "result_confirmed"},
    {:payment_detail_result_pending, "Refund · pending", "screen.payment.detail",
     "result_pending"},
    {:payment_detail_result_failed, "Refund · declined", "screen.payment.detail",
     "result_failed"},
    {:payment_detail_result_unconfirmed, "Refund · unconfirmed", "screen.payment.detail",
     "result_unconfirmed"},
    {:payment_detail_long_content, "Payment · long content", "screen.payment.detail",
     "long_content"}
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
    [
      "screen.invoice.collection",
      "screen.invoice.detail",
      "screen.payment.collection",
      "screen.payment.detail"
    ]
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
