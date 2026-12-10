defmodule AccrueAdmin.Copy.BillingEvent do
  @moduledoc false

  # --- Events index (EventsLive) — prefix billing_events_*

  def billing_event_label(value), do: AccrueAdmin.EventPresentation.for(value).label

  def billing_event_actor_label("system"), do: "App"
  def billing_event_actor_label("oban"), do: "Background job"
  def billing_event_actor_label("admin"), do: "Admin"
  def billing_event_actor_label("webhook"), do: "Webhook"
  def billing_event_actor_label("user"), do: "User"
  def billing_event_actor_label(_actor_type), do: "Unknown actor"

  def billing_events_dashboard_history_link_label, do: "View full history in Audit Events"

  def billing_events_page_title, do: "Audit Events"

  def billing_events_breadcrumb_events, do: "Audit Events"

  def events_list_heading, do: "Audit Events"

  def events_list_subtitle, do: "Find what changed, when it happened, and how it was recorded."

  def events_list_first_run_empty_title, do: "No billing events yet."

  def events_list_first_run_empty_body,
    do: "Events appear when billing state changes are recorded."

  def events_list_filtered_empty_title, do: "No billing events found for these filters."

  def events_list_filtered_empty_body,
    do: "Change the actor or source filters, or reset filters to widen the list."

  def events_list_loading_label, do: "Loading billing events."

  def events_list_default_lens_label, do: "All events"

  def events_list_all_lens_label, do: "All events"

  def events_list_admin_changes_label, do: "Admin actions"

  def events_list_result_label_pair, do: {"event", "events"}

  def billing_events_kpi_section_aria_label, do: "Event summary"

  def billing_events_kpi_label_ledger_rows, do: "Events"

  def billing_events_kpi_meta_total_append_only, do: "Total append-only events recorded locally"

  def billing_events_kpi_label_webhook_sourced, do: "Linked webhooks"

  def billing_events_kpi_delta_admin_suffix, do: " admin"

  def billing_events_kpi_meta_webhook_cause_chain, do: "Rows linked back to a webhook cause chain"

  def billing_events_kpi_label_last_24h, do: "Last 24h"

  def billing_events_kpi_delta_subject_types_suffix, do: " subject types"

  def billing_events_kpi_meta_recent_cross_resource, do: "Recent cross-resource billing activity"

  def billing_events_table_column_event, do: "Event"

  def billing_events_table_column_subject, do: "Record"

  def billing_events_table_column_actor, do: "Recorded by"

  def billing_events_table_column_webhook_source, do: "Linked webhook"

  def billing_events_table_column_when, do: "When"

  def billing_events_filter_label_search, do: "Search"

  def billing_events_filter_label_event_type, do: "Event type"

  def billing_events_filter_label_actor_type, do: "Recorded by"

  def billing_events_filter_label_subject_type, do: "Record type"

  def billing_events_filter_label_source_webhook_id, do: "Source webhook id"

  def billing_events_table_empty_title, do: "No billing events matched"

  def billing_events_table_empty_copy,
    do: "Loosen filters or trigger a subscription or invoice change, then refresh this index."

  def billing_events_apply_filters, do: "Apply filters"

  def billing_events_eyebrow_organization, do: "Organization activity feed"

  def billing_events_eyebrow_global, do: "Global activity feed"

  def billing_events_heading_organization, do: "Event log"

  def billing_events_heading_global, do: "Event log"

  def billing_events_copy_organization,
    do:
      "An append-only record of every billing and admin action in this organization. Filter by actor or subject to trace who did what, and when."

  def billing_events_copy_global,
    do:
      "An append-only record of every billing and admin action across all organizations. Filter by actor or subject to trace who did what, and when."

  def billing_events_webhook_source_direct, do: "No linked webhook"

  def billing_events_when_unknown, do: "Unknown"

  def billing_event_not_found,
    do: "Event not found. Open the events list and confirm owner scope before retrying."

  # --- Event detail (EventLive) — prefix event_detail_*

  def event_detail_eyebrow, do: "Event detail"

  def event_detail_section_heading, do: "Event details"

  def event_detail_related_resources_title, do: "Related resources"

  def event_detail_related_resources_empty, do: "No linked billing records are available."

  def event_detail_no_linked_webhook, do: "No linked webhook"

  def event_detail_lazy_activity_heading, do: "Activity"

  def event_detail_lazy_activity_label, do: "Event activity"

  def event_detail_lazy_activity_prompt, do: "Open this section to load activity."

  def event_detail_lazy_activity_empty_label, do: "No activity"

  def event_detail_lazy_activity_empty_body,
    do: "This record has no recorded activity yet. Core details remain available above."

  def event_detail_json_payload_label, do: "Event payload"

  def event_detail_lazy_raw_data_prompt, do: "Open this section to load raw data."
end
