defmodule AccrueAdmin.Copy.Coupon do
  @moduledoc false

  def coupon_breadcrumb_coupons, do: "Coupons"

  def coupon_index_eyebrow, do: "Discount management"

  def coupon_index_headline, do: "Coupons"

  def coupon_index_body_primary,
    do:
      "Browse locally stored coupon definitions and their recorded terms, validity, and redemption counts."

  def coupons_list_heading, do: coupon_breadcrumb_coupons()

  def coupons_list_subtitle, do: "Review stored terms and recorded validity for each coupon."

  def coupons_list_first_run_empty_title, do: "No coupons yet."

  def coupons_list_first_run_empty_body,
    do: "Coupons from your payment provider will appear here once they sync."

  def coupons_list_queue_empty_title, do: "No valid coupons."

  def coupons_list_queue_empty_body,
    do: "View all coupons to inspect invalid or expired definitions."

  def coupons_list_filtered_empty_title, do: "No coupons match these filters."

  def coupons_list_filtered_empty_body,
    do: "Check the name or ID, or reset the filters."

  def coupons_list_loading_label, do: "Loading coupons."

  def coupons_list_default_lens_label, do: "Valid coupons"

  def coupons_list_all_lens_label, do: "All coupons"

  def coupons_list_result_label_pair, do: {"coupon", "coupons"}

  def coupon_index_body_link_prefix, do: "To review customer-facing codes,"

  def coupon_index_promotion_codes_link_text, do: "open promotion codes"

  def coupon_index_kpi_section_aria_label, do: "Catalog totals"

  def coupon_kpi_label_coupons, do: "All catalog coupons"

  def coupon_kpi_meta_all_local_coupons, do: "All local coupon rows"

  def coupon_kpi_label_valid, do: "Coupons marked valid locally"

  def coupon_kpi_invalid_suffix, do: " invalid"

  def coupon_kpi_meta_validity_projection, do: "Current validity flag from the local projection"

  def coupon_kpi_label_promotion_codes, do: "Catalog promotion codes"

  def coupon_kpi_meta_promotion_codes_child,
    do: "Separate child-code surface linked back to coupons"

  def coupon_kpi_redemptions_suffix, do: " coupon redemptions"

  def coupon_table_column_coupon, do: "Coupon"

  def coupon_table_column_discount, do: "Discount"

  def coupon_table_column_redemptions, do: "Redemptions"

  def coupon_table_column_status, do: "Status"

  def coupon_table_column_redeem_by, do: "Redeem by"

  def coupon_filter_label_search, do: "Search"

  def coupon_filter_label_validity, do: "Validity"

  def coupon_filter_option_valid, do: "Valid"

  def coupon_filter_option_invalid, do: "Invalid"

  def coupon_table_empty_title, do: "No coupons matched"

  def coupon_table_empty_copy,
    do: "Adjust the discount filters or wait for the next projection sync."

  def coupon_page_title_index, do: "Coupons"

  def coupon_detail_eyebrow, do: "Coupon detail"

  def coupon_detail_kpi_section_aria_label, do: "Coupon summary"

  def coupon_kpi_label_redemptions, do: "Redemptions"

  def coupon_detail_section_promotion_codes_eyebrow, do: "Promotion codes"

  def coupon_detail_section_codes_heading, do: "Promotion codes"

  def coupon_detail_promotion_codes_description,
    do: "Codes customers enter to redeem this coupon’s discount."

  def coupon_detail_promotion_codes_empty,
    do: "No promotion codes currently reference this coupon."

  def coupon_detail_section_projection_eyebrow, do: "Projection details"

  def coupon_detail_section_projection_heading, do: "Record details"

  def coupon_detail_label_duration, do: "Duration:"

  def coupon_detail_label_currency, do: "Currency:"

  def coupon_detail_label_processor, do: "Processor:"

  def coupon_kpi_meta_redemptions_cap, do: "Limit not recorded"

  def coupon_unknown_value, do: "Not recorded"

  def coupon_processor_id_label, do: "Processor ID"

  def coupon_local_id_label, do: "Local coupon ID"

  def coupon_promotion_code_local_id_label, do: "Local promotion code ID"

  def coupon_redemptions_unknown, do: "Redemption count not recorded"

  def coupon_provider_restrictions_unknown, do: "Provider restrictions not recorded"

  def coupon_promotion_code_unavailable(id), do: "Coupon record unavailable (#{id})"

  def coupon_kpi_meta_promotion_codes_linked, do: "Explicit child codes linked to this coupon"

  def coupon_kpi_label_redeem_by, do: "Redeem by"

  def coupon_kpi_meta_redeem_by, do: "Local expiry boundary for operator review"

  def coupon_page_title_show, do: "Coupon"

  def coupon_status_valid, do: "Valid"

  def coupon_status_invalid, do: "Invalid"

  def coupon_redeem_by_no_expiry, do: "No expiry"

  def coupon_discount_processor_defined, do: "Processor-defined"

  def coupon_promotion_code_status_active, do: "Active"

  def coupon_promotion_code_status_inactive, do: "Inactive"

  def coupon_promotion_code_status_active_until_prefix, do: "Active until "

  def coupon_not_found,
    do: "Coupon not found. Open the coupons list and confirm owner scope before retrying."

  def discount_summary(coupon, missing_fields \\ MapSet.new())

  def discount_summary(coupon, missing_fields) do
    if Enum.any?(
         [:amount_off_minor, :amount_off_cents, :percent_off],
         &Enum.member?(missing_fields, &1)
       ) do
      "Discount not recorded"
    else
      discount_summary_from_record(coupon)
    end
  end

  defp discount_summary_from_record(%{amount_off_minor: amount, currency: currency})
       when is_integer(amount) and amount > 0,
       do: format_minor(amount, currency)

  defp discount_summary_from_record(%{amount_off_cents: amount, currency: currency})
       when is_integer(amount) and amount > 0,
       do: format_minor(amount, currency)

  defp discount_summary_from_record(%{percent_off: %Decimal{} = percent}),
    do: Decimal.to_string(percent, :normal) <> "% off"

  defp discount_summary_from_record(_coupon),
    do: coupon_discount_processor_defined()

  def duration_summary(%{duration: "once"}), do: "Applies to the first invoice"
  def duration_summary(%{duration: "forever"}), do: "Applies with no end date"

  def duration_summary(%{duration: "repeating", duration_in_months: 1}),
    do: "For 1 month after it’s applied"

  def duration_summary(%{duration: "repeating", duration_in_months: months})
      when is_integer(months) and months > 1,
      do: "For #{months} months after it’s applied"

  def duration_summary(_coupon), do: "Duration not recorded"

  defp format_minor(amount_minor, currency) when is_integer(amount_minor) do
    case normalize_currency(currency) do
      {:ok, currency_atom} ->
        Accrue.Invoices.Render.format_money(
          amount_minor,
          currency_atom,
          Accrue.Config.default_locale()
        ) <> " off"

      {:error, :missing} ->
        "Amount unavailable (currency missing)"

      {:error, {:unsupported, code}} ->
        "Amount unavailable (unsupported currency: #{code})"

      {:error, :unknown} ->
        "Amount unavailable (currency unknown)"
    end
  end

  defp normalize_currency(nil), do: {:error, :missing}

  defp normalize_currency(currency) when is_atom(currency) do
    case Money.Currency.currency_for_code(Atom.to_string(currency)) do
      {:ok, _currency} -> {:ok, currency}
      _unknown -> {:error, {:unsupported, Atom.to_string(currency)}}
    end
  end

  defp normalize_currency(currency) when is_binary(currency) do
    code = String.downcase(currency)

    try do
      code
      |> String.to_existing_atom()
      |> normalize_currency()
    rescue
      ArgumentError -> {:error, {:unsupported, currency}}
    end
  end

  defp normalize_currency(_currency), do: {:error, :unknown}
end
