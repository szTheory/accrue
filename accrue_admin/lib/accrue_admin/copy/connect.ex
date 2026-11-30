defmodule AccrueAdmin.Copy.Connect do
  @moduledoc false

  # --- Index (ConnectAccountsLive) — prefix connect_accounts_*

  def connect_accounts_breadcrumb_connect, do: "Connect"

  def connect_accounts_page_title, do: "Connect"

  def connect_accounts_eyebrow, do: "Marketplace operations"

  def connect_accounts_headline, do: "Connected accounts"

  def connect_accounts_page_copy_primary,
    do:
      "Stripe Connect accounts on this platform. Check onboarding and payout readiness, or open an account to configure its platform fees."

  def connect_accounts_list_heading, do: connect_accounts_headline()

  def connect_accounts_list_subtitle,
    do: "Find connected accounts that need onboarding or capability work."

  def connect_accounts_list_subtitle(%{"view" => "all"}),
    do: "Review all connected accounts and their stored readiness."

  def connect_accounts_list_subtitle(_params), do: connect_accounts_list_subtitle()

  def connect_accounts_list_first_run_empty_title, do: "No connected accounts yet."

  def connect_accounts_list_first_run_empty_body,
    do: "Accounts appear after onboarding starts."

  def connect_accounts_list_queue_empty_title, do: "No accounts need attention."

  def connect_accounts_list_queue_empty_body,
    do: "View all accounts to inspect onboarded accounts."

  def connect_accounts_list_filtered_empty_title, do: "No connected accounts match these filters."

  def connect_accounts_list_filtered_empty_body,
    do: "Change or reset the filters."

  def connect_accounts_list_loading_label, do: "Loading connected accounts."

  def connect_accounts_list_default_lens_label, do: "Needs attention"

  def connect_accounts_list_all_lens_label, do: "All accounts"

  def connect_accounts_list_result_label_pair, do: {"connected account", "connected accounts"}

  def connect_accounts_kpi_section_aria_label, do: "Current-scope stored account context"

  def connect_accounts_kpi_label_accounts, do: "Stored accounts"

  def connect_accounts_kpi_meta_all_accounts,
    do: "All locally projected connected accounts in this scope"

  def connect_accounts_kpi_label_charges_enabled, do: "Charges enabled"

  def connect_accounts_kpi_delta_submitted_suffix, do: " submitted"

  def connect_accounts_kpi_meta_capability_onboarding,
    do: "Charges-enabled values from stored Stripe snapshots"

  def connect_accounts_kpi_label_overrides, do: "Local fee overrides"

  def connect_accounts_kpi_delta_deauthorized_suffix, do: " deauthorized"

  def connect_accounts_kpi_meta_platform_fee_override,
    do: "Local platform-fee settings in this scope"

  def connect_accounts_table_column_account, do: "Account"

  def connect_accounts_table_column_owner, do: "Local owner reference"

  def connect_accounts_table_column_contact, do: "Contact"

  def connect_accounts_table_column_readiness, do: "Last stored Stripe snapshot readiness"

  def connect_accounts_table_column_override, do: "Local platform fee override"

  def connect_accounts_table_column_status, do: "Local authorization"

  def connect_accounts_filter_label_search, do: "Search"

  def connect_accounts_filter_label_type, do: "Type"

  def connect_accounts_filter_option_type_standard, do: "Standard"

  def connect_accounts_filter_option_type_express, do: "Express"

  def connect_accounts_filter_option_type_custom, do: "Custom"

  def connect_accounts_filter_label_charges, do: "Charges"

  def connect_accounts_filter_option_charges_enabled, do: "Enabled"

  def connect_accounts_filter_option_charges_disabled, do: "Disabled"

  def connect_accounts_filter_label_payouts, do: "Payouts"

  def connect_accounts_filter_option_payouts_enabled, do: "Enabled"

  def connect_accounts_filter_option_payouts_disabled, do: "Disabled"

  def connect_accounts_filter_label_onboarding, do: "Onboarding"

  def connect_accounts_filter_option_onboarding_submitted, do: "Details received"

  def connect_accounts_filter_option_onboarding_pending, do: "Pending"

  def connect_accounts_filter_label_authorization, do: "Authorization"

  def connect_accounts_filter_option_authorization_deauthorized, do: "Deauthorized"

  def connect_accounts_filter_option_authorization_active, do: "Active"

  def connect_accounts_table_empty_title, do: "No connected accounts yet"

  def connect_accounts_table_empty_copy,
    do:
      "Stripe projections will appear here after your integration creates Connect accounts. Check webhooks and owner scope if you expect rows."

  def connect_accounts_apply_filters, do: "Apply filters"

  def connect_accounts_row_owner_fallback, do: "Owner"

  def connect_accounts_readiness_needs_onboarding, do: "Needs onboarding"

  def connect_accounts_readiness_joiner, do: " · "

  def connect_accounts_override_default_only, do: "Default only"

  def connect_accounts_override_saved, do: "Override saved"

  def connect_accounts_status_deauthorized_prefix,
    do: connect_accounts_status_local_deauthorization()

  def connect_accounts_status_local_deauthorization, do: "Local deauthorization recorded"

  def connect_accounts_status_no_deauthorization, do: "No local deauthorization recorded"

  def connect_accounts_contact_unavailable, do: "Contact unavailable"

  def connect_accounts_snapshot_unknown, do: "Last stored Stripe snapshot: unknown"

  def connect_accounts_status_no_email, do: "No email"

  def connect_accounts_error_heading, do: "Connected accounts unavailable"

  def connect_accounts_error_view_failed,
    do:
      "This Connect view failed to load. Retry from the Connect list; if it persists, inspect logs for the owner scope you selected."

  # --- Detail (ConnectAccountLive) — prefix connect_account_*

  def connect_account_page_title, do: "Connect Account"

  def connect_account_breadcrumb_connect, do: "Connect"

  def connect_account_back_to_connect, do: "Back to Connect accounts"

  def connect_account_review_stale,
    do:
      "The account owner or fee policy changed after review. Review the current policy and try again."

  def connect_account_override_unchanged,
    do: "The platform fee override already matches this policy."

  def connect_account_eyebrow, do: "Connect account detail"

  def connect_account_actions_eyebrow, do: "Actions"

  def connect_account_actions_heading, do: "Platform fee override"

  def connect_account_actions_body,
    do:
      "Keep the default platform fee policy unless this connected account needs a local override."

  def connect_account_action_edit_platform_fee_override, do: "Edit platform fee override"

  def connect_account_summary_label_readiness, do: "Account readiness"

  def connect_account_summary_label_owner, do: "Owner"

  def connect_account_summary_label_country, do: "Country"

  def connect_account_summary_label_charges_enabled, do: "Charges enabled"

  def connect_account_summary_label_payouts_enabled, do: "Payouts enabled"

  def connect_account_summary_label_onboarding, do: "Onboarding / details submitted"

  def connect_account_summary_label_override, do: "Platform fee override"

  def connect_account_summary_label_activity, do: "Activity"

  def connect_account_activity_summary, do: "Admin and webhook-sourced account events"

  def connect_account_readiness_ready, do: "Ready"

  def connect_account_readiness_needs_attention, do: "Needs attention"

  def connect_account_readiness_unknown, do: "Unknown"

  def connect_account_provider_snapshot_note,
    do:
      "Provider readiness, capabilities, and requirements below are the last stored Stripe snapshot; this page does not track when Stripe last reported them. Missing values remain unknown. If an observation appears stale, ask the team responsible for your Stripe integration to verify the stored source."

  def connect_account_kpi_section_aria_label, do: "Connect account summary"

  def connect_account_kpi_label_charges, do: "Charges"

  def connect_account_kpi_meta_payouts_prefix, do: "Payouts: "

  def connect_account_kpi_label_onboarding, do: "Onboarding"

  def connect_account_kpi_meta_country_prefix, do: "Country: "

  def connect_account_kpi_label_override, do: "Override"

  def connect_account_override_state_saved, do: "Override saved"

  def connect_account_override_state_default_only, do: "Default only"

  def connect_account_kpi_meta_default_policy_prefix, do: "Default policy: "

  def connect_account_section_capabilities_eyebrow, do: "Capabilities"

  def connect_account_drills_aria_label, do: "Connect account details"

  def connect_account_section_capabilities_heading, do: "Capabilities / requirements"

  def connect_account_detail_label_owner, do: "Local owner reference:"

  def connect_account_detail_label_email, do: "Email:"

  def connect_account_detail_label_type, do: "Account type:"

  def connect_account_detail_label_capabilities, do: "Capabilities:"

  def connect_account_detail_label_requirements, do: "Requirements:"

  def connect_account_section_effective_fee_eyebrow, do: "Effective fee preview"

  def connect_account_section_effective_fee_heading, do: "Platform fee policy"

  def connect_account_detail_label_stored_override, do: "Stored override:"

  def connect_account_detail_label_review_account, do: "Account under review:"

  def connect_account_detail_label_review_owner, do: "Local owner reference under review:"

  def connect_account_detail_label_current_override, do: "Current local override:"

  def connect_account_detail_label_proposed_override, do: "Proposed local override:"

  def connect_account_detail_label_default_policy, do: "Default policy:"

  def connect_account_detail_label_preview_gross, do: "Preview gross:"

  def connect_account_detail_label_computed_fee, do: "Computed fee:"

  def connect_account_default_policy_unavailable, do: "No default fee policy configured"

  def connect_account_proposed_use_default, do: "Remove local override; use the global default"

  def connect_account_section_platform_fee_eyebrow, do: "Platform fee override"

  def connect_account_section_platform_fee_heading, do: "Save a per-account fee policy"

  def connect_account_section_platform_fee_body,
    do:
      "Empty fields fall back to the global `Accrue.Config` default. Validation and preview both use `Accrue.Connect.platform_fee/2` before anything is persisted. This changes Accrue's local policy only; it does not update Stripe readiness or capabilities."

  def connect_account_drawer_title(_account_label), do: "Save a per-account fee policy"

  def connect_account_drawer_subtitle,
    do:
      "Preview the effective fee and verify identity before saving the account override. Cancel closes this review without saving."

  def connect_account_activity_heading, do: "Activity"

  def connect_account_timeline_label, do: "Connect account activity"

  def connect_account_timeline_empty, do: "No connect account activity yet"

  def connect_account_lazy_activity_prompt,
    do: "Open this section to load account activity."

  def connect_account_raw_data_heading, do: "Raw data"

  def connect_account_json_payload_label, do: "Connect account raw data"

  def connect_account_lazy_json_prompt,
    do: "Open this section to load the escaped account payload."

  def connect_account_label_percent, do: "Percent"

  def connect_account_label_fixed_minor_units, do: "Fixed minor units"

  def connect_account_label_min_minor_units, do: "Min minor units"

  def connect_account_label_max_minor_units, do: "Max minor units"

  def connect_account_label_preview_gross_minor_units, do: "Preview gross minor units"

  def connect_account_label_preview_currency, do: "Preview currency"

  def connect_account_save_platform_fee_override, do: "Save platform fee override"

  def connect_account_flash_override_saved, do: "Platform fee override saved."

  def connect_account_step_up_unavailable,
    do:
      "Platform fee override could not start step-up verification. Confirm admin auth configuration before retrying."

  def connect_account_override_state_no_override_saved, do: "No override saved"

  def connect_account_preview_fee_unable, do: "Unable to compute preview"

  def connect_account_preview_gross_invalid, do: "Invalid preview gross"

  def connect_account_status_deauthorized_prefix,
    do: connect_accounts_status_local_deauthorization()

  def connect_account_status_active_authorization,
    do: connect_accounts_status_no_deauthorization()

  def connect_account_enabled_label_true, do: "Enabled"

  def connect_account_enabled_label_false, do: "Disabled"

  def connect_account_enabled_label_unknown, do: "Unknown"

  def connect_account_capabilities_none, do: "No capabilities projected"

  def connect_account_requirements_none, do: "No outstanding requirements"

  def connect_account_requirements_currently_due_prefix, do: "currently due: "

  def connect_account_error_preview_amount_invalid,
    do: "Preview amount must be an integer minor-unit amount"

  def connect_account_error_preview_currency_unknown,
    do: "Preview currency must be a known ISO code"

  def connect_account_error_field_must_be_decimal(field_label),
    do: "#{field_label} must be a decimal value"

  def connect_account_error_field_must_be_integer_minor(field_label),
    do: "#{field_label} must be an integer minor-unit amount"

  def connect_account_not_found,
    do:
      "Connect account not found. Open the Connect list and confirm host authorization and owner scope before retrying. If the record should exist, ask the integration owner to verify the stored Stripe evidence."
end
