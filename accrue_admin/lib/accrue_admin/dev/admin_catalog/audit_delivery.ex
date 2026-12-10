if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.AuditDelivery do
    @moduledoc false

    @audit_path ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
    @phase_255 ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"
    @router "accrue_admin/lib/accrue_admin/router.ex"
    @nav "accrue_admin/lib/accrue_admin/nav.ex"
    @events_live "accrue_admin/lib/accrue_admin/live/events_live.ex"
    @event_live "accrue_admin/lib/accrue_admin/live/event_live.ex"
    @webhooks_live "accrue_admin/lib/accrue_admin/live/webhooks_live.ex"
    @webhook_live "accrue_admin/lib/accrue_admin/live/webhook_live.ex"
    @scenario_path "accrue_admin/storybook/_support/admin_catalog_audit_delivery_scenarios.ex"
    @area_story "storybook/areas/audit_delivery.story.exs"
    @page_story "storybook/pages/audit_delivery.story.exs"
    @flow_story "storybook/flows/audit_delivery.story.exs"

    @area_id "area.audit-delivery"
    @event_collection_id "screen.event.collection"
    @event_detail_id "screen.event.detail"
    @event_flow_id "flow.event-investigation"
    @webhook_collection_id "screen.webhook.collection"
    @webhook_detail_id "screen.webhook.detail"
    @webhook_flow_id "flow.webhook-recovery"

    @doc "Returns the event investigation records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [
        area_entry(),
        event_collection_entry(),
        event_detail_entry(),
        event_flow_entry(),
        webhook_collection_entry(),
        webhook_detail_entry(),
        webhook_flow_entry()
      ]
    end

    defp area_entry do
      sections = event_sections() ++ webhook_sections()

      router =
        source_ref("Current repository behavior", @router, "live routes /events and /events/:id")

      nav = source_ref("Current repository behavior", @nav, "items/3: Events destination /events")

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "supporting event/webhook diagnosis job and unknowns"
        )

      %{
        id: @area_id,
        tier: "Area",
        parent_id: nil,
        source_refs: [
          router,
          nav,
          journey,
          source_ref("Current repository behavior", @webhooks_live, "WebhooksLive.render/1"),
          source_ref("Current repository behavior", @webhook_live, "WebhookLive.render/1")
        ],
        route_keys: [],
        nav_keys: ["/events"],
        section_anchors: Enum.map(sections, & &1.id),
        section_records: sections,
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:toolbar-search-filter-sort",
          "group:table-empty-loading-error-pagination",
          "group:detail-header-metadata-actions",
          "group:related-resources-empty"
        ],
        audience:
          "Admin operator investigating recorded billing and delivery evidence; the job priority is not adopter-validated.",
        job:
          "Trace a recorded event to its stored actor, subject, source delivery, and return context without treating a local record as provider confirmation.",
        workflow: [
          "Open Events in the current Admin scope and find the record by supported search or filters",
          "Review the event actor separately from its billing subject and linked delivery",
          "Compare the stored event payload and timestamp with related local records",
          "Return to the source-matching event results; verify live provider status through its owning workflow when required"
        ],
        domain_language: [
          "event",
          "recorded by",
          "billing subject",
          "source webhook",
          "recorded time",
          "payload"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The Admin router exposes event and webhook collections and detail records; event navigation and production renderers expose their distinct local evidence and replay paths.",
            "high for routes and stored rendering",
            [
              router,
              nav,
              source_ref("Current repository behavior", @events_live, "render/1"),
              source_ref("Current repository behavior", @event_live, "render/1"),
              source_ref("Current repository behavior", @webhooks_live, "render/1"),
              source_ref("Current repository behavior", @webhook_live, "render/1")
            ],
            "Static examples do not establish the current host Admin identity, organization authorization, billed-owner identity without a proven billing record, or provider-side delivery outcome."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 treats webhook diagnosis as a separate supporting job and does not establish its frequency or priority.",
            "high for the documented boundary; low for job priority",
            [journey],
            "No adopter interview or attributable support-case sample validates this job's prevalence or preferred answer order."
          )
        ],
        confidence:
          "High for current route, source, and renderer facts; low for job priority; freshness, operator comprehension, and adopter preference are unmeasured.",
        unknowns: [
          "An event actor is the stored actor_type and actor_id; it is not automatically the current Admin or billed owner.",
          "The linked billing subject may identify a record but does not by itself prove the host application's tenant identity.",
          "Local event and webhook records do not prove that a provider received or processed a delivery.",
          "Operator comprehension, adopter preference, and event/webhook job frequency are unmeasured.",
          "Static story output does not measure the 320/321 CSS-pixel viewport boundary."
        ],
        state_matrix: [
          state(
            "catalog",
            true,
            "The Area story links the event collection, detail, source sections, and investigation flow.",
            @nav,
            @area_story
          )
        ],
        story_refs: [@area_story, @page_story, @flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Areas.AuditDelivery.render/1",
        scenario_provider: "AccrueAdmin.Dev.AdminCatalog.AuditDelivery"
      }
    end

    defp event_collection_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/events\", EventsLive, :index)"
        )

      nav = source_ref("Current repository behavior", @nav, "Events destination href /events")
      renderer = source_ref("Current repository behavior", @events_live, "EventsLive.render/1")

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@event_collection_id}"
        )

      %{
        id: @event_collection_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, nav, renderer, scenario],
        route_keys: ["/events"],
        nav_keys: ["/events"],
        section_anchors: [
          "section.audit-delivery.event-ledger",
          "section.audit-delivery.event-filters"
        ],
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:toolbar-search-filter-sort",
          "group:table-empty-loading-error-pagination",
          "group:kpi-chart-table"
        ],
        audience:
          "Admin operator looking for a recorded billing or delivery change; role and job frequency are inferred from the source surface.",
        job:
          "Find the event record that matches a reported change and preserve the distinction between event actor, billing subject, and source delivery.",
        workflow: [
          "Open /events in the current Admin scope",
          "Search or filter by event type, actor, subject, or linked webhook ID",
          "Open the matching record and compare its recorded facts",
          "Return to the same filtered event results"
        ],
        domain_language: [
          "event type",
          "record ID",
          "person ID",
          "event actor",
          "billing subject",
          "source webhook"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "EventsLive renders event summary counts, filters, event rows, actor and subject labels, source webhook links, empty states, and a read-only retry for unavailable summary data.",
            "high",
            [route, nav, renderer],
            "Rendered ledger rows do not establish provider freshness, host authorization, or the billed owner's application identity."
          ),
          evidence(
            "Synthetic demo scenario",
            "The Storybook adapter passes deterministic local assigns to EventsLive.render/1 without mounting the route or submitting filter or retry events.",
            "high for static output",
            [scenario, renderer],
            "Synthetic event rows are not evidence that a real provider delivered or processed an event."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 identifies event and webhook diagnosis as a separate supporting job.",
            "low for job priority",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Unknowns and validation triggers: event/webhook diagnosis"
              )
            ],
            "No adopter evidence establishes the job's frequency or preferred information hierarchy."
          )
        ],
        confidence:
          "High for the route, visible filters, and stored row rendering; low for job priority; provider freshness and operator comprehension remain unknown.",
        unknowns: [
          "The list displays locally recorded evidence and does not indicate provider delivery success.",
          "The current Admin and billed-owner identities are not supplied by the static story.",
          "The source has no numeric list boundary; responsive layout at 320/321 CSS px requires browser evidence."
        ],
        state_matrix: [
          state(
            "browse",
            true,
            "Audit Events opens without search or secondary filters.",
            @events_live,
            @page_story
          ),
          state(
            "default",
            true,
            "The canonical invoice.paid row is rendered with Invoice and subject-type filters through EventsLive.render/1.",
            @events_live,
            @page_story
          ),
          state(
            "loading",
            true,
            "The source-supported loading skeleton is rendered without a query transition.",
            @events_live,
            @page_story
          ),
          state(
            "empty",
            true,
            "A valid but unmatched event-type filter renders the filtered-empty result.",
            @events_live,
            @page_story
          ),
          state(
            "summary_unavailable",
            true,
            "The event summary read is visibly unavailable while the local list remains a separate read.",
            @events_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "A long Unicode and hostile-looking event type is rendered as escaped text.",
            @events_live,
            @page_story
          ),
          state(
            "duplicate_labels",
            true,
            "Distinct event IDs with the same event type remain separate ledger rows.",
            @events_live,
            @page_story
          )
        ],
        state_dimensions: event_collection_dimensions(),
        responsive_boundaries: %{
          widths_css_px: [320, 321],
          evidence: "Static rendering does not measure viewport geometry."
        },
        adversarial_fixtures: %{
          owner_identity: "absent from the static event fixture",
          unicode: "顧客🧾 is added with long-content coverage",
          hostile_text: "<script> is added with long-content coverage",
          long_account_id: "not applicable to an event record",
          duplicate_labels:
            "distinct event IDs sharing a display label are added with state coverage"
        },
        supported_actions: [
          %{
            id: "view_invoice",
            control: "View invoice",
            source: @events_live,
            source_anchor: "subject_cell/5",
            job_step: "inspect the matched billing subject"
          },
          %{
            id: "data_table_filter",
            control: "Events filter toolbar",
            source: @events_live,
            source_anchor: "handle_event/3",
            job_step: "filter event ledger"
          },
          %{
            id: "retry_summary",
            control: "Retry summary",
            source: @events_live,
            source_anchor: "handle_event/3",
            job_step: "retry an unavailable summary read"
          }
        ],
        excluded_events: [],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.EventsLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
      }
    end

    defp event_detail_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/events/:id\", EventLive, :show)"
        )

      renderer = source_ref("Current repository behavior", @event_live, "EventLive.render/1")

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@event_detail_id}"
        )

      %{
        id: @event_detail_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, renderer, scenario],
        route_keys: ["/events/:id"],
        nav_keys: [],
        section_anchors: [
          "section.audit-delivery.event-summary",
          "section.audit-delivery.event-related",
          "section.audit-delivery.event-payload"
        ],
        registry_refs: [
          "group:detail-header-metadata-actions",
          "group:related-resources-empty",
          "group:json-viewer"
        ],
        audience:
          "Admin operator validating one recorded event and its linked local evidence; role is inferred from the Admin route.",
        job:
          "Confirm what the event record says, who the stored actor was, which billing subject it names, and whether a source webhook is linked.",
        workflow: [
          "Open a matching event from the event ledger",
          "Review event type, actor, subject, source webhook, and recorded time",
          "Inspect the stored payload when present",
          "Return to the validated event list destination"
        ],
        domain_language: [
          "event ID",
          "recorded by",
          "subject ID",
          "source webhook",
          "recorded time",
          "payload"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "EventLive renders a read-only summary, related resources, the stored event payload when present, and a retry-read state when the record cannot be loaded.",
            "high",
            [route, renderer],
            "An event payload is stored evidence and does not establish provider freshness or delivery completion."
          ),
          evidence(
            "Synthetic demo scenario",
            "The static adapter supplies an Event record and related links directly to EventLive.render/1.",
            "high for static output",
            [scenario, renderer],
            "It does not mount the LiveView, evaluate host authorization, or submit retry_read."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 leaves webhook diagnosis as a separate supporting job.",
            "low for job priority",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Unknowns and validation triggers: event/webhook diagnosis"
              )
            ],
            "No adopter evidence establishes the supporting job's priority or wording."
          )
        ],
        confidence:
          "High for stored summary and relationship rendering; provider freshness, host authorization, and operator comprehension are unknown.",
        unknowns: [
          "The stored event actor is distinct from the mounted current Admin.",
          "The billed owner cannot be inferred from the event's actor or subject label.",
          "A local event and linked webhook record do not prove provider-side delivery or processing.",
          "The 320/321 CSS-pixel layout and operator comprehension remain unmeasured."
        ],
        state_matrix: [
          state(
            "default",
            true,
            "The canonical invoice.paid record renders its stored facts and matching billing subject; no source webhook is invented.",
            @event_live,
            @page_story
          ),
          state(
            "subject_unavailable",
            true,
            "Known event facts remain visible while no authorized billing destination is offered.",
            @event_live,
            @page_story
          ),
          state(
            "unavailable",
            true,
            "A failed detail read remains unknown and offers the production retry-read control.",
            @event_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "A long Unicode and hostile-looking stored payload remains escaped through EventLive.render/1.",
            @event_live,
            @page_story
          )
        ],
        state_dimensions: event_detail_dimensions(),
        responsive_boundaries: %{
          widths_css_px: [320, 321],
          evidence: "Static rendering does not measure viewport geometry."
        },
        adversarial_fixtures: %{
          owner_identity: "absent from the static event fixture",
          unicode: "顧客🧾 is added with long-content coverage",
          hostile_text: "<script> is added with long-content coverage",
          long_account_id: "not applicable to an event record",
          duplicate_labels: "not applicable to one event detail"
        },
        supported_actions: [
          %{
            id: "view_invoice",
            control: "View invoice",
            source: @event_live,
            source_anchor: "related_items/4 and subject_action_label/1",
            job_step: "inspect the matching billing subject"
          },
          %{
            id: "retry_read",
            control: "Retry read",
            source: @event_live,
            source_anchor: "handle_event/3",
            job_step: "retry unavailable event read"
          }
        ],
        excluded_events: [
          %{
            id: "event_payload_disclosure",
            reason:
              "The event payload is native disclosure markup and is already present in the stored render; it does not submit a LiveView event."
          }
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.EventLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
      }
    end

    defp event_flow_entry do
      story =
        source_ref("Current repository behavior", @flow_story, "event investigation composition")

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "supporting job boundary and unknowns"
        )

      %{
        id: @event_flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [
          story,
          journey,
          source_ref("Current repository behavior", @events_live, "render/1"),
          source_ref("Current repository behavior", @event_live, "render/1")
        ],
        route_keys: [],
        nav_keys: [],
        section_anchors: [],
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:detail-header-metadata-actions",
          "group:related-resources-empty"
        ],
        audience:
          "Admin operator tracing one stored event and returning to the source results; priority is not adopter-validated.",
        job:
          "Trace a reported billing or delivery change from event results to stored details, then resume the same result context.",
        workflow: [
          "Enter from filtered event results",
          "Review the stored event actor, billing subject, and source delivery separately",
          "Inspect local evidence without claiming provider completion",
          "Return to the event results with the same scope and filters"
        ],
        domain_language: [
          "event ledger",
          "stored actor",
          "billing subject",
          "source delivery",
          "return to results"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The Flow story composes the canonical filtered invoice.paid event, Event detail, matching paid invoice, and filtered return without submitting actions.",
            "high for static output",
            [story],
            "A static flow does not submit events, establish host authorization, or verify external provider delivery."
          )
        ],
        confidence:
          "High for the ordered static composition; job priority and operator comprehension remain unmeasured.",
        unknowns: [
          "Provider delivery outcome and freshness are not established by local ledger records.",
          "The current Admin identity and billed owner are unknown in this static flow.",
          "Operator comprehension and adopter preference are unmeasured."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The Flow story composes the production event list and detail renderers without submitting events.",
            @flow_story,
            @flow_story
          )
        ],
        flow_contract: %{
          title: "Event investigation",
          scope:
            "The event list scope and validated return URL are preserved; authorization remains host-owned.",
          actor_roles: %{
            actor: "Admin billing operator (hypothesis)",
            billed_customer: "unknown; not inferred from the event actor",
            billed_owner: "unknown; not inferred from the event subject",
            current_admin: "host-authenticated at mount; absent from static evidence",
            event_actor: "stored actor_type and actor_id on the event record",
            delivery_target: "source webhook endpoint when present; distinct from billed owner"
          },
          evidence:
            "The event row and detail page are static production renderings of local records. They do not prove provider receipt or processing.",
          decisions: [
            "Match the reported event by supported type, actor, subject, or source webhook filters.",
            "Keep stored event actor separate from the current Admin and billed-owner identity.",
            "Treat the payload and linked delivery as local evidence with unknown provider freshness."
          ],
          outcomes:
            "The operator can identify the stored event and linked records, or retain an explicit unknown when the read is unavailable.",
          steps: [
            %{
              id: "event-browse",
              order: 1,
              entry_id: @event_collection_id,
              state: "browse",
              decision: "Open Audit Events from the sidebar."
            },
            %{
              id: "event-entry",
              order: 2,
              entry_id: @event_collection_id,
              state: "default",
              decision: "Find the source-matching event in its results."
            },
            %{
              id: "event-review",
              order: 3,
              entry_id: @event_detail_id,
              state: "default",
              decision:
                "Compare stored actor, billing subject, source webhook, recorded time, and payload."
            },
            %{
              id: "event-billing-subject",
              order: 4,
              entry_id: "screen.invoice.detail",
              state: "success",
              decision:
                "Confirm the paid invoice and amount from the same stored billing subject."
            },
            %{
              id: "event-return",
              order: 5,
              entry_id: @event_collection_id,
              state: "default",
              decision: "Return to the event results in the same source scope."
            }
          ],
          recovery:
            "If the event read is unavailable, retain the unknown state and retry the read; do not infer that delivery or processing failed.",
          return_context: %{
            entry_id: @event_collection_id,
            href: "/pages/audit_delivery?tab=event_collection_default",
            source_href: "/billing/events?view=all&type=invoice.paid&subject_type=Invoice",
            label: "Return to Events"
          }
        },
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.AuditDelivery.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
      }
    end

    defp webhook_collection_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/webhooks\", WebhooksLive, :index)"
        )

      renderer =
        source_ref("Current repository behavior", @webhooks_live, "WebhooksLive.render/1")

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@webhook_collection_id}"
        )

      %{
        id: @webhook_collection_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, renderer, scenario],
        route_keys: ["/webhooks"],
        nav_keys: [],
        section_anchors: [
          "section.audit-delivery.webhook-queue",
          "section.audit-delivery.webhook-filters",
          "section.audit-delivery.webhook-replay-review",
          "section.audit-delivery.webhook-replay-result"
        ],
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:toolbar-search-filter-sort",
          "group:table-empty-loading-error-pagination",
          "group:kpi-chart-table"
        ],
        audience:
          "Admin operator locating a locally recorded processor delivery; job priority and frequency are not adopter-validated.",
        job:
          "Find the delivery record that matches a reported webhook outcome, inspect its stored status and endpoint, and review replay outcomes without claiming provider processing.",
        workflow: [
          "Open Webhooks to see all deliveries in the current Admin scope",
          "Search or filter by delivery status, event type, and test/live mode",
          "Open the matching delivery record and compare its stored endpoint, timestamps, attempts, and payload",
          "Review the exact selected IDs and current eligibility before a replay request",
          "If a queue or follow-up read is uncertain, inspect the current record and history before deciding what to do next",
          "Return to the same delivery filter and owner scope"
        ],
        domain_language: [
          "webhook delivery",
          "processor event ID",
          "endpoint",
          "received time",
          "stored status",
          "replay request",
          "queue acceptance",
          "processing outcome"
        ],
        ownership: webhook_ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "WebhooksLive shows all deliveries by default, places counts in Status options, and supports filtered results, row selection, and reviewed bulk replay.",
            "high for current routes, controls, and stored row rendering",
            [route, renderer],
            "The current Admin identity and owner authorization are decided by the mounted host boundary; queue acceptance does not prove provider receipt or processing."
          ),
          evidence(
            "Synthetic demo scenario",
            "The adapter passes deterministic TestRepo-backed delivery rows to WebhooksLive.render/1 and only renders confirmation/result assigns; it does not submit events or call the queue.",
            "high for static output",
            [scenario, renderer],
            "Synthetic outcomes are illustrative local evidence and cannot prove a live delivery or provider response."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 treats delivery diagnosis and replay as supporting work and does not establish its frequency or priority.",
            "high for the documented boundary; low for job priority",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "supporting delivery diagnosis and unknowns"
              )
            ],
            "No adopter interview or attributable support-case sample validates the preferred order or replay language."
          )
        ],
        confidence:
          "High for current route, filters, and local status/replay rendering; provider freshness, job priority, and operator comprehension remain unknown.",
        unknowns: [
          "WebhookEvent stores no billed-owner or current-Admin identity; organization scope is proven from supported related billing/event records at the mounted query boundary.",
          "The endpoint and processor identify delivery context, not the billed owner or provider receipt.",
          "A queued replay request does not confirm that a provider received or processed a later attempt.",
          "No provider-observation freshness timestamp or 320/321 CSS-pixel layout evidence is produced by static rendering.",
          "Operator comprehension, adopter preference, and job frequency are unmeasured."
        ],
        state_matrix: [
          state(
            "all",
            true,
            "Webhooks opens in Live mode with every delivery status in scope.",
            @webhooks_live,
            @page_story
          ),
          state(
            "browse",
            true,
            "The incident scenario filters to failed or exhausted live deliveries.",
            @webhooks_live,
            @page_story
          ),
          state(
            "default",
            true,
            "The invoice investigation narrows the results to invoice.payment_failed.",
            @webhooks_live,
            @page_story
          ),
          state(
            "loading",
            true,
            "The production DataTable loading skeleton is selected by its test-only loading fixture parameter.",
            @webhooks_live,
            @page_story
          ),
          state(
            "empty",
            true,
            "A supported type filter with no matching rows renders filtered-empty copy.",
            @webhooks_live,
            @page_story
          ),
          state(
            "queue_empty",
            true,
            "A replay-status filter with no matching rows explains that no deliveries need replay.",
            @webhooks_live,
            @page_story
          ),
          state(
            "bulk_review",
            true,
            "A deterministic reviewed selection renders the exact IDs, scope, eligibility, and confirmation controls.",
            @webhooks_live,
            @page_story
          ),
          state(
            "replay_result_unknown",
            true,
            "A result row preserves an unconfirmed dispatch outcome and directs the operator to reread local history.",
            @webhooks_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "Long Unicode and hostile-looking processor IDs/payload values pass through the production renderer as escaped content.",
            @webhooks_live,
            @page_story
          ),
          state(
            "duplicate_labels",
            true,
            "Different internal delivery IDs with one processor-event display label remain separate rows.",
            @webhooks_live,
            @page_story
          )
        ],
        state_dimensions: webhook_collection_dimensions(),
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: webhook_adversarial_fixtures(),
        supported_actions: [
          %{
            id: "data_table_filter",
            control:
              "Search and submit the source-supported status, event type, and live-mode filters",
            source: @webhooks_live,
            source_anchor: "handle_event/3 and webhook_filter_fields/3",
            job_step: "narrow the delivery ledger"
          },
          %{
            id: "webhook_detail_link",
            control:
              "Open one delivery by its stable internal ID while preserving supported return context",
            source: @webhooks_live,
            source_anchor: "webhook_link/4",
            job_step: "inspect a matching delivery"
          },
          %{
            id: "select_delivery_rows",
            control: "Select specific visible delivery IDs for a reviewed bulk action",
            source: "accrue_admin/lib/accrue_admin/components/data_table.ex",
            source_anchor: "selectable row and bulk-action dispatch",
            job_step: "choose the exact candidate deliveries"
          },
          %{
            id: "open_bulk_replay_review",
            control:
              "Review selected IDs, active scope, and current eligibility before confirmation",
            source: @webhooks_live,
            source_anchor: "handle_info/2 data_table_bulk_action and review_bulk_selection/2",
            job_step: "review current replay eligibility"
          },
          %{
            id: "confirm_retry_selected",
            control: "Request replay after exact selection review and fresh host step-up",
            source: @webhooks_live,
            source_anchor: "handle_event/3, StepUp.require_fresh/3, execute_bulk_replay/3",
            job_step: "request a scoped replay"
          },
          %{
            id: "cancel_bulk_replay",
            control: "Dismiss review without queuing or recording completion",
            source: @webhooks_live,
            source_anchor: "handle_event/3 cancel_bulk_replay",
            job_step: "cancel the reviewed request"
          },
          %{
            id: "step_up_submit",
            control: "Submit a host-provided step-up challenge when present",
            source: @webhooks_live,
            source_anchor: "handle_event/3 step_up_submit",
            job_step: "complete the host identity check"
          }
        ],
        excluded_events: [
          %{
            id: "data_table_internal_selection_dispatch",
            reason:
              "The shared DataTable sends the selection event to the parent LiveView; it is not a browser-owned phx event."
          },
          %{
            id: "provider_delivery_confirmation",
            reason:
              "No control or local queue result can establish that a provider received or processed the delivery."
          }
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.WebhooksLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
      }
    end

    defp webhook_detail_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/webhooks/:id\", WebhookLive, :show)"
        )

      renderer = source_ref("Current repository behavior", @webhook_live, "WebhookLive.render/1")

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@webhook_detail_id}"
        )

      %{
        id: @webhook_detail_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, renderer, scenario],
        route_keys: ["/webhooks/:id"],
        nav_keys: [],
        section_anchors: [
          "section.audit-delivery.webhook-record",
          "section.audit-delivery.webhook-activity",
          "section.audit-delivery.webhook-payload",
          "section.audit-delivery.webhook-replay-review",
          "section.audit-delivery.webhook-replay-result"
        ],
        registry_refs: [
          "group:detail-header-metadata-actions",
          "group:related-resources-empty",
          "group:json-viewer",
          "group:timeline"
        ],
        audience:
          "Admin operator checking one stored processor delivery and its replay eligibility; audience and job priority are inferred from the source surface.",
        job:
          "Inspect one delivery's stored endpoint, status, payload, attempt history, linked events, and replay eligibility while keeping any uncertain outcome explicit.",
        workflow: [
          "Open a delivery from the list using its stable internal ID",
          "Compare event type, endpoint, received/processed timestamps, mode, and recorded failure evidence",
          "Read Webhook activity and inspect the stored payload when the event contents matter",
          "If replay remains supported, review the target and scope, then confirm only through the host's fresh step-up check",
          "If the follow-up read is unavailable or ownership is ambiguous, preserve the unknown and retry the read",
          "Return to the validated list destination"
        ],
        domain_language: [
          "processor event ID",
          "stored delivery status",
          "endpoint",
          "attempt history",
          "derived billing event",
          "replay eligibility",
          "queue acceptance",
          "unknown processing outcome"
        ],
        ownership: webhook_ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "WebhookLive shows the delivery summary, activity timeline, stored payload and replay eligibility. It handles unavailable reads and ambiguous ownership explicitly.",
            "high for current renderer and handler behavior",
            [route, renderer],
            "The stored endpoint, attempt history, and payload do not establish billed ownership unless a supported query proves it, nor do they prove provider processing or freshness."
          ),
          evidence(
            "Synthetic demo scenario",
            "Scenario assigns render existing production templates directly and never invoke mount/3, replay handlers, step-up verification, or external providers.",
            "high for static output",
            [scenario, renderer],
            "The fixture cannot establish current Admin authorization, provider outcome, or a live queue transition."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 documents webhook delivery as a supporting investigation job with unresolved frequency and preferred ordering.",
            "high for the documented limit; low for job priority",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "supporting delivery diagnosis and unknowns"
              )
            ],
            "No adopter evidence validates the replay information hierarchy."
          )
        ],
        confidence:
          "High for stored detail and replay-control rendering; low for live provider outcome, owner identity without a proven related record, and operator comprehension.",
        unknowns: [
          "The delivery schema has no billed-owner or current-Admin field; the current Admin identity is host-owned and absent from static assignments.",
          "A processor endpoint is a delivery target, not a billing owner or proof of provider receipt.",
          "Queue acceptance does not confirm later processing; an unavailable follow-up read leaves the current outcome unknown.",
          "The stored status has no provider-observation freshness timestamp.",
          "Static rendering does not measure the 320/321 CSS-pixel boundary or operator comprehension."
        ],
        state_matrix: [
          state(
            "default",
            true,
            "A replayable dead delivery is rendered with stored status, endpoint, payload, and related local event link.",
            @webhook_live,
            @page_story
          ),
          state(
            "replay_confirmation",
            true,
            "The source-supported review drawer renders the scoped target and exact confirm/cancel controls without submitting them.",
            @webhook_live,
            @page_story
          ),
          state(
            "replay_verification",
            true,
            "An expired verification opens the identity challenge before an eligible replay is queued.",
            @webhook_live,
            @page_story
          ),
          state(
            "replay_queued",
            true,
            "An accepted replay leaves the delivery queued. The next attempt is visible in Webhook activity.",
            @webhook_live,
            @page_story
          ),
          state(
            "non_replayable",
            true,
            "A succeeded delivery shows source-owned blocked copy and omits the replay action.",
            @webhook_live,
            @page_story
          ),
          state(
            "unavailable",
            true,
            "A failed detail read renders unknown status/ownership and the production retry-read control.",
            @webhook_live,
            @page_story
          ),
          state(
            "ambiguous",
            true,
            "An unresolved owner proof renders blocked replay copy and no replay action.",
            @webhook_live,
            @page_story
          ),
          state(
            "activity_empty",
            true,
            "Webhook activity shows an empty state when the delivery has no attempts or linked events.",
            @webhook_live,
            @page_story
          ),
          state(
            "raw_payload",
            true,
            "The stored payload opens through the existing production JsonViewer component.",
            @webhook_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "Long Unicode and hostile-looking IDs/payload values use the production detail renderer.",
            @webhook_live,
            @page_story
          )
        ],
        state_dimensions: webhook_detail_dimensions(),
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: webhook_adversarial_fixtures(),
        supported_actions: [
          %{
            id: "retry_read",
            control: "Retry an unavailable detail read",
            source: @webhook_live,
            source_anchor: "handle_event/3 retry_read",
            job_step: "recover stored evidence"
          },
          %{
            id: "prepare_replay",
            control: "Open replay review only when the stored status is replayable",
            source: @webhook_live,
            source_anchor: "handle_event/3 prepare_replay and replay_state_for/1",
            job_step: "review replay intent"
          },
          %{
            id: "cancel_replay",
            control: "Close replay review without a queue request",
            source: @webhook_live,
            source_anchor: "handle_event/3 cancel_replay",
            job_step: "cancel replay review"
          },
          %{
            id: "confirm_replay",
            control: "Request a scoped replay after fresh host step-up",
            source: @webhook_live,
            source_anchor: "handle_event/3 confirm_replay and execute_replay/2",
            job_step: "request one replay"
          },
          %{
            id: "load_raw_json",
            control: "Reveal the locally stored processor event payload",
            source: @webhook_live,
            source_anchor: "handle_event/3 load_raw_json",
            job_step: "inspect stored payload"
          },
          %{
            id: "step_up_submit",
            control: "Submit a host-provided step-up challenge when present",
            source: @webhook_live,
            source_anchor: "handle_event/3 step_up_submit",
            job_step: "complete the host identity check"
          },
          %{
            id: "step_up_escape",
            control: "Dismiss a pending challenge with Escape",
            source: @webhook_live,
            source_anchor: "phx-window-keydown and handle_event/3",
            job_step: "leave replay review"
          },
          %{
            id: "step_up_dismiss",
            control: "Dismiss a pending challenge when offered",
            source: @webhook_live,
            source_anchor: "handle_event/3 step_up_dismiss",
            job_step: "leave replay review"
          }
        ],
        excluded_events: [
          %{
            id: "preserve_disclosure_hook",
            reason:
              "The JavaScript hook preserves disclosure state and performs no server action."
          },
          %{
            id: "provider_delivery_confirmation",
            reason:
              "There is no source-backed control that can prove provider receipt or processing from this local record."
          }
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.WebhookLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
      }
    end

    defp webhook_flow_entry do
      story =
        source_ref("Current repository behavior", @flow_story, "webhook recovery composition")

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "supporting delivery diagnosis and unknowns"
        )

      %{
        id: @webhook_flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [
          story,
          journey,
          source_ref("Current repository behavior", @webhooks_live, "render/1"),
          source_ref("Current repository behavior", @webhook_live, "render/1")
        ],
        route_keys: [],
        nav_keys: [],
        section_anchors: [],
        registry_refs: [
          "group:toolbar-search-filter-sort",
          "group:table-empty-loading-error-pagination",
          "group:detail-header-metadata-actions",
          "group:json-viewer",
          "group:timeline"
        ],
        audience:
          "Admin operator reviewing a local delivery record and a possible replay; the job's priority is not adopter-validated.",
        job:
          "Trace one webhook from its results through the stored delivery and replay review, retain any unknown outcome, and return to the same results scope.",
        workflow: [
          "Open the failed invoice payment delivery from the results",
          "Verify target delivery identity and current scope",
          "Review the stored payload and local attempt evidence",
          "Request replay only after the current source permits it and host step-up succeeds",
          "Reread local status/history when the queue or follow-up read is uncertain",
          "Return to the same delivery results"
        ],
        domain_language: [
          "Failed or retries exhausted",
          "stored delivery",
          "endpoint",
          "attempt history",
          "queue acceptance",
          "processing outcome",
          "same result scope"
        ],
        ownership: webhook_ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The flow composes WebhooksLive and WebhookLive production renderers and shows explicit review, unavailable, and return states.",
            "high for static rendering",
            [story],
            "No story dispatches an event, invokes step-up, sends a queue job, or proves provider delivery."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Delivery recovery remains a supporting journey with unresolved adopter priority.",
            "low for priority",
            [journey],
            "No operator or adopter evidence validates the journey order."
          )
        ],
        confidence:
          "High for source-backed screens and replay guardrails; provider outcome, job priority, and operator comprehension remain unknown.",
        unknowns: [
          "Current Admin identity and owner-scope enforcement remain host-owned.",
          "A queued replay and stored local status do not prove provider receipt or processing.",
          "Operator comprehension and adopter preference are unmeasured."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The Flow story composes collection and detail states, then links back to the delivery queue tab.",
            @flow_story,
            @flow_story
          )
        ],
        flow_contract: %{
          title: "Webhook delivery recovery",
          scope:
            "The source delivery row and validated return destination stay inside the current owner scope; host authorization remains mounted-route owned.",
          actor_roles: %{
            actor: "Admin billing operator (hypothesis)",
            billed_customer: "unknown unless a related billing record is independently resolved",
            billed_owner: "not stored on WebhookEvent and not inferred from endpoint",
            current_admin: "host-authenticated at mount; absent from static evidence",
            event_actor: "processor webhook delivery record; distinct from the current Admin",
            delivery_target: "stored processor endpoint; not a billed owner or provider receipt"
          },
          evidence:
            "Collection and detail are static production renderings of local rows. A queue request is not proof of provider receipt or processing.",
          decisions: [
            "Match the processor event ID and internal delivery ID before opening detail.",
            "Keep endpoint, current Admin, event actor, and billed owner as separate roles.",
            "Confirm only while source-owned status and current scope allow it and fresh host step-up succeeds.",
            "Treat queue acceptance and missing follow-up reads as different from confirmed processing."
          ],
          outcomes:
            "Replay may be blocked, accepted for queueing, or remain unknown after a read/dispatch uncertainty; none of those states alone establishes provider processing.",
          steps: [
            %{
              id: "webhook-open",
              order: 1,
              entry_id: @webhook_collection_id,
              state: "all",
              decision:
                "Open Webhooks in Live mode and see routine deliveries around the incident."
            },
            %{
              id: "webhook-browse",
              order: 2,
              entry_id: @webhook_collection_id,
              state: "browse",
              decision: "Narrow Webhooks to failed or exhausted live deliveries."
            },
            %{
              id: "webhook-entry",
              order: 3,
              entry_id: @webhook_collection_id,
              state: "default",
              decision: "Find the exact failed/dead delivery in the current result scope."
            },
            %{
              id: "webhook-review",
              order: 4,
              entry_id: @webhook_detail_id,
              state: "default",
              decision:
                "Match the processor event ID to the local delivery ID, then inspect its stored status, endpoint, and history."
            },
            %{
              id: "webhook-confirmation",
              order: 5,
              entry_id: @webhook_detail_id,
              state: "replay_confirmation",
              decision: "Check the exact delivery and endpoint, then confirm the replay."
            },
            %{
              id: "webhook-verification",
              order: 6,
              entry_id: @webhook_detail_id,
              state: "replay_verification",
              decision:
                "Verify the engineer’s identity before requesting another delivery attempt."
            },
            %{
              id: "webhook-outcome",
              order: 7,
              entry_id: @webhook_detail_id,
              state: "replay_queued",
              decision:
                "Check the same delivery’s activity for the queued replay before taking another action."
            },
            %{
              id: "webhook-return",
              order: 8,
              entry_id: @webhook_collection_id,
              state: "default",
              decision: "Return to the same delivery filters and scope."
            }
          ],
          recovery:
            "Do not repeat an uncertain replay request without first rereading the current scoped row and history; queue acceptance never confirms processing.",
          return_context: %{
            entry_id: @webhook_collection_id,
            href: "/pages/audit_delivery?tab=webhook_collection_default",
            source_href: "/billing/webhooks?status=failed,dead&type=invoice.payment_failed",
            label: "Return to the filtered deliveries in the same scope"
          }
        },
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.AuditDelivery.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
      }
    end

    defp webhook_sections do
      [
        webhook_section(
          "section.audit-delivery.webhook-queue",
          "webhook-queue",
          "Delivery queue",
          "Find recorded deliveries by processor event, status, and test/live mode.",
          @webhooks_live,
          "render/1: summary strip, queue lens, and DataTable"
        ),
        webhook_section(
          "section.audit-delivery.webhook-filters",
          "webhook-filters",
          "Delivery search and filters",
          "Narrow the ledger by delivery status, event type, or livemode without collapsing a local result into provider proof.",
          @webhooks_live,
          "webhook_filter_fields/1 and handle_event/3"
        ),
        webhook_section(
          "section.audit-delivery.webhook-record",
          "webhook-record",
          "Delivery record",
          "Compare the stored processor event ID, endpoint, status, timestamps, mode, and failure evidence.",
          @webhook_live,
          "page_header/1 and render/1"
        ),
        webhook_section(
          "section.audit-delivery.webhook-activity",
          "webhook-activity",
          "Webhook activity",
          "Review dispatch attempts and linked audit events in the compact timeline, newest first.",
          @webhook_live,
          "activity_items/4 and render/1"
        ),
        webhook_section(
          "section.audit-delivery.webhook-payload",
          "webhook-payload",
          "Stored raw payload",
          "Inspect the processor event body saved locally without treating that payload as provider-side confirmation.",
          @webhook_live,
          "payload_for/1, load_raw_json handler, JsonViewer"
        ),
        webhook_section(
          "section.audit-delivery.webhook-replay-review",
          "webhook-replay-review",
          "Replay eligibility and confirmation",
          "Review the exact target and scope; replay is available only for source-supported failed/dead states and requires current host step-up.",
          @webhook_live,
          "replayable?/1, prepare_replay/3, confirm_replay/3"
        ),
        webhook_section(
          "section.audit-delivery.webhook-replay-result",
          "webhook-replay-result",
          "Replay result and recovery",
          "Distinguish a queue request from confirmed processing and retain an unknown result when dispatch or reread cannot be classified.",
          @webhook_live,
          "push_replay_outcome/2 and refresh_webhook_after_replay/2"
        )
      ]
    end

    defp webhook_section(id, anchor, label, job, source_path, source_anchor) do
      source = source_ref("Current repository behavior", source_path, source_anchor)

      %{
        id: id,
        anchor: anchor,
        parent_id: @area_id,
        tier: "Section",
        label: label,
        job: job,
        source_ref: source,
        source_anchor: source_anchor,
        source_refs: [source],
        audience:
          "Admin operator inspecting local delivery evidence; the role and job priority are inferred.",
        workflow: [
          "Open the source-backed delivery screen",
          "Compare the exact stored identifier and current scope",
          "Preserve unknown provider and owner facts"
        ],
        domain_language: [
          "delivery",
          "processor event ID",
          "endpoint",
          "attempt history",
          "replay request",
          "processing outcome"
        ],
        ownership: webhook_ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            job,
            "high for the source locator and renderer contract",
            [source],
            "Local delivery data does not prove provider receipt or processing; host authorization is not established by static output."
          )
        ],
        confidence:
          "High for current source location and rendering behavior; provider freshness and operator comprehension remain unknown.",
        unknowns: [
          "Provider processing and owner identity are not inferred from endpoint or local status."
        ],
        registry_refs: ["group:detail-header-metadata-actions"],
        story_refs: [@area_story, @page_story],
        audit_refs: [@audit_path]
      }
    end

    defp webhook_ownership do
      %{
        billed_customer:
          "unknown unless a supported billing record is independently resolved from the payload",
        billed_owner: "not stored on WebhookEvent and not inferred from processor endpoint",
        current_admin: "host-authenticated Admin at mount; not supplied by static Storybook data",
        event_actor:
          "processor delivery record and stored actor linkage; distinct from the current Admin"
      }
    end

    defp webhook_collection_dimensions do
      %{
        "loading" => "loading",
        "empty" => "empty",
        "permission_disabled" =>
          "Not applicable: mounted host authentication and owner-scope checks decide route access before render/1.",
        "failure" =>
          "Not applicable to direct static render: the DataTable/query boundary owns live read failures; no collection failure assign exists.",
        "success" => "default",
        "unknown_stale_evidence" =>
          "replay_result_unknown: dispatch or follow-up uncertainty remains unknown; stored status is not a provider freshness signal.",
        "boundary" =>
          "Not applicable: no numeric domain threshold exists; 320/321 CSS px is recorded for browser viewport evidence.",
        "long_content" => "long_content",
        "duplicate_display_labels" => "duplicate_labels",
        "responsive" =>
          "Not measurable in static HTML: adjacent 320/321 CSS-pixel layout requires browser viewport evidence."
      }
    end

    defp webhook_detail_dimensions do
      %{
        "loading" =>
          "Not applicable: mount resolves a selected record before render/1 and the detail renderer has no loading assign.",
        "empty" =>
          "Not applicable: missing or out-of-scope records redirect instead of rendering an empty detail.",
        "permission_disabled" =>
          "Not applicable: mounted host authentication and owner-scope proof decide access before render/1.",
        "failure" => "unavailable",
        "success" =>
          "default, replay_confirmation, replay_verification, replay_queued, non_replayable, activity_empty, and raw_payload",
        "unknown_stale_evidence" =>
          "unavailable and ambiguous: current status/owner proof remains unknown and no provider freshness timestamp exists.",
        "boundary" =>
          "Not applicable: no numeric domain boundary exists; 320/321 CSS px remains a browser viewport check.",
        "long_content" => "long_content",
        "duplicate_display_labels" =>
          "Not applicable: stable internal ID selects one detail; duplicate display labels are represented in the collection.",
        "responsive" =>
          "Not measurable in static HTML: adjacent 320/321 CSS-pixel layout requires browser viewport evidence."
      }
    end

    defp webhook_adversarial_fixtures do
      %{
        owner_identity:
          "not stored on WebhookEvent; a supported payload-related billing record must independently prove owner scope; current Admin remains absent from static data",
        unicode: "Unicode and literal HTML are covered by the WebhookLive payload test.",
        hostile_text:
          "The WebhookLive payload test checks that literal <script> text remains escaped.",
        long_processor_event_id:
          "Full-length Stripe event IDs wrap in the narrow collection card and detail summary.",
        duplicate_labels:
          "Two endpoint deliveries share an event ID and retain distinct delivery IDs.",
        replay_outcome:
          "unknown dispatch result and unavailable follow-up read stay explicit; no synthetic success is presented as provider delivery",
        empty_groups:
          "empty activity and related-event groups have source-backed copy or are omitted only where the renderer does not expose that group",
        css_boundary:
          "320/321 CSS px are recorded for visual browser evidence; this static story does not claim measured layout"
      }
    end

    defp responsive_boundaries do
      %{
        widths_css_px: [320, 321],
        evidence:
          "Static rendering cannot measure viewport geometry; the adjacent widths remain a browser visual-check boundary."
      }
    end

    defp event_sections do
      [
        section(
          "section.audit-delivery.event-ledger",
          "event-ledger",
          "Event ledger",
          "Find a recorded event and compare its type, subject, actor, timestamp, and source webhook.",
          @events_live,
          "render/1: stat strip and DataTable"
        ),
        section(
          "section.audit-delivery.event-filters",
          "event-filters",
          "Event search and filters",
          "Narrow the ledger by event type, actor type, subject type, text, or linked webhook ID.",
          @events_live,
          "event_filter_fields/0 and handle_event/3"
        ),
        section(
          "section.audit-delivery.event-record",
          "event-record",
          "Event record",
          "Review the stored event facts and preserve its recorded actor and billing subject as separate identities.",
          @event_live,
          "summary_rows/2"
        ),
        section(
          "section.audit-delivery.event-payload",
          "event-payload",
          "Stored event payload",
          "Inspect the locally stored event payload when present without treating it as provider delivery proof.",
          @event_live,
          "raw_payload/1 and render/1"
        ),
        section(
          "section.audit-delivery.event-related",
          "event-related",
          "Related local records",
          "Follow a source webhook or supported billing subject only when the query owner verifies a scoped destination.",
          @event_live,
          "related_items/3 and render/1"
        )
      ]
    end

    defp section(id, anchor, label, job, source_path, source_anchor) do
      source = source_ref("Current repository behavior", source_path, source_anchor)

      %{
        id: id,
        anchor: anchor,
        parent_id: @area_id,
        tier: "Section",
        label: label,
        job: job,
        source_ref: source,
        source_anchor: source_anchor,
        source_refs: [source],
        audience:
          "Admin operator reviewing the local event ledger; role and priority are inferred.",
        workflow: [
          "Open the event record",
          "Compare source-owned fields",
          "Preserve unknown provider and owner facts"
        ],
        domain_language: ["event", "actor", "billing subject", "source webhook", "stored payload"],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            job,
            "high for rendered source behavior",
            [source],
            "This section does not establish live provider outcome or host authorization."
          )
        ],
        confidence:
          "High for its source locator and current rendering; audience comprehension remains unmeasured.",
        unknowns: ["Provider delivery freshness and operator comprehension are unmeasured."],
        registry_refs: ["group:detail-header-metadata-actions"],
        story_refs: [@area_story, @page_story],
        audit_refs: [@audit_path]
      }
    end

    defp ownership do
      %{
        billed_customer: "not established by event actor fields",
        billed_owner: "unknown unless a supported billing subject is independently resolved",
        current_admin: "host-authenticated Admin at mount; not supplied by static Storybook data",
        event_actor: "stored event actor_type and actor_id; distinct from the current Admin"
      }
    end

    defp event_collection_dimensions do
      %{
        "loading" => "loading",
        "empty" => "empty",
        "permission_disabled" =>
          "Not applicable: authentication and owner-scope authorization are enforced by the mounted host route, not EventsLive.render/1.",
        "failure" => "summary_unavailable",
        "missing_evidence" =>
          "Not applicable: billing-subject evidence is resolved on Event detail, not the collection summary.",
        "success" => "default",
        "unknown_stale_evidence" =>
          "default: event inserted_at is the local record time, not a provider freshness signal.",
        "boundary" =>
          "Not applicable: the screen defines no numeric domain boundary; 320/321 CSS px is recorded for browser viewport evidence.",
        "long_content" => "long_content",
        "duplicate_display_labels" => "duplicate_labels",
        "responsive" =>
          "Not measurable in static HTML: adjacent 320/321 CSS-pixel layout requires browser viewport evidence."
      }
    end

    defp event_detail_dimensions do
      %{
        "loading" =>
          "Not applicable: EventLive.mount/3 resolves the record before render/1; there is no detail loading assign.",
        "empty" =>
          "Not applicable: a missing or out-of-scope record redirects instead of rendering an empty detail.",
        "permission_disabled" =>
          "Not applicable: mounted host authentication and owner-scope authorization decide access before render/1.",
        "failure" => "unavailable",
        "missing_evidence" => "subject_unavailable",
        "success" => "default",
        "unknown_stale_evidence" =>
          "unavailable: the renderer explicitly leaves current event evidence unknown when a read fails; event timestamps do not prove freshness.",
        "boundary" =>
          "Not applicable: no numeric domain threshold exists; 320/321 CSS px remains a browser viewport check.",
        "long_content" => "long_content",
        "duplicate_display_labels" =>
          "Not applicable: one detail is selected by stable record ID; duplicate labels are a collection concern.",
        "responsive" =>
          "Not measurable in static HTML: adjacent 320/321 CSS-pixel layout requires browser viewport evidence."
      }
    end

    defp source_ref(type, path, locator), do: %{type: type, path: path, locator: locator}

    defp evidence(type, claim, confidence, source_refs, limit) do
      %{type: type, claim: claim, confidence: confidence, source_refs: source_refs, limit: limit}
    end

    defp state(name, applicable, reason, source, story) do
      %{name: name, applicable: applicable, reason: reason, source: source, story: story}
    end
  end
end
