if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.Recovery do
    @moduledoc false

    @audit_path ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
    @phase_255 ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"
    @router "accrue_admin/lib/accrue_admin/router.ex"
    @nav "accrue_admin/lib/accrue_admin/nav.ex"
    @overview_live "accrue_admin/lib/accrue_admin/live/analytics/recovery_live.ex"
    @campaign_live "accrue_admin/lib/accrue_admin/live/analytics/campaign_live.ex"
    @scenario_path "accrue_admin/storybook/_support/admin_catalog_recovery_scenarios.ex"
    @area_story "storybook/areas/recovery.story.exs"
    @page_story "storybook/pages/recovery.story.exs"
    @flow_story "storybook/flows/recovery.story.exs"
    @area_id "area.recovery-analytics"
    @overview_id "screen.recovery.overview"
    @campaign_id "screen.recovery.campaign"
    @flow_id "flow.recovery-campaign-investigation"

    @doc "Returns the recovery area records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [area_entry(), overview_entry(), campaign_entry(), flow_entry()]
    end

    defp area_entry do
      router =
        source_ref(
          "Current repository behavior",
          @router,
          "live routes /analytics/recovery and /analytics/recovery/subscriptions/:id"
        )

      nav =
        source_ref("Current repository behavior", @nav, "items/1: Payment recovery destination")

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "Admin support job order and validation unknowns"
        )

      sections = sections()

      %{
        id: @area_id,
        tier: "Area",
        parent_id: nil,
        source_refs: [router, nav, journey],
        route_keys: [],
        nav_keys: ["/analytics/recovery"],
        section_anchors: Enum.map(sections, & &1.id),
        section_records: sections,
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:kpi-chart-table",
          "group:table-empty-loading-error-pagination",
          "group:detail-header-metadata-actions"
        ],
        audience:
          "Admin billing operator; recovery analytics job prevalence is not adopter-validated",
        job:
          "Review recorded payment-recovery outcomes, investigate a selected campaign history, and return to the same recovery window.",
        workflow: [
          "Open Payment recovery from the Admin navigation",
          "Choose a supported UTC reporting window and distinguish recorded outcomes from subscriptions currently in retry",
          "Open campaign history for the intended at-risk subscription",
          "Compare the local event timeline and linked invoice facts without inferring current provider status",
          "Return to the recovery overview with its window context"
        ],
        domain_language: [
          "payment recovery",
          "recovered MRR",
          "exhausted MRR",
          "at-risk subscription",
          "campaign history",
          "UTC window"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The Admin router exposes the recovery overview and per-subscription campaign detail; the navigation links to the overview.",
            "high for route and navigation source behavior",
            [router, nav],
            "Route availability does not establish host authentication, organization authorization, or operator use."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 selects a questioned-charge investigation as the lead Admin job and records recovery analytics as a separate supporting surface without validated job frequency.",
            "high for the documented priority boundary; low for recovery job prevalence",
            [journey],
            "No adopter interviews or attributable support-case sample validate recovery analytics priority or preferred wording."
          )
        ],
        confidence:
          "High for source routes and current render structure; low for recovery job prevalence; operator comprehension and adopter preference are unmeasured.",
        unknowns: [
          "The host's current Admin identity and owner authorization are resolved only by the mounted host boundary.",
          "Recovery aggregates summarize local event records and do not establish live processor state or freshness.",
          "Campaign history is a local event timeline and is not filtered by the selected Recovery reporting window.",
          "Recovery workflow frequency, operator comprehension, and adopter preference are unmeasured.",
          "Adjacent 320/321 CSS-pixel behavior requires browser evidence; static rendering cannot measure viewport geometry."
        ],
        state_matrix: [
          state(
            "catalog",
            true,
            "The Area story links overview, campaign detail, source-owned sections, and the investigation flow.",
            @nav,
            @area_story
          )
        ],
        story_refs: [@area_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Areas.Recovery.render/1",
        scenario_provider: "AccrueAdmin.Dev.AdminCatalog.Recovery"
      }
    end

    defp overview_entry do
      router =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/recovery\", RecoveryLive, :index) under /analytics"
        )

      nav =
        source_ref(
          "Current repository behavior",
          @nav,
          "Payment recovery href /analytics/recovery"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          @overview_live,
          "RecoveryLive.render/1, handle_params/3, handle_async/3"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@overview_id}"
        )

      %{
        id: @overview_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [router, nav, renderer, scenario],
        route_keys: ["/analytics/recovery"],
        nav_keys: ["/analytics/recovery"],
        section_anchors: Enum.map(Enum.take(sections(), 4), & &1.id),
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:kpi-chart-table",
          "group:table-empty-loading-error-pagination"
        ],
        audience:
          "Admin billing/support operator reviewing payment-retry observations; the role and prevalence of this recovery job are inferred from the source surface.",
        job:
          "Review the current retry queue first, then inspect recorded recovery outcomes for a selected UTC interval and open the intended campaign history.",
        workflow: [
          "Open Payment recovery in the current Admin scope",
          "Review the current active retry queue and identify the subscription whose campaign history is relevant",
          "Choose a supported 7, 30, or 90 day UTC interval for recorded outcomes; the selection does not change the queue",
          "Read recovered and exhausted MRR by available currency and the supporting recorded-event funnel; unavailable amounts are not zero",
          "Open a selected subscription's recorded campaign history while preserving the recovery window"
        ],
        domain_language: [
          "Payment recovery",
          "UTC reporting window",
          "Recovered MRR",
          "Unrecovered MRR",
          "Subscriptions in retry",
          "Payment recovery funnel"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "RecoveryLive renders currency-paired recorded MRR observations, a time-window selector, a currently-at-risk subscription table, and a supporting funnel.",
            "high for the current render contract",
            [renderer],
            "The three groups use different windows and meanings; aggregate outcomes do not establish an individual subscription result or live provider state."
          ),
          evidence(
            "Synthetic demo scenario",
            "The adapter supplies deterministic local assigns to RecoveryLive.render/1 without mounting the route, starting an async query, or submitting navigation.",
            "high for static output",
            [scenario, renderer],
            "A static fixture does not establish host authorization, query freshness, live provider outcome, or real operator behavior."
          ),
          evidence(
            "Phase 255 journey evidence",
            "The selected Phase 255 Admin priority is explaining a questioned charge; recovery analytics remains a separate source surface with unvalidated job prevalence.",
            "high for the documented boundary; low for recovery job priority",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Admin map, selected support job, and validation triggers"
              )
            ],
            "Tests and synthetic examples do not establish how often operators use this screen or whether its hierarchy matches their needs."
          )
        ],
        confidence:
          "High for source labels, supported windows, and local rendering; low for recovery-job prevalence and operator comprehension.",
        unknowns: [
          "The current Admin and active owner scope are host-provided and not established by the story fixture.",
          "MRR values come from local dunning event observations within the selected UTC window; unavailable values are distinct from zero.",
          "The at-risk queue describes current local subscription retry state; it is not the same cohort as recorded outcomes in the selected window.",
          "The funnel's denominator is campaigns with recorded events in the selected window, not all subscriptions or all processor attempts.",
          "Actual 320/321 CSS-pixel layout and operator comprehension remain unmeasured."
        ],
        state_matrix: [
          state(
            "loading",
            true,
            "RecoveryLive.handle_params/3 initializes the read as loading; the story supplies those assigns directly without starting the async query.",
            @overview_live,
            @page_story
          ),
          state(
            "empty",
            true,
            "The query has completed with no currency groups, no current at-risk rows, and zero recorded funnel counts; the queue keeps its explicit empty copy.",
            @overview_live,
            @page_story
          ),
          state(
            "permission_disabled",
            false,
            "Not applicable: authentication and owner-scope authorization belong to the mounted host route; RecoveryLive.render/1 has no permission-disabled assign.",
            @router,
            @page_story
          ),
          state(
            "failure",
            true,
            "RecoveryLive.handle_async/3 renders the source query-error copy and omits the supporting funnel after a failed read; the fixture does not invoke the async handler.",
            @overview_live,
            @page_story
          ),
          state(
            "default",
            true,
            "The recovery overview shows the current retry queue first, followed by bounded synthetic recorded outcomes through the existing production render/1 function.",
            @overview_live,
            @page_story
          ),
          state(
            "quiet_queue",
            true,
            "The current queue is empty while the selected interval still shows recovered and exhausted campaign outcomes and counts.",
            @overview_live,
            @page_story
          ),
          state(
            "unknown_evidence",
            true,
            "A recovered amount is known while the exhausted amount remains unavailable; recorded outcomes and one in-progress campaign stay visible without implying a zero.",
            @overview_live,
            @page_story
          ),
          state(
            "boundary",
            true,
            "A zero-cent recorded amount remains a valid $0.00 boundary, separate from unavailable amount evidence.",
            @overview_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "Long identifiers, Unicode, and hostile-looking customer text pass through the existing escaped LiveView renderer.",
            @overview_live,
            @page_story
          ),
          state(
            "duplicate_labels",
            true,
            "Two rows share one display label while retaining different subscription identifiers and campaign destinations.",
            @overview_live,
            @page_story
          ),
          state(
            "responsive",
            false,
            "Not measurable in static HTML: 320/321 CSS-pixel layout behavior requires a browser viewport check.",
            @overview_live,
            @page_story
          )
        ],
        state_dimensions: %{
          "loading" => "loading",
          "empty" => "empty",
          "permission_disabled" =>
            "Not applicable: host authentication and owner-scope authorization are outside render/1.",
          "failure" => "failure",
          "success" => "default, quiet_queue",
          "unknown_stale_evidence" => "unknown_evidence",
          "boundary" => "boundary",
          "long_content" => "long_content",
          "duplicate_display_labels" => "duplicate_labels",
          "responsive" =>
            "Not measurable in static HTML: adjacent 320/321 CSS px require browser viewport evidence."
        },
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.Analytics.RecoveryLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios",
        navigation_controls: [
          navigation_control(
            "select_recovery_window",
            "Choose a supported UTC window using the source LiveView patch links.",
            [
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/components/window_selector.ex",
                "window_href/2"
              ),
              renderer
            ]
          ),
          navigation_control(
            "open_campaign_history",
            "Open the selected at-risk subscription's campaign route while carrying its recovery-window return destination.",
            [
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/components/at_risk_table.ex",
                "subscription_href/4"
              ),
              renderer
            ]
          )
        ],
        supported_controls: [],
        excluded_controls: [
          exclusion(
            "recovery_query_async",
            "The async query and handle_async/3 completion are server-owned work, not user-triggered DOM events or story controls.",
            @overview_live
          )
        ],
        section_records: Enum.take(sections(), 4),
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: adversarial_fixtures()
      }
    end

    defp campaign_entry do
      router =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/recovery/subscriptions/:id\", CampaignLive, :show) under /analytics"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          @campaign_live,
          "CampaignLive.render/1, handle_params/3, summary_rows/4"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@campaign_id}"
        )

      %{
        id: @campaign_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [router, renderer, scenario],
        route_keys: ["/analytics/recovery/subscriptions/:id"],
        nav_keys: [],
        section_anchors: Enum.map(Enum.drop(sections(), 4), & &1.id),
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:detail-header-metadata-actions"
        ],
        audience:
          "Admin billing/support operator following a selected at-risk subscription; audience and job prevalence are not adopter-validated.",
        job:
          "Inspect the selected subscription's locally recorded retry campaign timeline and return to the recovery overview.",
        workflow: [
          "Enter from the recovery queue or a scoped campaign route",
          "Confirm the displayed subscription identity",
          "Review event count, linked-invoice count, latest recorded event, and campaign timeline",
          "Use the Recovery link to return to the validated overview window"
        ],
        domain_language: [
          "payment retry history",
          "campaign started",
          "step sent",
          "recorded outcome",
          "linked invoice",
          "Back to Recovery"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "CampaignLive renders a selected subscription's local dunning timeline, summary rows, related subscription link, and validated Back to Recovery destination.",
            "high for the current renderer contract",
            [router, renderer],
            "Historical event time and local invoice projection do not establish current processor state or campaign completion."
          ),
          evidence(
            "Synthetic demo scenario",
            "The adapter supplies deterministic event maps to CampaignLive.render/1 without mounting a route or contacting a provider.",
            "high for static output",
            [scenario, renderer],
            "Fixture events are synthetic and confer no authority or evidence about a real billed customer."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 records support staff explaining a questioned charge as the lead investigation and does not validate campaign-history job frequency.",
            "high for the boundary; low for this job's prevalence",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Admin support job and unknowns"
              )
            ],
            "No adopter evidence supports campaign-specific wording or job priority."
          )
        ],
        confidence:
          "High for timeline and return-link source behavior; low for campaign-job prevalence; current provider state and operator comprehension are unmeasured.",
        unknowns: [
          "A campaign entry is a local event observation, not a current subscription-status read or processor confirmation.",
          "The selected recovery window validates return context; it does not filter the historical campaign timeline.",
          "A linked invoice count is local relationship evidence and does not prove payment acceptance.",
          "The current Admin and billed customer/owner identities are not supplied by the static page story.",
          "The screen has no standalone loading or permission state in render/1; mount and host authorization own those behaviors."
        ],
        state_matrix: [
          state(
            "loading",
            false,
            "Not applicable: CampaignLive.mount/3 resolves the selected subscription synchronously before render/1; there is no detail loading assign.",
            @campaign_live,
            @page_story
          ),
          state(
            "empty",
            true,
            "The selected subscription has no recorded campaign events or linked invoices; the production detail summary and timeline retain their explicit empty states.",
            @campaign_live,
            @page_story
          ),
          state(
            "permission_disabled",
            false,
            "Not applicable: host authentication and owner-scope authorization are enforced by mount/3; the static renderer has no permission-disabled state.",
            @router,
            @page_story
          ),
          state(
            "failure",
            false,
            "Not applicable: CampaignLive.render/1 receives resolved local records and has no read-failure assign; missing owner access redirects in mount/3.",
            @campaign_live,
            @page_story
          ),
          state(
            "default",
            true,
            "The detail story renders a deterministic local campaign event timeline through CampaignLive.render/1.",
            @campaign_live,
            @page_story
          ),
          state(
            "unknown_evidence",
            true,
            "A recorded event without inserted_at renders Unknown time; its absent timestamp is not filled from the synthetic observation clock.",
            @campaign_live,
            @page_story
          ),
          state(
            "boundary",
            true,
            "A recorded one-cent amount remains visible as $0.01 through the production timeline formatter.",
            @campaign_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "A long subscription identifier and hostile-looking event text are rendered through the existing escaped HEEx components.",
            @campaign_live,
            @page_story
          ),
          state(
            "duplicate_display_labels",
            false,
            "Not applicable: this detail route identifies one subscription and does not render a multi-record customer label collection.",
            @campaign_live,
            @page_story
          ),
          state(
            "responsive",
            false,
            "Not measurable in static HTML: 320/321 CSS-pixel layout behavior requires a browser viewport check.",
            @campaign_live,
            @page_story
          )
        ],
        state_dimensions: %{
          "loading" =>
            "Not applicable: mount/3 resolves a subscription synchronously; render/1 has no loading assign.",
          "empty" => "empty",
          "permission_disabled" =>
            "Not applicable: host authentication and owner-scope authorization are enforced at mount/3.",
          "failure" =>
            "Not applicable: render/1 has no read-failure state; missing records are handled by mount/3.",
          "success" => "default",
          "unknown_stale_evidence" => "unknown_evidence",
          "boundary" => "boundary",
          "long_content" => "long_content",
          "duplicate_display_labels" =>
            "Not applicable: one detail record has no duplicate-label collection.",
          "responsive" =>
            "Not measurable in static HTML: adjacent 320/321 CSS px require browser viewport evidence."
        },
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.Analytics.CampaignLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios",
        navigation_controls: [
          navigation_control(
            "return_to_recovery",
            "Use the validated Back to Recovery link and preserve the supported reporting window.",
            [
              renderer,
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/scoped_path.ex",
                "return_destination/5"
              )
            ]
          ),
          navigation_control(
            "view_subscription",
            "Open the related subscription detail linked from the campaign summary; the link does not imply an action or current processor result.",
            [renderer]
          )
        ],
        supported_controls: [],
        excluded_controls: [
          exclusion(
            "campaign_mutation",
            "CampaignLive renders recorded history and does not expose a campaign mutation or retry-dispatch action.",
            @campaign_live
          ),
          exclusion(
            "campaign_loading",
            "CampaignLive.mount/3 resolves the record synchronously before render/1; the detail renderer has no loading assign.",
            @campaign_live
          )
        ],
        section_records: Enum.drop(sections(), 4),
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: adversarial_fixtures()
      }
    end

    defp flow_entry do
      overview =
        source_ref(
          "Current repository behavior",
          @overview_live,
          "RecoveryLive.render/1 and at-risk route links"
        )

      campaign =
        source_ref(
          "Current repository behavior",
          @campaign_live,
          "CampaignLive.render/1 and return_destination/2"
        )

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "selected Admin support job and limits"
        )

      %{
        id: @flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [overview, campaign, journey],
        route_keys: ["/analytics/recovery", "/analytics/recovery/subscriptions/:id"],
        nav_keys: ["/analytics/recovery"],
        section_anchors: ["flow.recovery.entry", "flow.recovery.evidence", "flow.recovery.return"],
        registry_refs: [
          "group:kpi-chart-table",
          "group:table-empty-loading-error-pagination",
          "group:detail-header-metadata-actions"
        ],
        audience:
          "Admin billing/support operator reviewing recorded retry evidence; frequency and comprehension are unknown.",
        job:
          "Move from aggregate recovery observations to one recorded campaign timeline, then return to the same overview window.",
        workflow: [
          "Open Payment recovery",
          "Select the intended at-risk subscription",
          "Review local campaign history",
          "Return to the same UTC window"
        ],
        domain_language: [
          "recorded observation",
          "active retry",
          "campaign timeline",
          "scope",
          "return window"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The source flow crosses the recovery aggregate/queue renderer and one selected subscription's local campaign detail renderer.",
            "high for linked source behavior",
            [overview, campaign],
            "Static compositions do not establish mounted authorization, provider freshness, or an action result."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Recovery analytics remains separate from the validated lead questioned-charge investigation.",
            "high for documented scope; low for job prevalence",
            [journey],
            "No real operator session is included in this flow."
          )
        ],
        confidence:
          "High for the source ordering and linked return; low for operator use and comprehension.",
        unknowns: [
          "The static current Admin, billed customer, and billed owner are unknown.",
          "Local observations do not establish live processor state.",
          "Actual viewport behavior and operator comprehension remain unmeasured."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The Flow story composes the recovery and campaign production renderers and a scoped return reference.",
            @campaign_live,
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.Recovery.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios",
        flow_contract: %{
          actor_roles: %{
            actor:
              "Host-authenticated Admin actor; no authority is conveyed by this static fixture.",
            billed_customer:
              "Not identified by the aggregate recovery view or campaign event fixture.",
            billed_owner:
              "Resolved from the host's current owner scope; absent from this static fixture.",
            current_admin:
              "Resolved by host authentication and authorization at mount; unknown in this story.",
            event_actor:
              "Synthetic dunning events use system as the recorded event actor; this is distinct from the current Admin."
          },
          scope:
            "The host's active owner scope, a selected subscription ID, and the validated 7d/30d/90d UTC recovery window; the fixture supplies no real authorization.",
          evidence:
            "Recovery metrics reflect local event observations inside the selected window, while the queue reflects subscriptions currently in retry. Campaign detail shows the local event timeline and linked invoice facts; neither proves live provider state.",
          decisions: [
            "Confirm the overview's selected UTC window and keep recorded outcomes distinct from subscriptions currently in retry.",
            "Open the intended subscription from the active retry queue and compare its local campaign events and invoice links without treating an event timestamp as provider freshness.",
            "If evidence is missing or the current result is uncertain, report what is unknown and use the responsible host/provider evidence path; no retry action is added here.",
            "Return through Back to Recovery so the validated list context remains available."
          ],
          steps: [
            %{
              id: "recovery-overview",
              order: 1,
              entry_id: @overview_id,
              state: "default",
              decision:
                "Review the current retry queue first, then choose a reporting interval for historical outcomes.",
              action:
                "Read the at-risk rows, then compare currency-paired recovered/exhausted MRR and the supporting funnel for the selected interval.",
              outcome:
                "The selected list scope and a candidate subscription are visible as local observations.",
              recovery:
                "Unavailable amounts stay unknown, and an empty queue remains distinct from missing aggregate evidence.",
              evidence: "RecoveryLive.render/1 and the bounded synthetic overview assigns."
            },
            %{
              id: "campaign-history",
              order: 2,
              entry_id: @campaign_id,
              state: "default",
              decision:
                "Confirm the selected subscription and inspect its recorded campaign history.",
              action:
                "Compare summary rows, event chronology, and available linked-invoice facts; do not dispatch a retry.",
              outcome:
                "The static screen displays local event history without claiming current provider status.",
              recovery:
                "Use source/host evidence for missing or stale facts; the timeline itself is not a diagnosis or provider confirmation.",
              evidence: "CampaignLive.render/1 and the bounded synthetic local event timeline."
            },
            %{
              id: "recovery-return",
              order: 3,
              entry_id: @overview_id,
              state: "default",
              decision: "Resume the Recovery overview in its validated reporting window.",
              action: "Follow the Back to Recovery link.",
              outcome: "The page returns to the overview context carried by the campaign route.",
              recovery:
                "If no original context was supplied, CampaignLive falls back to the current scoped recovery path.",
              evidence: "CampaignLive.handle_params/3 and ScopedPath.return_destination/5."
            }
          ],
          return_context: %{
            entry_id: @overview_id,
            href: "/pages/recovery?tab=overview_default",
            source_href: "/billing/analytics/recovery?window=30d",
            label: "Back to Recovery"
          },
          controls: []
        }
      }
    end

    defp sections do
      [
        section(
          "section.recovery.overview.orientation",
          "Overview and UTC window",
          "Orient to the Payment recovery job and select a supported reporting window.",
          @overview_live,
          "render/1 header; handle_params/3; WindowSelector.window_selector/1"
        ),
        section(
          "section.recovery.overview.retry-queue",
          "Subscriptions in retry",
          "Start with subscriptions currently in retry; the selected reporting interval below describes outcomes and does not change this queue.",
          "accrue_admin/lib/accrue_admin/components/at_risk_table.ex",
          "AtRiskTable.at_risk_table/1 and subscription_href/4"
        ),
        section(
          "section.recovery.overview.mrr",
          "Recorded recovery outcomes",
          "Select a UTC interval for recovered and exhausted monthly recurring revenue without treating unavailable amounts as zero.",
          @overview_live,
          "render/1 recovery currency groups and MRR definition"
        ),
        section(
          "section.recovery.overview.funnel",
          "Supporting recovery funnel",
          "Read the entered, recovered, exhausted, and active campaign counts as supporting recorded-event evidence.",
          @overview_live,
          "render/1 data-ax-recovery-supporting-funnel and FunnelChart.funnel_chart/1"
        ),
        section(
          "section.recovery.campaign.summary",
          "Campaign identity and summary",
          "Confirm the selected subscription and review its event count, linked invoices, and latest recorded boundary.",
          @campaign_live,
          "render/1 summary card, breadcrumbs, and summary_rows/4"
        ),
        section(
          "section.recovery.campaign.timeline",
          "Recorded campaign timeline",
          "Inspect campaign-start, retry-step, and recorded terminal events without claiming current processor state.",
          "accrue_admin/lib/accrue_admin/components/campaign_timeline.ex",
          "CampaignTimeline.campaign_timeline/1"
        )
      ]
    end

    defp ownership do
      %{
        billed_customer: "Not identified by recovery aggregates or the campaign event fixtures.",
        billed_owner:
          "Supplied by the host owner scope at mount; unknown in static Storybook rendering.",
        current_admin:
          "Resolved by host authentication and authorization at mount; unknown in static Storybook rendering.",
        event_actor:
          "Recorded dunning event actor; synthetic story events identify system, distinct from the current Admin."
      }
    end

    defp responsive_boundaries do
      %{
        widths_css_px: [320, 321],
        evidence:
          "The adjacent CSS-pixel widths are recorded for a browser check; static Storybook output does not measure viewport behavior."
      }
    end

    defp adversarial_fixtures do
      %{
        owner_identity:
          "No billed-customer identity is supplied; owner scope and current Admin remain unknown in static rendering.",
        unicode: "Customer labels may include 顧客🧾 without changing the subscription target.",
        hostile_text:
          "<script>phase256-recovery</script> is rendered through production HEEx and must remain escaped.",
        long_subscription_id:
          "A long synthetic subscription ID remains a selected local record identifier, not a customer identity.",
        duplicate_labels:
          "Two at-risk rows may share one customer display label while retaining distinct subscription IDs and campaign destinations.",
        empty_groups:
          "The queue, aggregate cards, and funnel have distinct source states; empty collection evidence must not silently remove a section."
      }
    end

    defp navigation_control(id, label, source_refs),
      do: %{id: id, label: label, source_refs: source_refs}

    defp source_ref(type, path, locator), do: %{type: type, path: path, locator: locator}

    defp evidence(type, claim, confidence, source_refs, limit),
      do: %{
        type: type,
        claim: claim,
        confidence: confidence,
        source_refs: source_refs,
        limit: limit
      }

    defp state(name, applicable, reason, source, story),
      do: %{name: name, applicable: applicable, reason: reason, source: source, story: story}

    defp section(id, label, job, source_path, locator) do
      source = source_ref("Current repository behavior", source_path, locator)

      %{
        id: id,
        tier: "Section",
        parent_id: @area_id,
        label: label,
        audience:
          "Admin billing/support operator; recovery job priority and wording are not adopter-validated.",
        job: job,
        source_ref: source,
        source_refs: [source],
        source_anchor: locator,
        anchor: id,
        workflow: [
          "Open Payment recovery",
          "Review this source-owned section",
          "Keep its evidence limits visible"
        ],
        domain_language: ["payment recovery", "recorded observation", "current retry state"],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            job,
            "high for source locator and renderer behavior",
            [source],
            "Static output does not establish host authorization, provider freshness, or operator comprehension."
          )
        ],
        confidence:
          "High for source linkage; low for recovery-job prevalence and operator comprehension.",
        unknowns: ["Actual operator comprehension and adopter preference are unmeasured."],
        registry_refs: ["group:kpi-chart-table", "group:table-empty-loading-error-pagination"],
        story_refs: [@area_story, @page_story],
        audit_refs: [@audit_path],
        story: @area_story
      }
    end

    defp exclusion(event, reason, path),
      do: %{
        event: event,
        reason: reason,
        source_refs: [
          source_ref(
            "Current repository behavior",
            path,
            "render/1 and supported async/navigation boundary"
          )
        ]
      }
  end
end
