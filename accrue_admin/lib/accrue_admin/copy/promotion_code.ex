defmodule AccrueAdmin.Copy.PromotionCode do
  @moduledoc false

  def promotion_codes_breadcrumb_index, do: "Promotion codes"

  def promotion_codes_index_eyebrow, do: "Discount management"

  def promotion_codes_index_headline, do: "Promotion codes"

  def promotion_codes_index_body_primary,
    do:
      "Customer-facing codes that apply a coupon at checkout. Search by code, or open one to see its coupon and redemptions."

  def promotion_codes_list_heading, do: "Find active codes"

  def promotion_codes_list_subtitle, do: "Review customer-facing codes tied to coupons."

  def promotion_codes_list_first_run_empty_title, do: "No promotion codes yet."

  def promotion_codes_list_first_run_empty_body,
    do: "Codes appear after customer-facing discounts sync locally."

  def promotion_codes_list_queue_empty_title, do: "No active codes."

  def promotion_codes_list_queue_empty_body,
    do: "View all promotion codes to inspect inactive or expired codes."

  def promotion_codes_list_filtered_empty_title, do: "No promotion codes match these filters."

  def promotion_codes_list_filtered_empty_body,
    do: "Try a different search or reset the filters."

  def promotion_codes_list_loading_label, do: "Loading promotion codes."

  def promotion_codes_list_default_lens_label, do: "Active codes"

  def promotion_codes_list_all_lens_label, do: "All promotion codes"

  def promotion_codes_list_result_label_pair, do: {"promotion code", "promotion codes"}

  def promotion_codes_index_kpi_section_aria_label, do: "Catalog totals"

  def promotion_codes_kpi_label_codes, do: "All catalog promotion codes"

  def promotion_codes_kpi_meta_all_local_rows, do: "All local promotion code rows"

  def promotion_codes_kpi_label_active, do: "Codes marked active"

  def promotion_codes_kpi_inactive_suffix, do: " inactive"

  def promotion_codes_kpi_meta_activation_state, do: "Operator-visible activation state"

  def promotion_codes_kpi_label_expiring, do: "Codes with an expiry not in the past"

  def promotion_codes_kpi_redemptions_suffix, do: " redemptions"

  def promotion_codes_kpi_meta_expiring, do: "Codes with an explicit expiry timestamp"

  def promotion_codes_table_column_code, do: "Promotion code"

  def promotion_codes_table_column_coupon, do: "Coupon"

  def promotion_codes_table_column_status, do: "Status"

  def promotion_codes_table_column_redemptions, do: "Redemptions"

  def promotion_codes_table_column_expires, do: "Expires"

  def promotion_codes_filter_label_search, do: "Search"

  def promotion_codes_filter_label_status, do: "Status"

  def promotion_codes_filter_option_active, do: "Active"

  def promotion_codes_filter_option_inactive, do: "Inactive"

  def promotion_codes_filter_label_coupon_id, do: "Coupon id"

  def promotion_codes_table_empty_title, do: "No promotion codes matched"

  def promotion_codes_table_empty_copy,
    do: "Adjust the code filters or wait for the next projection sync."

  def promotion_codes_page_title_index, do: "Promotion Codes"

  def promotion_code_detail_eyebrow, do: "Promotion code detail"

  def promotion_code_detail_kpi_section_aria_label, do: "Promotion code summary"

  def promotion_code_kpi_label_coupon, do: "Coupon"

  def promotion_code_kpi_meta_parent_discount, do: "Parent discount definition"

  def promotion_code_kpi_label_redemptions, do: "Redemptions"

  def promotion_code_kpi_label_expires, do: "Expires"

  def promotion_code_kpi_meta_expiry_boundary, do: "Operator-visible expiry boundary"

  def promotion_code_section_parent_coupon_eyebrow, do: "Parent coupon"

  def promotion_code_section_navigate_heading, do: "Navigate back to the discount definition"

  def promotion_code_redemption_boundaries_heading, do: "Redemption boundaries"

  def promotion_code_detail_no_coupon_projection,
    do: "No coupon projection is linked to this promotion code."

  def promotion_code_coupon_unavailable(id), do: "Coupon record unavailable (#{id})"

  def promotion_code_unknown_value, do: "Not recorded"

  def promotion_code_redemptions_unknown, do: "Redemption count not recorded"

  def promotion_code_customer_restriction_unknown, do: "Customer restriction not recorded"

  def promotion_code_json_payload_label, do: "Promotion code payload"

  def promotion_code_lazy_activity_heading, do: "Activity"

  def promotion_code_lazy_activity_label, do: "Promotion code activity"

  def promotion_code_lazy_activity_prompt, do: "Open this section to load activity."

  def promotion_code_lazy_activity_empty_label, do: "No activity"

  def promotion_code_lazy_activity_empty_body,
    do: "This record has no recorded activity yet. Core details remain available above."

  def promotion_code_lazy_raw_data_heading, do: promotion_code_json_payload_label()

  def promotion_code_lazy_raw_data_prompt, do: "Open this section to load raw data."

  def promotion_code_page_title_show, do: "Promotion Code"

  def promotion_codes_coupon_none_label, do: "No coupon linked"

  def promotion_codes_status_active, do: "Active"

  def promotion_codes_status_inactive, do: "Inactive"

  def promotion_codes_status_active_expires_separator, do: "Active · expires "

  def promotion_code_redeem_by_no_expiry, do: "No expiry"

  def promotion_codes_expires_summary_no_expiry, do: "No expiry"

  def promotion_code_kpi_meta_unlimited_cap, do: "Limit not recorded"

  def promotion_code_status_unknown, do: "Activity state not recorded"

  def promotion_code_not_found,
    do:
      "Promotion code not found. Open the promotion codes list and confirm owner scope before retrying."
end
