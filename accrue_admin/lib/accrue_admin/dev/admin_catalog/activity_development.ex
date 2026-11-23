if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.ActivityDevelopment do
    @moduledoc false

    @audit_path ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
    @phase_255 ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"
    @router "accrue_admin/lib/accrue_admin/router.ex"
    @nav "accrue_admin/lib/accrue_admin/nav.ex"
    @dashboard_live "accrue_admin/lib/accrue_admin/live/dashboard_live.ex"
    @event_live "accrue_admin/lib/accrue_admin/live/event_live.ex"
    @invoice_live "accrue_admin/lib/accrue_admin/live/invoice_live.ex"
    @clock_live "accrue_admin/lib/accrue_admin/dev/clock_live.ex"
    @toolbar "accrue_admin/lib/accrue_admin/components/dev_toolbar.ex"
    @page_story "storybook/pages/activity_development.story.exs"
    @area_story "storybook/areas/activity_development.story.exs"
    @flow_story "storybook/flows/activity_development.story.exs"
    @scenario "accrue_admin/storybook/_support/admin_catalog_activity_development_scenarios.ex"
    @area_id "area.activity-development"
    @dashboard_id "screen.activity-development.dashboard"
    @event_detail_id "screen.event.detail"
    @clock_id "screen.development.clock"
    @flow_id "flow.activity-development-review"
    @email_id "screen.development.email-preview"
    @webhook_id "screen.development.webhook-fixtures"
    @kitchen_id "screen.development.component-kitchen"
    @inspect_id "screen.development.fake-inspect"
    @dev_flow_id "flow.development-tool-inspection"
    @email_live "accrue_admin/lib/accrue_admin/dev/email_preview_live.ex"
    @webhook_live "accrue_admin/lib/accrue_admin/dev/webhook_fixture_live.ex"
    @kitchen_live "accrue_admin/lib/accrue_admin/dev/component_kitchen_live.ex"
    @inspect_live "accrue_admin/lib/accrue_admin/dev/fake_inspect_live.ex"
    @component_registry "accrue_admin/lib/accrue_admin/dev/component_registry.ex"
    @dev_state_names ~w(loading empty permission disabled failure success unknown_evidence stale_evidence boundary long_content unicode_hostile duplicate_labels)

    @doc "Returns Recent Activity and its first development-tool source as an AdminCatalog fragment."
    def catalog_entries do
      [
        area_entry(),
        dashboard_entry(),
        clock_entry(),
        email_entry(),
        webhook_entry(),
        kitchen_entry(),
        inspect_entry(),
        review_flow_entry(),
        development_flow_entry()
      ]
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
        source_dispositions: source_dispositions(),
        registry_refs: component_registry_refs(),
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
        dashboard_states(),
        [
          %{
            id: "control.activity-development.dashboard.view-events",
            kind: "link",
            label: AccrueAdmin.Copy.billing_events_dashboard_history_link_label(),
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
        clock_states(),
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

    defp email_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/dev/email-preview\", EmailPreviewLive, :index) inside dev_routes?"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          @email_live,
          "EmailPreviewLive.render/1 and handle_event(\"select_fixture\", ...); fixture values come from Accrue.Emails.Fixtures"
        )

      screen_entry(
        @email_id,
        "Email preview",
        "Inspect the subject and deterministic template preview without sending an email or exposing recipient data.",
        route,
        [
          renderer,
          source_ref(
            "Current repository behavior",
            @toolbar,
            "DevToolbar.items/1 Email preview link"
          )
        ],
        ["/dev/email-preview"],
        [],
        section_anchors_for(@email_id),
        ["group:page-header-actions-breadcrumbs"],
        "AccrueAdmin.Dev.EmailPreviewLive.render/1",
        email_states(),
        [
          %{
            id: "control.development.email-preview.select-fixture",
            kind: "form",
            label: "Email type",
            href: nil,
            event: "select_fixture",
            source_ref: renderer,
            disposition:
              "Selects a built-in preview fixture only; the handler changes the displayed fixture and does not send mail."
          }
        ]
      )
    end

    defp webhook_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/dev/webhook-fixtures\", WebhookFixtureLive, :index) inside dev_routes?"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          @webhook_live,
          "WebhookFixtureLive.render/1 and handle_params/3 fixture-type selection"
        )

      screen_entry(
        @webhook_id,
        "Webhook fixtures",
        "Compare deterministic webhook shape examples in the developer surface without dispatching an event.",
        route,
        [
          renderer,
          source_ref(
            "Current repository behavior",
            @toolbar,
            "DevToolbar.items/1 Webhook fixtures link"
          )
        ],
        ["/dev/webhook-fixtures"],
        [],
        section_anchors_for(@webhook_id),
        ["group:page-header-actions-breadcrumbs"],
        "AccrueAdmin.Dev.WebhookFixtureLive.render/1",
        webhook_states(),
        [
          %{
            id: "control.development.webhook-fixtures.select-type",
            kind: "query-link",
            label: "Webhook fixture type",
            href: "?type=invoice.payment_failed",
            event: nil,
            source_ref: renderer,
            disposition:
              "Tabs navigate using the type query parameter; there is no user handle_event/3 and no fixture is dispatched."
          }
        ]
      )
    end

    defp kitchen_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/dev/components\", ComponentKitchenLive, :index) inside dev_routes?"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          @kitchen_live,
          "ComponentKitchenLive.render/1: static component, group, foundation, and billing examples"
        )

      entry =
        screen_entry(
          @kitchen_id,
          "Component kitchen",
          "Inspect reusable component, group, and local billing examples without treating specimens as live account data.",
          route,
          [
            renderer,
            source_ref(
              "Current repository behavior",
              @toolbar,
              "DevToolbar.items/1 Components link"
            ),
            source_ref(
              "Current repository behavior",
              @component_registry,
              "entries/0 and group_contracts/0 own reusable facts"
            )
          ],
          ["/dev/components"],
          [],
          section_anchors_for(@kitchen_id),
          component_registry_refs(),
          "AccrueAdmin.Dev.ComponentKitchenLive.render/1",
          kitchen_states(),
          []
        )

      Map.put(entry, :control_dispositions, [
        "ComponentKitchenLive defines no handle_event/3 and its specimen controls have no phx event attributes; static buttons demonstrate appearance only."
      ])
    end

    defp inspect_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/dev/fake-inspect\", FakeInspectLive, :index) inside dev_routes?"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          @inspect_live,
          "FakeInspectLive.render/1; mount/3 reads Fake processor state"
        )

      entry =
        screen_entry(
          @inspect_id,
          "Fake processor state",
          "Inspect non-production Fake resource counts without treating them as customer or provider records.",
          route,
          [
            renderer,
            source_ref(
              "Current repository behavior",
              @toolbar,
              "DevToolbar.items/1 Fake inspect link"
            )
          ],
          ["/dev/fake-inspect"],
          [],
          section_anchors_for(@inspect_id),
          ["group:page-header-actions-breadcrumbs"],
          "AccrueAdmin.Dev.FakeInspectLive.render/1",
          inspect_states(),
          []
        )

      Map.put(entry, :control_dispositions, [
        "FakeInspectLive defines no user handle_event/3; the screen displays an in-memory snapshot and does not mutate it."
      ])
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
          "Recent billing activity and full-history Audit Events link"
        ),
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/events_live.ex",
          "EventsLive.render/1 and scoped event links"
        ),
        source_ref(
          "Current repository behavior",
          @event_live,
          "EventLive.render/1 and related invoice subject link"
        ),
        source_ref(
          "Current repository behavior",
          @invoice_live,
          "InvoiceLive.render/1 and scoped Recent activity return"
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
          "Review a recorded payment event, check the invoice it names, and return to the same Recent activity scope.",
        workflow: [
          "Enter at Recent activity",
          "Inspect the recorded payment event and its exact invoice",
          "Return to the scoped activity page"
        ],
        domain_language: ["Recent activity", "event evidence", "owner scope", "return"],
        ownership: ownership("activity review flow"),
        evidence: [
          evidence(
            "Current repository behavior",
            "Dashboard, event, and invoice pages render local records with a scoped Recent activity return.",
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
          ),
          state(
            "event_unavailable",
            true,
            "An Event read failure keeps identity and related evidence unknown; the Storybook retry is inert and the owner-scoped Recent activity return remains visible.",
            @event_live,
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
            "Open the selected event, then inspect the exact invoice its subject identifies; keep an unknown actor or missing field unknown.",
            "Return to Recent activity and the same source scope; do not infer that a static link preserves mounted host authorization."
          ],
          steps: [
            %{
              id: "activity-overview",
              order: 1,
              entry_id: @dashboard_id,
              state: "success",
              decision: "Find the invoice payment in Recent activity",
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
              decision: "Check which invoice was paid",
              action: "Follow the event link and distinguish event actor from the current Admin.",
              outcome: "The existing event renderer displays source-linked local evidence.",
              recovery:
                "Unknown actors or missing evidence remain unknown; use the host's current scope and support path.",
              evidence:
                "EventsLive and EventLive production renderers; its invoice link retains the scoped Recent activity return in source metadata.",
              alternatives: [
                %{
                  id: "activity-event-unavailable",
                  entry_id: @event_detail_id,
                  state: "unavailable",
                  label: "If the event cannot be loaded",
                  decision:
                    "Keep event identity and related evidence unknown until the read succeeds.",
                  action: "Review Event record unavailable and the inert Retry read specimen.",
                  outcome: "No event identity, invoice evidence, or payment outcome is shown.",
                  recovery:
                    "Return to the same Recent activity owner scope; retry behavior remains in the mounted EventLive.",
                  evidence:
                    "EventLive.render/1 unavailable state from AdminCatalogAuditDeliveryScenarios; the Storybook wrapper disables retry dispatch and adds the scoped local return."
                }
              ]
            },
            %{
              id: "activity-invoice",
              order: 3,
              entry_id: "screen.invoice.detail",
              state: "success",
              decision: "Check the invoice recorded on the event",
              action:
                "Follow the invoice subject link and confirm its number, customer, amount, and recorded status.",
              outcome: "InvoiceLive shows the same invoice identified by the Event subject.",
              recovery:
                "If invoice evidence is unavailable, keep it unknown and return to Recent activity for the next supported source.",
              evidence:
                "InvoiceLive.render/1 receives the exact paid invoice fixture; static evidence does not exercise mounted authorization or provider freshness."
            },
            %{
              id: "activity-return",
              order: 4,
              entry_id: @dashboard_id,
              state: "success",
              decision: "Back to Recent activity",
              action: "Follow the invoice or event's scoped Recent activity return.",
              outcome: "The flow identifies the original owner-scoped activity destination.",
              recovery:
                "Event detail returns to this scoped Recent activity origin; this static composition does not execute navigation or prove mounted authorization.",
              evidence: "Nav.items/3 root destination and DashboardLive source route."
            }
          ],
          return_context: %{
            entry_id: @dashboard_id,
            href: "/pages/activity_development?tab=screen_activity_development_dashboard_success",
            source_href: "/billing",
            label: "Back to Recent activity"
          },
          controls: []
        }
      }
    end

    defp development_flow_entry do
      source_refs = [
        source_ref(
          "Current repository behavior",
          @toolbar,
          "DevToolbar.items/1: local tool links"
        ),
        source_ref(
          "Current repository behavior",
          @router,
          "dev_routes? guarded Fake clock, email, webhook, component, and inspect routes"
        ),
        source_ref(
          "Current repository behavior",
          @clock_live,
          "Fake processor clock screen and non-production action boundary"
        ),
        source_ref(
          "Current repository behavior",
          @email_live,
          "Built-in email preview selection; no send event"
        ),
        source_ref(
          "Current repository behavior",
          @webhook_live,
          "Fixture tab query navigation; no dispatch event"
        ),
        source_ref(
          "Current repository behavior",
          @kitchen_live,
          "Static component specimens without LiveView event handlers"
        ),
        source_ref("Current repository behavior", @inspect_live, "Fake in-memory state display")
      ]

      %{
        id: @dev_flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: source_refs,
        route_keys: [],
        nav_keys: [],
        section_anchors: [],
        registry_refs: component_registry_refs(),
        audience:
          "Phoenix app developer or Admin maintainer; observed tool-selection behavior is unknown",
        job:
          "Choose one non-production tool, inspect its deterministic example, and return to the Admin surface without dispatching an external action.",
        workflow: [
          "Open a development route in a local Fake processor session",
          "Inspect the selected page's production renderer output",
          "Return to Recent activity or the originating route"
        ],
        domain_language: [
          "development tool",
          "Fake processor",
          "email preview",
          "webhook fixture",
          "component specimen",
          "Fake state"
        ],
        ownership: ownership("development tool flow"),
        evidence: [
          evidence(
            "Current repository behavior",
            "The five tool routes are mounted behind the dev-route guard and the Fake-dependent pages expose an Unavailable branch.",
            "high for current route/render behavior",
            source_refs,
            "A static render does not prove the host's selected processor, mount authorization, or any provider outcome."
          ),
          evidence(
            "Synthetic Storybook scenario",
            "Each alternative uses bounded deterministic assigns and invokes the existing production render/1 function.",
            "high for the static composition",
            [
              source_ref(
                "Synthetic Storybook scenario",
                @scenario,
                "assigns!/2 per development entry and state"
              )
            ],
            "No email is sent, webhook dispatched, Fake clock advanced, or private host/customer payload included."
          )
        ],
        confidence:
          "High for the route and renderer composition; local tool usage, developer friction, and comprehension are unmeasured.",
        unknowns: [
          "The configured processor and host authorization are resolved only in the running application.",
          "No adopter evidence establishes tool usage or setup friction.",
          "320/321 CSS-pixel behavior and browser focus require browser evidence."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The Flow story presents each development route as an alternative, renders each through its production renderer, and shows a scoped return.",
            @toolbar,
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.ActivityDevelopment.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios",
        flow_contract: %{
          actor_roles: %{
            actor:
              "Phoenix app developer or Admin maintainer working in a local non-production environment.",
            billed_customer:
              "Not represented by the static examples; no customer identity or payload is included.",
            billed_owner: "No real billed owner is present in a development-tool example.",
            current_admin:
              "Host identity and authorization are established at route mount, not by the Storybook fixture.",
            event_actor: "No event actor is asserted by this tool-selection flow."
          },
          scope:
            "One local dev-only route with deterministic assigns. The route's Fake processor precondition and host authorization are not established by this static flow.",
          evidence:
            "The Storybook uses the same production render/1 functions and static local examples. It does not run mount/3, send email, dispatch webhooks, mutate Fake state, or inspect live customer records.",
          decisions: [
            "Confirm the application is in a local non-production environment.",
            "Choose one route matching the inspection question; the examples shown below are alternatives, not sequential actions.",
            "Use the route's rendered evidence only for the claim it supports, then return through the host's scoped route."
          ],
          steps: [
            %{
              id: "select-one-development-tool",
              order: 1,
              entry_id: @clock_id,
              state: "success",
              decision:
                "Choose one of the available development tools in a local Fake processor session.",
              action:
                "Inspect the selected tool's example; the other cards below are route alternatives.",
              outcome: "The selected page displays only its deterministic example state.",
              recovery:
                "If a tool is unavailable, verify local processor configuration outside this static story; do not infer a live provider result.",
              evidence:
                "ClockLive, EmailPreviewLive, WebhookFixtureLive, ComponentKitchenLive, and FakeInspectLive render/1 functions.",
              alternatives: [
                %{entry_id: @email_id, state: "success", label: "Email preview"},
                %{entry_id: @webhook_id, state: "success", label: "Webhook fixture"},
                %{entry_id: @kitchen_id, state: "success", label: "Component kitchen"},
                %{entry_id: @inspect_id, state: "success", label: "Fake processor state"}
              ]
            },
            %{
              id: "return-to-admin",
              order: 2,
              entry_id: @dashboard_id,
              state: "success",
              decision:
                "Return to the host's scoped Admin route when the local inspection is complete.",
              action:
                "Follow the Recent activity destination or the route from which the tool was opened.",
              outcome:
                "The intended return route is identified without claiming the host's session was preserved.",
              recovery: "Re-resolve host identity and owner scope on navigation.",
              evidence: "DashboardLive.render/1, Nav.items/3, and the dev-route source links."
            }
          ],
          return_context: %{
            entry_id: @dashboard_id,
            href: "/pages/activity_development?tab=screen_activity_development_dashboard_success",
            source_href: "/billing",
            label: "Back to Recent activity"
          },
          controls: []
        }
      }
    end

    defp sections do
      activity_sections() ++ kitchen_sections()
    end

    defp activity_sections do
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
        ),
        section(
          "section.activity-development.email-preview.selector",
          @email_id,
          "Email type selector",
          "Choose one built-in deterministic template preview; this selection does not send mail.",
          @email_live,
          "render/1: form phx-change=select_fixture; handle_event(\"select_fixture\", ...)"
        ),
        section(
          "section.activity-development.email-preview.content",
          @email_id,
          "Email subject, preview, and context",
          "Inspect the safe preview copy and template context without a recipient or delivery claim.",
          @email_live,
          "render/1: Subject, Preview text, and Context payload"
        ),
        section(
          "section.activity-development.webhook-fixtures.types",
          @webhook_id,
          "Webhook fixture types",
          "Choose a locally rendered example shape through the type query parameter.",
          @webhook_live,
          "render/1: Tabs.tabs/1; handle_params/3"
        ),
        section(
          "section.activity-development.webhook-fixtures.payload",
          @webhook_id,
          "Webhook fixture display",
          "Inspect only the deterministic fixture example; no provider delivery is started.",
          @webhook_live,
          "render/1: JsonViewer.json_viewer/1 with fixture_payload"
        ),
        section(
          "section.activity-development.fake-inspect.counts",
          @inspect_id,
          "Fake resource counts",
          "Read aggregate counts from the in-memory Fake processor snapshot.",
          @inspect_live,
          "render/1: Fake resource counts"
        ),
        section(
          "section.activity-development.fake-inspect.snapshot",
          @inspect_id,
          "Fake state snapshot",
          "Inspect the bounded static snapshot shape without customer or provider records.",
          @inspect_live,
          "render/1: fake-inspect-json JsonViewer"
        )
      ]
    end

    defp kitchen_sections do
      fixed = [
        {"route-strip", "Secondary billing routes",
         "Review links to existing billing screens; these are navigation examples only.",
         "render/1: aria-label=Secondary billing routes"},
        {"health-center", "Billing health command center",
         "Inspect the static billing-health composition and its source-linked destinations.",
         "render/1: ax-dev-health-command-center"},
        {"health-kpis", "Billing health KPI row",
         "Compare the example metric presentation without inferring live account totals.",
         "render/1: aria-label=Billing health KPI row"},
        {"production-entrypoints", "Production billing entrypoints",
         "Review the production-route launch links in the component specimen.",
         "render/1: aria-label=Production billing entrypoints"},
        {"invoice-queue", "Open invoice queue and dunning funnel",
         "Inspect the static invoice and recovery queue preview; no payment action is performed.",
         "render/1: aria-label=Open invoice queue and Dunning funnel metrics"},
        {"webhook-deliveries", "Failed webhook deliveries",
         "Inspect the fixed failure-state example and its route link.",
         "render/1: aria-label=Failed webhook deliveries"},
        {"audit-trail", "Billing preview audit trail",
         "Distinguish the displayed actor label from a real authenticated Admin.",
         "render/1: aria-label=Billing preview audit trail"},
        {"actor-audit", "Actor-filtered audit event log preview",
         "Review the static actor, action, and timestamp example.",
         "render/1: aria-label=Actor-filtered audit event log preview"},
        {"component-groups", "Component Groups",
         "Compare registry-backed component group specimens and their declared states.",
         "render/1: component-groups-title; ComponentRegistry.group_contracts/0"},
        {"foundation-tokens", "Foundation Tokens",
         "Inspect the existing token specimens and static accessibility examples.",
         "render/1: Foundation Tokens section"},
        {"motion-specimen", "Command palette motion specimen",
         "Review the static motion example; no live command palette is opened.",
         "render/1: command-palette-motion-proof-title"},
        {"group-state-list", "Component group state evidence",
         "Inspect which group states are presented by the source registry.",
         "render/1: data-ax-group-state-list"},
        {"group-health-summary", "Billing health summary",
         "Review static drawer context without treating it as a live account summary.",
         "render/1: aria-label=Billing health summary"},
        {"actor-history", "Recent actor audit history",
         "Inspect the static audit history and its source path.",
         "render/1: aria-label=Recent actor audit history"},
        {"live-mode", "Live mode specimen",
         "Inspect a non-dispatching mode-control appearance example.",
         "render/1: radiogroup aria-label=Live mode"},
        {"customer-summary", "Customer summary specimen",
         "Inspect the static layout sample; it contains no adopter or customer record.",
         "render/1: aria-label=Customer summary"},
        {"scrollbar-specimen", "Scrollbar token specimen",
         "Inspect the foundation scroll region with static content.",
         "render/1: aria-label=Scrollbar token specimen"}
      ]

      fixed_sections =
        Enum.map(fixed, fn {slug, label, job, locator} ->
          section(
            "section.development.component-kitchen.#{slug}",
            @kitchen_id,
            label,
            job,
            @kitchen_live,
            locator
          )
        end)

      family_sections =
        AccrueAdmin.Dev.ComponentRegistry.entries()
        |> Enum.map(& &1.family)
        |> Enum.uniq()
        |> Enum.sort()
        |> Enum.map(fn family ->
          section(
            "section.development.component-kitchen.family.#{slug(family)}",
            @kitchen_id,
            "Component family: #{family}",
            "Inspect #{family} variants using ComponentRegistry as the source of reusable component facts.",
            @kitchen_live,
            "render/1 family section for #{family}; ComponentRegistry.entries/0"
          )
        end)

      group_sections =
        AccrueAdmin.Dev.ComponentRegistry.group_contracts()
        |> Enum.map(fn group ->
          section(
            "section.development.component-kitchen.group.#{group.slug}",
            @kitchen_id,
            "Component group: #{group.name}",
            "Inspect the #{group.name} group contract and its source-backed state specimens.",
            @kitchen_live,
            "render/1 group drawer and section for #{group.slug}; ComponentRegistry.group_contracts/0"
          )
        end)

      fixed_sections ++ family_sections ++ group_sections
    end

    defp dashboard_states do
      screen_states(@dashboard_id, @dashboard_live, %{
        "success" =>
          "DashboardLive renders the supplied local event rows through Timeline.timeline/1.",
        "empty" => "Timeline.timeline/1 receives no rows and renders its production empty label.",
        "unknown_evidence" =>
          "The deterministic event row keeps actor identity unknown rather than inferring a person.",
        "stale_evidence" =>
          "The row carries an older recorded timestamp; the fixture does not label it fresh or provider-confirmed.",
        "boundary" =>
          "The example supplies six rows, matching the current recent_events/2 query limit.",
        "long_content" =>
          "A long event title is passed through the production Timeline renderer.",
        "unicode_hostile" =>
          "Untrusted-looking Unicode and markup are passed as text through the production Timeline renderer.",
        "duplicate_labels" => "Two rows share a visible title but keep distinct source IDs."
      })
    end

    defp clock_states do
      screen_states(@clock_id, @clock_live, %{
        "success" =>
          "With the Fake processor configured, the renderer shows the local clock and its three preset forms.",
        "disabled" =>
          "The existing available? false branch renders Unavailable when the configured processor is not Fake.",
        "boundary" => "A deterministic time at a day boundary is shown as a scalar clock label.",
        "long_content" => "A long clock label is passed through the production KPI renderer.",
        "unicode_hostile" =>
          "A hostile-looking clock label is rendered as text; no clock action is submitted."
      })
    end

    defp email_states do
      screen_states(@email_id, @email_live, %{
        "success" =>
          "The production page renders a deterministic subject, preview, and context map.",
        "disabled" =>
          "The existing available? false branch renders Unavailable when the configured processor is not Fake.",
        "long_content" =>
          "A long subject and preview are rendered by the production page components.",
        "unicode_hostile" =>
          "Hostile-looking Unicode preview text is escaped by the production renderer; no recipient is present."
      })
    end

    defp webhook_states do
      screen_states(@webhook_id, @webhook_live, %{
        "success" =>
          "The production page renders a bounded synthetic fixture shape and its fixture tabs.",
        "disabled" =>
          "The existing available? false branch renders Unavailable when the configured processor is not Fake.",
        "long_content" =>
          "Long synthetic text is rendered inside the production JSON viewer without a real provider payload.",
        "unicode_hostile" =>
          "Hostile-looking Unicode text is escaped by the production JSON viewer; no delivery is dispatched."
      })
    end

    defp kitchen_states do
      screen_states(@kitchen_id, @kitchen_live, %{
        "success" =>
          "The existing production renderer exposes its static component and billing specimens when Fake is configured.",
        "disabled" =>
          "The existing available? false branch renders Unavailable when the configured processor is not Fake.",
        "long_content" =>
          "The fixed production specimen contains long headings and labels; viewport overflow still requires browser evidence."
      })
    end

    defp inspect_states do
      screen_states(@inspect_id, @inspect_live, %{
        "success" =>
          "The production renderer displays the bounded in-memory Fake snapshot shape.",
        "disabled" =>
          "The existing available? false branch renders Unavailable when the configured processor is not Fake.",
        "empty" =>
          "The static example supplies empty Fake resource collections and renders zero counts explicitly.",
        "boundary" =>
          "Zero is the lower bound for the resource counts in this safe empty snapshot."
      })
    end

    defp screen_states(entry_id, source_path, applicable) do
      Enum.map(@dev_state_names, fn name ->
        case Map.fetch(applicable, name) do
          {:ok, reason} ->
            state(name, true, reason, source_path, @page_story)

          :error ->
            state(name, false, non_applicable_reason(entry_id, name), source_path, @page_story)
        end
      end)
    end

    defp non_applicable_reason(entry_id, "loading") do
      "#{entry_label(entry_id)} render/1 consumes completed assigns synchronously and has no loading presentation."
    end

    defp non_applicable_reason(entry_id, "permission") do
      "Host authentication, owner scope, and authorization are resolved at mount; #{entry_label(entry_id)} render/1 does not expose a permission state."
    end

    defp non_applicable_reason(entry_id, "failure") do
      "#{entry_label(entry_id)} has no in-template recoverable failure state; mount/query failures stay outside this static component render."
    end

    defp non_applicable_reason(@dashboard_id, "disabled"),
      do:
        "The dashboard route has no processor-disabled template branch; host route availability is handled outside DashboardLive.render/1."

    defp non_applicable_reason(@clock_id, "empty"),
      do:
        "ClockLive renders one scalar time value and three fixed presets, not an empty collection."

    defp non_applicable_reason(@email_id, "empty"),
      do:
        "EmailPreviewLive reads the fixed Accrue.Emails.Fixtures.all/0 map and has no empty-list UI branch."

    defp non_applicable_reason(@webhook_id, "empty"),
      do:
        "WebhookFixtureLive defines two fixed examples in @fixtures and has no empty-list presentation."

    defp non_applicable_reason(@kitchen_id, "empty"),
      do:
        "ComponentKitchenLive is a fixed static specimen page; it does not represent an empty data collection."

    defp non_applicable_reason(@inspect_id, "empty"),
      do: "The empty resource collection is already the applicable inspect example."

    defp non_applicable_reason(entry_id, "unknown_evidence") do
      "#{entry_label(entry_id)} presents deterministic examples, not unknown or provider-confirmed evidence; no unknown-evidence UI state exists in its renderer."
    end

    defp non_applicable_reason(entry_id, "stale_evidence") do
      "#{entry_label(entry_id)} does not present timestamped external evidence with a freshness classification."
    end

    defp non_applicable_reason(entry_id, "boundary") do
      "#{entry_label(entry_id)} has no source-defined collection or numeric boundary beyond the states already documented."
    end

    defp non_applicable_reason(entry_id, "long_content") do
      "#{entry_label(entry_id)} exposes no variable text field for a distinct long-content scenario."
    end

    defp non_applicable_reason(entry_id, "unicode_hostile") do
      "#{entry_label(entry_id)} exposes no variable user-provided text field in its production template."
    end

    defp non_applicable_reason(entry_id, "duplicate_labels") do
      "#{entry_label(entry_id)} has no repeated record-label collection in its production template."
    end

    defp non_applicable_reason(entry_id, "success") do
      "No successful state is presented by #{entry_label(entry_id)} without the existing Fake configuration."
    end

    defp non_applicable_reason(entry_id, "disabled") do
      "#{entry_label(entry_id)} has no disabled-state branch in its existing production renderer."
    end

    defp entry_label(@dashboard_id), do: "Recent activity"
    defp entry_label(@clock_id), do: "Fake clock"
    defp entry_label(@email_id), do: "Email preview"
    defp entry_label(@webhook_id), do: "Webhook fixtures"
    defp entry_label(@kitchen_id), do: "Component kitchen"
    defp entry_label(@inspect_id), do: "Fake processor state"

    defp source_dispositions do
      [
        source_disposition(
          "mailglass-external",
          "Conditional Mailglass preview",
          "/dev/mail/*",
          "MailglassAdmin",
          "External-owned development UI emitted by mailglass_admin_routes/1 only when dev routes are enabled; it is intentionally excluded from in-house Screen rendering and remains discoverable here.",
          "wrap_with_mailglass_dev_routes/3; mailglass_admin_routes(\"/dev/mail\")"
        ),
        source_disposition(
          "storybook-self-mount",
          "Phoenix Storybook self-mount",
          "/dev/storybook",
          "PhoenixStorybook.Router",
          "Development discovery infrastructure mounted conditionally; its controls and chrome are not an Admin product screen and do not replace the actual Admin routes.",
          "wrap_with_storybook_dev_routes/3; live_storybook(\"/dev/storybook\", ...)"
        ),
        source_disposition(
          "storybook-payment-pattern-redirect",
          "Legacy payment pattern Storybook links",
          "/dev/storybook/components/payment_overview",
          "AccrueAdmin.RedirectController",
          "Redirects earlier review links to the corresponding standalone payment pattern, preserving the selected specimen.",
          "wrap_with_storybook_dev_routes/3; RedirectController.legacy_payment_patterns/2"
        ),
        source_disposition(
          "static-assets",
          "Admin and Storybook assets",
          "/assets/*; /dev/storybook/assets/*",
          "AccrueAdmin.Assets and PhoenixStorybook",
          "Static CSS, JavaScript, font, brand, and Storybook bundle responses support rendering but are not user-facing Admin screens.",
          "static asset get/3 routes; storybook_assets/0 and hashed bundle routes"
        ),
        source_disposition(
          "legacy-redirects",
          "Legacy charge route redirects",
          "/charges; /charges/:id",
          "AccrueAdmin.RedirectController",
          "Bookmark-preserving redirects lead to the current Payments routes; they are source records, not additional screens or omitted Admin UI.",
          "get(\"/charges\", RedirectController, :charges_index) and get(\"/charges/:id\", RedirectController, :charges_show)"
        )
      ]
    end

    defp source_disposition(id, label, path, owner, reason, locator) do
      %{
        id: id,
        parent_id: @area_id,
        kind: "non-screen source record",
        label: label,
        path: path,
        owner: owner,
        reason: reason,
        source_ref: source_ref("Current repository behavior", @router, locator)
      }
    end

    defp section_anchors_for(parent_id) do
      sections()
      |> Enum.filter(&(&1.parent_id == parent_id))
      |> Enum.map(& &1.anchor)
    end

    defp component_registry_refs do
      families =
        AccrueAdmin.Dev.ComponentRegistry.entries()
        |> Enum.map(&"#{&1.family}/#{&1.variant}")

      groups =
        AccrueAdmin.Dev.ComponentRegistry.group_contracts()
        |> Enum.map(&"group:#{&1.slug}")

      Enum.uniq(families ++ groups)
    end

    defp slug(value) do
      value
      |> String.downcase()
      |> String.replace(~r/[^a-z0-9]+/, "-")
      |> String.trim("-")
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
