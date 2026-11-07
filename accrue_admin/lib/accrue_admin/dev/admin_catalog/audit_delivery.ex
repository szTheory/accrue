if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.AuditDelivery do
    @moduledoc false

    @audit_path ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
    @phase_255 ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"
    @router "accrue_admin/lib/accrue_admin/router.ex"
    @nav "accrue_admin/lib/accrue_admin/nav.ex"
    @events_live "accrue_admin/lib/accrue_admin/live/events_live.ex"
    @event_live "accrue_admin/lib/accrue_admin/live/event_live.ex"
    @scenario_path "accrue_admin/storybook/_support/admin_catalog_audit_delivery_scenarios.ex"
    @area_story "storybook/areas/audit_delivery.story.exs"
    @page_story "storybook/pages/audit_delivery.story.exs"
    @flow_story "storybook/flows/audit_delivery.story.exs"

    @area_id "area.audit-delivery"
    @event_collection_id "screen.event.collection"
    @event_detail_id "screen.event.detail"
    @event_flow_id "flow.event-investigation"

    @doc "Returns the event investigation records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [area_entry(), event_collection_entry(), event_detail_entry(), event_flow_entry()]
    end

    defp area_entry do
      sections = event_sections()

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
        source_refs: [router, nav, journey],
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
            "The Admin route and navigation expose the event collection and detail renderers; detail links are resolved through source-owned query modules.",
            "high for routes and stored rendering",
            [
              router,
              nav,
              source_ref("Current repository behavior", @events_live, "render/1"),
              source_ref("Current repository behavior", @event_live, "render/1")
            ],
            "Static examples do not establish the current host Admin identity, organization authorization, or provider-side delivery outcome."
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
            "default",
            true,
            "A deterministic event row is rendered through EventsLive.render/1.",
            @events_live,
            @page_story
          )
        ],
        state_dimensions:
          incomplete_dimensions(
            "This first vertical slice records the source-backed contract; the following state task adds applicable event edge states."
          ),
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
            "A deterministic event with a source webhook link is rendered through EventLive.render/1.",
            @event_live,
            @page_story
          )
        ],
        state_dimensions:
          incomplete_dimensions(
            "This first vertical slice records the source-backed contract; the following state task adds applicable event edge states."
          ),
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
            "The flow composes the production event collection and detail renderers in a static ordered story.",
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
          scope:
            "The event list scope and validated return URL are preserved; authorization remains host-owned.",
          actor_roles: %{
            actor: "Admin billing operator (hypothesis)",
            billed_customer: "unknown; not inferred from the event actor",
            billed_owner: "unknown; not inferred from the event subject",
            current_admin: "host-authenticated at mount; absent from static evidence",
            event_actor: "stored actor_type and actor_id on the event record"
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
              id: "event-entry",
              order: 1,
              entry_id: @event_collection_id,
              state: "default",
              decision: "Find the source-matching event in its results."
            },
            %{
              id: "event-review",
              order: 2,
              entry_id: @event_detail_id,
              state: "default",
              decision:
                "Compare stored actor, billing subject, source webhook, recorded time, and payload."
            },
            %{
              id: "event-return",
              order: 3,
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
            source_href: "/billing/events?view=all&type=admin.audit.delivery_observed",
            label: "Return to event results in the same scope"
          }
        },
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.AuditDelivery.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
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

    defp incomplete_dimensions(reason) do
      %{
        "loading" =>
          "The DataTable source supports a loading fixture; state rendering is completed in the next task. #{reason}",
        "empty" =>
          "Empty ledger and filtered-empty states are source-supported and completed in the next task. #{reason}",
        "permission_disabled" =>
          "Not applicable to static rendering: mounted host authentication and organization scope decide route access. #{reason}",
        "failure" =>
          "The summary read has an unavailable state; full state rendering is completed in the next task. #{reason}",
        "success" => "default",
        "unknown_stale_evidence" =>
          "Not applicable to event-ledger freshness: stored event time is not provider observation time. #{reason}",
        "boundary" =>
          "No numeric domain threshold is owned by this screen; the CSS viewport boundary is recorded separately. #{reason}",
        "long_content" =>
          "Long Unicode and hostile-looking content states are completed in the next task. #{reason}",
        "duplicate_display_labels" =>
          "Duplicate event labels with distinct record IDs are completed in the next task. #{reason}",
        "responsive" =>
          "320/321 CSS px boundaries are recorded; static rendering does not measure layout. #{reason}"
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
