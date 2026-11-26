defmodule AccrueAdmin.Copy.Invoice do
  @moduledoc false

  # Invoice list + detail (InvoicesLive, InvoiceLive) — Phase 54, ADM-08

  def invoices_index_empty_title, do: "No invoices for this organization yet"

  def invoices_index_empty_copy,
    do:
      "Invoices are created as Accrue records billing activity. If you expected invoices, adjust filters or confirm organization scope."

  def invoice_select_action_warning, do: "Select an invoice action before confirming."

  def invoice_pdf_open_info, do: "Open PDF now uses the shared invoice render path."

  def invoice_action_recorded_info, do: "Invoice action recorded."

  def invoice_action_unavailable do
    "This invoice action is unavailable for the current state or owner scope. Return to the invoice and choose one of its listed actions."
  end

  def invoices_page_title_index, do: "Invoices"

  def invoices_index_breadcrumb_invoices, do: "Invoices"

  def invoices_index_eyebrow, do: "Invoices"

  def invoices_index_headline, do: "Invoices"

  def invoices_index_body,
    do:
      "Open and uncollectible invoices first — your collections queue. Switch status or search by customer to widen the view."

  def invoices_list_heading, do: "Invoices"

  def invoices_list_subtitle, do: "Review outstanding balances and invoice history."

  def invoices_list_first_run_empty_title, do: "No invoices yet."

  def invoices_list_first_run_empty_body,
    do: "Invoices appear when subscriptions activate or renew."

  def invoices_list_queue_empty_title, do: "No invoices need collection."

  def invoices_list_queue_empty_body,
    do: "View all invoices to review the ledger."

  def invoices_list_filtered_empty_title, do: "No invoices match these filters."

  def invoices_list_filtered_empty_body,
    do: "Try a different search or reset the filters."

  def invoices_list_loading_label, do: "Loading invoices."

  def invoices_list_default_lens_label, do: "Needs collection"

  def invoices_list_all_lens_label, do: "All invoices"

  def invoices_list_result_label_pair, do: {"invoice", "invoices"}

  def invoices_list_matching_result_label_pair,
    do: {"matching invoice", "matching invoices"}

  def invoices_kpi_section_aria_label, do: "Invoice summary"

  def invoices_kpi_open_label, do: "Open"

  def invoices_kpi_open_meta, do: "Invoices still collecting payment"

  def invoices_kpi_paid_label, do: "Paid"

  def invoices_kpi_paid_meta, do: "Settled invoices in the local projection"

  def invoices_kpi_uncollectible_label, do: "Uncollectible"

  def invoices_kpi_uncollectible_void_delta_suffix, do: " void"

  def invoices_kpi_uncollectible_meta, do: "Operator-driven collection stops"

  def invoices_column_invoice, do: "Invoice"
  def invoices_column_customer, do: "Customer"
  def invoices_column_status, do: "Status"
  def invoices_column_due_date, do: "Due date"
  def invoices_column_balance, do: "Balance due"
  def invoices_column_collection, do: "Collection method"

  def invoices_card_customer, do: "Customer"
  def invoices_card_action, do: "Action"
  def invoices_card_action_label, do: "View invoice"
  def invoices_due_date_no_due, do: "No due date"
  def invoices_due_date_unavailable, do: "Due date unavailable"
  def invoices_overdue_signal, do: "Overdue"

  def invoices_filter_search, do: "Search"
  def invoices_filter_status, do: "Status"
  def invoices_filter_customer_id, do: "Customer id"
  def invoices_filter_collection, do: "Collection"

  def invoices_filter_status_draft, do: "Draft"
  def invoices_filter_status_open, do: "Open"
  def invoices_filter_status_paid, do: "Paid"
  def invoices_filter_status_uncollectible, do: "Uncollectible"
  def invoices_filter_status_void, do: "Void"

  def invoices_filter_collection_automatic, do: "Auto-charge"
  def invoices_filter_collection_send_invoice, do: "Send invoice"

  def invoices_collection_method_label(value)
      when value in [:charge_automatically, "charge_automatically", "automatic"],
      do: invoices_filter_collection_automatic()

  def invoices_collection_method_label(value) when value in [:send_invoice, "send_invoice"],
    do: invoices_filter_collection_send_invoice()

  def invoices_collection_method_label(_value), do: "Unknown"

  def invoices_balance_word_due, do: "due"
  def invoices_balance_word_paid, do: "paid"
  def invoices_balance_word_remaining, do: "remaining"
  def invoices_balance_sep, do: " · "

  def invoices_balance_summary(due, paid, remaining) do
    sep = invoices_balance_sep()

    "#{due} #{invoices_balance_word_due()}#{sep}#{paid} #{invoices_balance_word_paid()}#{sep}#{remaining} #{invoices_balance_word_remaining()}"
  end

  def invoice_page_title_detail, do: "Invoice"

  def invoice_breadcrumb_invoices, do: "Invoices"

  def invoice_detail_eyebrow, do: "Invoice detail"

  def invoice_detail_due_prefix, do: "due "

  def invoice_detail_kpi_section_aria_label, do: "Invoice summary"

  def invoice_kpi_status_label, do: "Status"

  def invoice_kpi_amount_due_label, do: "Amount due"

  def invoice_kpi_amount_due_delta_suffix, do: " paid"

  def invoice_kpi_amount_remaining_meta_suffix, do: " remaining"

  def invoice_kpi_line_items_label, do: "Line items"

  def invoice_kpi_line_items_meta,
    do: "PDF preview stays on the Phase 6 invoice render path"

  def invoice_tax_risk_eyebrow, do: "Tax risk"

  def invoice_tax_risk_heading, do: "Invoice finalization needs tax-location recovery"

  def invoice_tax_disabled_reason_label, do: "Automatic tax disabled reason:"

  def invoice_tax_finalization_failure_label, do: "Finalization failure code:"

  def invoice_tax_recovery_body,
    do:
      "This view reflects local invoice state only. Repair the customer tax location, then retry finalization from Accrue."

  def invoice_actions_eyebrow, do: "Admin actions"

  def invoice_actions_heading, do: "Invoice workflow controls"

  def invoice_actions_body,
    do:
      "Review the invoice status and available evidence before choosing an applicable next step."

  def invoice_action_finalize, do: "Finalize invoice"
  def invoice_action_add_line_item, do: "Add line item"
  def invoice_action_manual_pay, do: "Pay invoice"
  def invoice_action_void, do: "Void invoice"
  def invoice_action_mark_uncollectible, do: "Mark uncollectible"
  def invoice_action_documents, do: "Review documents"

  def invoice_drill_collection_actions, do: "Collection details"

  def invoice_drill_tax_documents, do: "Tax and documents"

  def invoice_drawer_subtitle,
    do: "Review the staged invoice action before confirming it."

  def invoice_documents_drawer_title, do: "Invoice documents"

  def invoice_lazy_activity_prompt, do: "Open this section to load invoice activity."

  def invoice_static_activity_unloaded,
    do: "Invoice activity was not loaded for this example."

  def invoice_collection_cause_unknown,
    do: "This invoice does not show why a balance is still due."

  def invoice_payment_dates_unavailable,
    do: "The invoice records how much was paid. See Activity for any payment dates on record."

  def invoice_collection_tax_blocker,
    do: "See Tax and documents for the recorded finalization issue."

  def invoice_lazy_json_prompt, do: "Open this section to load the escaped invoice payload."

  def invoice_static_payload_intro, do: "Invoice data recorded in Accrue."

  def invoice_json_payload_label, do: "Invoice payload"

  def invoice_confirm_panel_label, do: "Confirm action"

  def invoice_confirm_action_verb, do: "Confirm"

  def invoice_confirm_cancel, do: "Back to invoice"

  def invoice_remove_manual_item_cancel, do: "Cancel"

  def invoice_review_invoice_label, do: "Invoice ID"

  def invoice_review_customer_label, do: "Customer"

  def invoice_review_customer_id_label, do: "Customer ID"

  def invoice_review_owner_label, do: "Owner target"

  def invoice_review_owner_scope_label, do: "Owner scope"

  def invoice_review_status_label, do: "Current status"

  def invoice_review_admin_label, do: "Current Admin"

  def invoice_step_up_challenge_message("void", invoice_id),
    do: "Verify void invoice #{invoice_id}"

  def invoice_step_up_challenge_message("mark_uncollectible", invoice_id),
    do: "Verify marking invoice #{invoice_id} uncollectible"

  def invoice_step_up_challenge_message(action_type, invoice_id),
    do: "Verify #{action_type} action for invoice #{invoice_id}"

  def invoice_confirm_workflow_message(action_label, source_suffix),
    do:
      invoice_confirm_workflow_message(
        action_label,
        "this invoice",
        "run the existing invoice workflow APIs",
        "record an admin audit row for the invoice action",
        source_suffix
      )

  def invoice_confirm_workflow_message(
        action_label,
        invoice_label,
        billing_effect,
        audit_consequence,
        source_suffix
      ) do
    "#{action_label}: This will #{billing_effect} for #{invoice_label} and #{audit_consequence}.#{source_suffix} Confirm invoice action."
  end

  def invoice_confirm_source_event_suffix(source_event_id),
    do: " Source event ##{source_event_id} will be linked."

  def invoice_pdf_section_eyebrow, do: "PDF"

  def invoice_pdf_heading, do: "Preview and download"

  def invoice_pdf_body,
    do:
      "Open PDF reuses `Accrue.Billing.render_invoice_pdf/2` and never invents a new storage path."

  def invoice_open_pdf_button, do: "Open PDF"

  def invoice_processor_pdf_link, do: "Processor PDF"

  def invoice_hosted_invoice_link, do: "Hosted invoice"

  def invoice_open_rendered_pdf_link, do: "Open rendered PDF"

  def invoice_download_rendered_pdf_link, do: "Download rendered PDF"

  def invoice_line_items_eyebrow, do: "Line items"

  def invoice_line_items_heading, do: "Invoice rows"

  def invoice_line_item_qty_prefix, do: "qty "

  def invoice_line_item_proration_suffix, do: " · proration"

  def invoice_line_item_period_separator, do: " to "

  def invoice_line_items_empty, do: "No line items are projected for this invoice yet."

  def invoice_timeline_eyebrow, do: "Timeline"

  def invoice_timeline_heading, do: "Invoice events"

  def invoice_timeline_label, do: "Invoice events"

  def invoice_timeline_empty, do: "No invoice-scoped events yet"

  def invoice_source_event_label, do: "Source event"

  def invoice_source_event_none, do: "None"

  def invoice_pdf_render_failed_prefix, do: "Could not render PDF: "

  def invoice_pdf_summary_processor_ready, do: "processor PDF ready"

  def invoice_pdf_summary_hosted_ready, do: "hosted invoice ready"

  def invoice_pdf_summary_render_on_demand, do: "render on demand"

  # Phase 139: Ad-hoc Invoices Admin UI
  def invoice_add_manual_item_cta, do: "Add manual line item"
  def invoice_empty_manual_items_heading, do: "No manual adjustments yet"

  def invoice_empty_manual_items_body,
    do:
      "Draft invoices can include one-off charges or credits here. Add a manual line item to preview how it will appear before finalization."

  def invoice_add_manual_item_error,
    do:
      "We couldn’t save this invoice adjustment. Check the description, amount, and draft status, then try again."

  def invoice_remove_manual_item_confirm,
    do:
      "Remove manual line item: This removes the adjustment from the draft invoice before finalization. Confirm removal to continue."

  def invoice_add_manual_item_success,
    do: "Manual line item saved. It will appear on the finalized invoice."

  def invoice_remove_manual_item_success, do: "Manual line item removed from the draft invoice."
  def invoice_draft_locked_guidance, do: "Only draft invoices can be adjusted from admin."
  def invoice_manual_row_badge, do: "Manual adjustment"

  def invoice_not_found,
    do: "Invoice not found. Open the invoice list and confirm owner scope before retrying."
end
