if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.ActivityDevelopment do
    @moduledoc false

    @audit_path ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
    @phase_255 ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"
    @router "accrue_admin/lib/accrue_admin/router.ex"
    @nav "accrue_admin/lib/accrue_admin/nav.ex"
    @dashboard_live "accrue_admin/lib/accrue_admin/live/dashboard_live.ex"
    @clock_live "accrue_admin/lib/accrue_admin/dev/clock_live.ex"
    @toolbar "accrue_admin/lib/accrue_admin/components/dev_toolbar.ex"
    @page_story "storybook/pages/activity_development.story.exs"
    @area_story "storybook/areas/activity_development.story.exs"
    @flow_story "storybook/flows/activity_development.story.exs"
    @scenario "accrue_admin/storybook/_support/admin_catalog_activity_development_scenarios.ex"
    @area_id "area.activity-development"
    @dashboard_id "screen.activity-development.dashboard"
    @clock_id "screen.development.clock"
    @flow_id "flow.activity-development-review"

    @doc "Returns Recent Activity and its first development-tool source as an AdminCatalog fragment."
    def catalog_entries do
      [area_entry(), dashboard_entry(), clock_entry(), review_flow_entry()]
    end

    defp area_entry do
      sections = sections()

      %{
        id: @area_id,
        tier: "Area",
        parent_id: nil,
        source_refs: [
          source_ref(
            "Current repository behavior",
            @router,
            "Admin live_session root and dev-only routes"
          ),
          source_ref("Current repository behavior", @nav, "Recent activity navigation item"),
          source_ref(
            "Phase 255 journey evidence",
            @phase_255,
            "C15-C17: developer/evaluator evidence and unknowns"
          )
        ],
        route_keys: [],
        nav_keys: ["/"],
        section_anchors: Enum.map(sections, & &1.anchor),
        section_records: sections,
        source_dispositions: [],
        registry_refs: ["timeline/threaded", "group:page-header-actions-breadcrumbs"],
        audience:
          "Admin billing operator and Phoenix app developer; job prevalence is not adopter-validated",
        job:
          "Review recent billing activity, then inspect a deterministic development tool when local integration evidence is needed.",
        workflow: [
          "Open Recent activity in the current owner scope",
          "Review a recorded event and open its source-backed detail when needed",
          "For local development, choose a dev-only tool and inspect its deterministic output",
          "Return to Recent activity or the originating host route without implying a provider action"
        ],
        domain_language: [
          "Recent activity",
          "billing event",
          "owner scope",
          "Fake processor",
          "development tool"
        ],
        ownership: ownership("activity and development area"),
        evidence: [
          evidence(
            "Current repository behavior",
            "The navigation exposes Recent activity at the Admin root; dev tools are separate dev-only routes and toolbar links.",
            "high for current source behavior",
            [
              source_ref("Current repository behavior", @nav, "Recent activity item and href"),
              source_ref("Current repository behavior", @router, "root and dev-only live routes")
            ],
            "Route and navigation source do not establish operator use, host authorization, or provider freshness."
          ),
          evidence(
            "Phase 255 journey evidence",
            "The developer/evaluator map distinguishes local test proof from real processor confirmation and records setup friction as unknown.",
            "high for documented direction; adopter behavior remains unknown",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "C15-C17 and Developer/evaluator journey"
              )
            ],
            "The mapped path is not evidence that an adopter completed it or that this is a common workflow."
          )
        ],
        confidence:
          "High for source routes and current renderer composition; job frequency, operator comprehension, and adopter preference are unmeasured.",
        unknowns: [
          "The mounted host resolves the current Admin identity and owner authorization; static stories supply no authority.",
          "Event rows are local records and do not establish current processor status or freshness.",
          "Developer setup friction and development-tool usage frequency are not supported by adopter evidence.",
          "320/321 CSS-pixel adjacency, browser focus behavior, and operator comprehension require separate evidence."
        ],
        state_matrix: [
          state(
            "catalog",
            true,
            "The Area story links the activity screen, clock screen, source sections, and review flow.",
            @nav,
            @area_story
          )
        ],
        story_refs: [@area_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Areas.ActivityDevelopment.render/1",
        scenario_provider: "AccrueAdmin.Dev.AdminCatalog.ActivityDevelopment"
      }
    end

    defp dashboard_entry do
      route =
        source_ref("Current repository behavior", @router, "live(\"/\", DashboardLive, :index)")

      renderer =
        source_ref(
          "Current repository behavior",
          @dashboard_live,
          "DashboardLive.render/1 and Recent billing activity section"
        )

      section_ids = ["section.activity-development.dashboard.recent-activity"]

      screen_entry(
        @dashboard_id,
        "Recent activity",
        "Review the latest local billing events in the active owner scope and open an event for detail.",
        route,
        [
          renderer,
          source_ref("Current repository behavior", @nav, "Nav.items/3 Recent activity href"),
          source_ref(
            "Current repository behavior",
            @phase_255,
            "C20 and Admin questioned-charge investigation step 3"
          )
        ],
        ["/"],
        ["/"],
        section_ids,
        ["timeline/threaded", "group:page-header-actions-breadcrumbs"],
        "AccrueAdmin.Live.DashboardLive.render/1",
        [
          state(
            "success",
            true,
            "The production Timeline renders the supplied local event rows.",
            @dashboard_live,
            @page_story
          )
        ],
        [
          %{
            id: "control.activity-development.dashboard.view-events",
            kind: "link",
            label: "View events",
            href: "/events",
            event: nil,
            source_ref: renderer,
            disposition:
              "Navigation only; the production renderer does not submit an event or mutate billing state."
          }
        ]
      )
    end

    defp clock_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/dev/clock\", ClockLive, :index) inside dev_routes?"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          @clock_live,
          "ClockLive.render/1 and handle_event(\"advance\", ...)"
        )

      screen_entry(
        @clock_id,
        "Fake clock",
        "Inspect the configured Fake processor clock and its bounded non-production time presets.",
        route,
        [
          renderer,
          source_ref("Current repository behavior", @toolbar, "DevToolbar.items/1 Clock link")
        ],
        ["/dev/clock"],
        [],
        [
          "section.activity-development.clock.state",
          "section.activity-development.clock.presets"
        ],
        ["group:page-header-actions-breadcrumbs"],
        "AccrueAdmin.Dev.ClockLive.render/1",
        [
          state(
            "success",
            true,
            "When the configured processor is Fake, the renderer shows a local clock label and preset forms.",
            @clock_live,
            @page_story
          ),
          state(
            "unavailable",
            true,
            "The existing renderer has an Unavailable state when the processor is not Fake.",
            @clock_live,
            @page_story
          )
        ],
        [
          %{
            id: "control.development.clock.advance",
            kind: "form",
            label: "Advance fake time",
            href: nil,
            event: "advance",
            source_ref: renderer,
            disposition:
              "The event is a non-production Fake processor action; this static story renders the form but never submits it."
          }
        ]
      )
    end

    defp screen_entry(
           id,
           title,
           job,
           route_ref,
           source_refs,
           route_keys,
           nav_keys,
           section_anchors,
           registry_refs,
           renderer,
           states,
           controls
         ) do
      %{
        id: id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route_ref | source_refs],
        route_keys: route_keys,
        nav_keys: nav_keys,
        section_anchors: section_anchors,
        registry_refs: registry_refs,
        audience:
          "#{if id == @dashboard_id, do: "Admin billing operator", else: "Phoenix app developer or Admin maintainer"}; current host identity is resolved only by the mounted application",
        job: job,
        workflow: [
          "Open #{title} from its source route",
          "Inspect the current rendered information",
          "Return to the scoped Admin route without treating static evidence as authorization"
        ],
        domain_language: [title, "owner scope", "source evidence"],
        ownership: ownership(title),
        evidence: [
          evidence(
            "Current repository behavior",
            "#{title} is rendered by its named production LiveView.",
            "high for current renderer structure",
            source_refs,
            "A static render does not execute mount, verify host authorization, or prove external state."
          ),
          evidence(
            "Synthetic Storybook scenario",
            "The scenario adapter supplies deterministic assigns to the production render/1 function.",
            "high for this static composition",
            [
              source_ref(
                "Synthetic Storybook scenario",
                @scenario,
                "assigns!/2 keyed by entry ID and state"
              )
            ],
            "Synthetic assigns are not provider results, adopter data, or evidence of operator comprehension."
          )
        ],
        confidence:
          "High for source and renderer identity; actual use, authorization outcome, provider freshness, and operator comprehension are unmeasured.",
        unknowns: [
          "Mounted host identity and owner authorization are not represented by this fixture.",
          "External processor results and adopter behavior are not observed by a static story."
        ],
        state_matrix: states,
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: renderer,
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios",
        control_records: controls
      }
    end

    defp review_flow_entry do
      source_refs = [
        source_ref(
          "Current repository behavior",
          @dashboard_live,
          "Recent billing activity and View events link"
        ),
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/events_live.ex",
          "EventsLive.render/1 and scoped event links"
        ),
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "Admin support investigation step 3; event evidence is conditional"
        )
      ]

      %{
        id: @flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: source_refs,
        route_keys: [],
        nav_keys: [],
        section_anchors: [],
        registry_refs: ["group:page-header-actions-breadcrumbs", "timeline/threaded"],
        audience:
          "Admin billing support operator; the job sequence is source-backed, not adopter-validated",
        job:
          "Review recent activity, inspect an event only when it helps answer the billing question, and return to the same Admin scope.",
        workflow: [
          "Enter at Recent activity",
          "Inspect available event evidence",
          "Return to the scoped activity page"
        ],
        domain_language: ["Recent activity", "event evidence", "owner scope", "return"],
        ownership: ownership("activity review flow"),
        evidence: [
          evidence(
            "Current repository behavior",
            "Dashboard and event pages render local records with scoped links.",
            "high for rendered source behavior",
            source_refs,
            "The flow does not claim a provider response, mounted authorization result, or operator comprehension."
          )
        ],
        confidence:
          "High for source links and route order; support-case frequency and answer sufficiency remain unknown.",
        unknowns: [
          "Whether staff need event evidence in a particular case is not inferred from route availability.",
          "Static Storybook output does not establish a human return path or preserved host context."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The Flow story composes production Dashboard and event renderers with a source-linked return.",
            @dashboard_live,
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.ActivityDevelopment.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios",
        flow_contract: %{
          actor_roles: %{
            actor: "Host-authenticated Admin operator; unknown in the static scenario.",
            billed_customer: "Not identified by the aggregate recent-activity screen.",
            billed_owner:
              "Resolved from the host's current owner scope; no real owner identity is included.",
            current_admin:
              "Resolved by host authentication and authorization at mount; not established by this story.",
            event_actor:
              "The event record's actor when present; may be unknown and is distinct from the current Admin."
          },
          scope:
            "The host's current owner scope and one selected local event record. Static story assigns do not grant access.",
          evidence:
            "Dashboard event rows come from local event records. Event detail may add related local records, but neither page proves current processor status or freshness.",
          decisions: [
            "Review the latest event rows in the active owner scope.",
            "Open an event only when its recorded details help resolve the question; keep an unknown actor or missing field unknown.",
            "Return to Recent activity and the same source scope; do not infer that a static link preserves mounted host authorization."
          ],
          steps: [
            %{
              id: "activity-overview",
              order: 1,
              entry_id: @dashboard_id,
              state: "success",
              decision: "Confirm the Recent activity screen and current owner scope.",
              action: "Review the local event list and its recorded times.",
              outcome: "Recent local records are available, or the empty state is explicit.",
              recovery:
                "If a row is absent, inspect the relevant source record; do not invent a provider status.",
              evidence: "DashboardLive.render/1 and deterministic local event assigns."
            },
            %{
              id: "event-detail",
              order: 2,
              entry_id: "screen.event.detail",
              state: "default",
              decision: "Inspect one event only when its source facts are relevant.",
              action: "Follow the event link and distinguish event actor from the current Admin.",
              outcome: "The existing event renderer displays source-linked local evidence.",
              recovery:
                "Unknown actors or missing evidence remain unknown; use the host's current scope and support path.",
              evidence:
                "EventsLive and EventLive production renderers; static evidence does not exercise mounted authorization."
            },
            %{
              id: "activity-return",
              order: 3,
              entry_id: @dashboard_id,
              state: "success",
              decision: "Return to the activity list in its originating scope.",
              action: "Follow the source-backed Recent activity destination.",
              outcome: "The flow identifies the intended return route.",
              recovery: "Host scope and authorization must be re-resolved on navigation.",
              evidence: "Nav.items/3 root destination and DashboardLive source route."
            }
          ],
          return_context: %{
            entry_id: @dashboard_id,
            href: "/pages/activity_development?tab=dashboard_success",
            source_href: "/billing",
            label: "Back to Recent activity"
          },
          controls: []
        }
      }
    end

    defp sections do
      [
        section(
          "section.activity-development.dashboard.recent-activity",
          @dashboard_id,
          "Recent billing activity",
          "Review local event summaries in the active scope and open an event when needed.",
          @dashboard_live,
          "render/1: Recent billing activity and Timeline.timeline/1"
        ),
        section(
          "section.activity-development.clock.state",
          @clock_id,
          "Fake clock state",
          "Read the current in-memory Fake processor time without implying provider time.",
          @clock_live,
          "render/1: Fake clock state KPI"
        ),
        section(
          "section.activity-development.clock.presets",
          @clock_id,
          "Advance clock presets",
          "Select a bounded non-production time jump only in a local Fake processor session.",
          @clock_live,
          "render/1: advance forms; handle_event(\"advance\", ...)"
        )
      ]
    end

    defp section(id, parent_id, label, job, path, locator) do
      anchor = String.replace(id, ".", "-")
      ref = source_ref("Current repository behavior", path, locator)

      %{
        id: id,
        parent_id: parent_id,
        anchor: anchor,
        label: label,
        job: job,
        source_ref: ref,
        source_anchor: locator,
        evidence:
          "Source inspection of #{path} at #{locator}; not operator comprehension evidence."
      }
    end

    defp ownership(kind) do
      %{
        billed_customer: "Not identified by this #{kind} example.",
        billed_owner: "The host's active owner scope; no real owner identity is included.",
        current_admin:
          "Host-authenticated Admin resolved at mount; unknown in the static fixture.",
        event_actor:
          "Unknown unless the rendered event source identifies an actor; distinct from the current Admin."
      }
    end

    defp evidence(type, claim, confidence, source_refs, limit),
      do: %{
        type: type,
        claim: claim,
        confidence: confidence,
        source_refs: source_refs,
        limit: limit
      }

    defp source_ref(type, path, locator), do: %{type: type, path: path, locator: locator}

    defp state(name, applicable, reason, source_path, story_path),
      do: %{
        name: name,
        applicable: applicable,
        reason: reason,
        source: source_path,
        story: story_path
      }
  end
end
