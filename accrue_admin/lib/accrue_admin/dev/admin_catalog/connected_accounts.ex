if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.ConnectedAccounts do
    @moduledoc false

    @audit_path ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
    @phase_255 ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"
    @router "accrue_admin/lib/accrue_admin/router.ex"
    @nav "accrue_admin/lib/accrue_admin/nav.ex"
    @list_live "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex"
    @detail_live "accrue_admin/lib/accrue_admin/live/connect_account_live.ex"
    @scenario_path "accrue_admin/storybook/_support/admin_catalog_connected_accounts_scenarios.ex"
    @area_story "storybook/areas/connected_accounts.story.exs"
    @page_story "storybook/pages/connected_accounts.story.exs"
    @flow_story "storybook/flows/connected_accounts.story.exs"
    @area_id "area.connected-accounts"
    @collection_id "screen.connected-account.collection"
    @detail_id "screen.connected-account.detail"
    @flow_id "flow.connected-account-investigation"

    @doc "Returns the connected-account area records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [area_entry(), collection_entry(), detail_entry(), flow_entry()]
    end

    defp area_entry do
      router =
        source_ref(
          "Current repository behavior",
          @router,
          "live routes /connect and /connect/:id"
        )

      nav = source_ref("Current repository behavior", @nav, "items/3: Connect destination")

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "Admin support job, unknowns, and validation triggers"
        )

      sections = sections()

      %{
        id: @area_id,
        tier: "Area",
        parent_id: nil,
        source_refs: [router, nav, journey],
        route_keys: [],
        nav_keys: ["/connect"],
        section_anchors: Enum.map(sections, & &1.id),
        section_records: sections,
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:toolbar-search-filter-sort",
          "group:table-empty-loading-error-pagination",
          "group:kpi-chart-table",
          "group:detail-header-metadata-actions"
        ],
        audience:
          "Admin billing operator; the role and frequency of connected-account work are not adopter-validated",
        job:
          "Inspect a connected account's stored provider snapshot, ownership reference, and local fee policy within the current Admin scope.",
        workflow: [
          "Open Connect from the Admin navigation or /connect route",
          "Find an account by its connected-account ID, email, owner ID, or stored readiness filters",
          "Review the selected account's stored status, capabilities, requirements, and local fee policy",
          "Use the supported local fee-override review only when the source supports it and current host authorization permits it",
          "Return to the same Connect results and scope"
        ],
        domain_language: [
          "connected account",
          "provider snapshot",
          "capability",
          "requirement",
          "account owner",
          "platform fee override"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The Admin router exposes the connected-account collection and detail routes, and the Connect navigation points to the collection.",
            "high for route and navigation source behavior",
            [router, nav],
            "Route availability does not establish the host's current Admin identity, organization membership, or permission."
          ),
          evidence(
            "Current repository behavior",
            "The connected-account row links a local account record and shows stored readiness observations; detail shows stored provider capabilities and requirements separately from the local platform-fee override.",
            "high for the current renderer contract",
            [
              source_ref(
                "Current repository behavior",
                @list_live,
                "render/1, readiness_summary/2, override_summary/2"
              ),
              source_ref(
                "Current repository behavior",
                @detail_live,
                "summary_rows/3 and capability_requirement_fields/1"
              )
            ],
            "Stored values may be stale. The detail page explicitly says it does not track when Stripe last reported provider readiness, capabilities, or requirements."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 prioritizes a questioned-charge support journey; it does not establish the frequency, audience, or priority of connected-account operations.",
            "high for the documented limit; low for connected-account job priority",
            [journey],
            "No adopter interview or support-case sample validates this connected-account task or its wording."
          )
        ],
        confidence:
          "High for current routes and renderer facts; low for connected-account job priority; operator comprehension and adopter preference are unmeasured.",
        unknowns: [
          "Account.owner_type and owner_id are an owner reference, not proof of a billed customer or application tenant identity.",
          "The current Admin actor and host authorization policy are available only to the mounted host boundary and are absent from static story fixtures.",
          "Provider observations have no freshness timestamp in this screen; repository inspection date is not provider event time.",
          "Connected-account workflow frequency, operator comprehension, and adopter preference are unmeasured.",
          "The 320/321 CSS-pixel boundary is recorded for browser verification; static rendering does not measure viewport layout."
        ],
        state_matrix: [
          state(
            "catalog",
            true,
            "The Area story links the collection, detail, source-backed sections, and investigation flow.",
            @nav,
            @area_story
          )
        ],
        story_refs: [@area_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Areas.ConnectedAccounts.render/1",
        scenario_provider: "AccrueAdmin.Dev.AdminCatalog.ConnectedAccounts"
      }
    end

    defp collection_entry do
      router =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/connect\", ConnectAccountsLive, :index)"
        )

      nav = source_ref("Current repository behavior", @nav, "Connect destination href /connect")

      renderer =
        source_ref("Current repository behavior", @list_live, "ConnectAccountsLive.render/1")

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@collection_id}"
        )

      %{
        id: @collection_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [router, nav, renderer, scenario],
        route_keys: ["/connect"],
        nav_keys: ["/connect"],
        section_anchors: [
          "section.connected-accounts.queue",
          "section.connected-accounts.filters",
          "section.connected-accounts.identity",
          "section.connected-accounts.readiness"
        ],
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:toolbar-search-filter-sort",
          "group:table-empty-loading-error-pagination",
          "group:kpi-chart-table"
        ],
        audience:
          "Admin billing operator investigating a stored connected-account record; audience and priority are inferred from the source surface.",
        job:
          "Find the intended connected account and compare its stored owner reference, readiness observations, and local fee-override status.",
        workflow: [
          "Open /connect in the current Admin scope",
          "Review the attention lens or choose all accounts",
          "Search or filter by the source-supported fields",
          "Open the matching connected-account detail",
          "Return to the same Connect list scope"
        ],
        domain_language: [
          "connected account",
          "Stripe account ID",
          "owner",
          "charges enabled",
          "payouts enabled",
          "details submitted",
          "authorization",
          "platform fee override"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "ConnectAccountsLive renders list counts, search and provider-state filters, attention/all lenses, account links, owner references, stored snapshot readiness, local override state, and an empty-state contract.",
            "high",
            [renderer, router, nav],
            "The collection does not resolve the billed customer from a connected-account owner reference and does not establish host authorization or current Stripe state."
          ),
          evidence(
            "Synthetic demo scenario",
            "The scenario adapter passes deterministic TestRepo-backed account records to ConnectAccountsLive.render/1 without mounting the LiveView or submitting list events.",
            "high for static output",
            [scenario, renderer],
            "The fixture is not live provider evidence and does not prove scope enforcement or freshness."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 does not establish connected-account job prevalence or a preferred operator hierarchy.",
            "low for job priority",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Unknowns and validation triggers"
              )
            ],
            "No connected-account adopter interview or case sample is available."
          )
        ],
        confidence:
          "High for route, list controls, and current output; low for job priority; provider freshness and operator comprehension are unmeasured.",
        unknowns: [
          "The owner reference does not establish a billed customer or host account identity.",
          "The list uses the last stored snapshot without a provider-reported timestamp.",
          "The host determines which Admin actor and organization scopes may open this route.",
          "No browser capture measures the adjacent 320/321 CSS-pixel boundary."
        ],
        state_matrix: [
          state(
            "default",
            true,
            "The production list shows deterministic stored accounts through the existing ConnectAccountsLive renderer.",
            @list_live,
            @page_story
          ),
          state(
            "first_run_empty",
            true,
            "An organization scope with no local connected-account rows uses the source first-run empty state.",
            @list_live,
            @page_story
          ),
          state(
            "queue_empty",
            true,
            "A ready-only scope yields no rows in the source needs-attention lens.",
            @list_live,
            @page_story
          ),
          state(
            "filtered_empty",
            true,
            "A source-supported search term with no matches uses the filtered empty state.",
            @list_live,
            @page_story
          ),
          state(
            "loading",
            true,
            "The existing test-only loading fixture renders the DataTable skeleton without changing the mounted loading lifecycle.",
            @list_live,
            @page_story
          ),
          state(
            "stale_unknown",
            true,
            "Missing stored readiness fields render the production Unavailable fallback; no provider report time is implied.",
            @list_live,
            @page_story
          ),
          state(
            "boundary",
            true,
            "A missing email and a deauthorized record exercise the source's identity and timestamp boundaries.",
            @list_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "Long Unicode and hostile-looking account values pass through the existing HEEx renderer and are escaped.",
            @list_live,
            @page_story
          ),
          state(
            "duplicate_labels",
            true,
            "Two records with one email remain distinct by their connected-account IDs and detail destinations.",
            @list_live,
            @page_story
          ),
          state(
            "failure",
            false,
            "Not applicable: render/1 has no query-failure assign or failure markup; the mounted DataTable owns read failure handling.",
            @list_live,
            @page_story
          ),
          state(
            "permission_disabled",
            false,
            "Not applicable: the host route and mount own authentication and scope authorization; this static renderer has no permission or disabled state.",
            @router,
            @page_story
          ),
          state(
            "responsive",
            false,
            "Not applicable to static HTML: adjacent 320/321 CSS-pixel layout requires browser viewport evidence.",
            @list_live,
            @page_story
          )
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.ConnectAccountsLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios",
        state_dimensions: %{
          "loading" => "loading",
          "empty" =>
            "first_run_empty, queue_empty, and filtered_empty use the renderer's real empty contracts",
          "permission_disabled" =>
            "Not applicable: the host route and mount own authentication and scope authorization; render/1 has no permission or disabled state.",
          "failure" =>
            "Not applicable: this renderer has no query-failure assign; the mounted DataTable owns read failures.",
          "success" => "default",
          "unknown_stale_evidence" =>
            "stale_unknown renders missing stored readiness fields as Unavailable; no provider freshness timestamp exists.",
          "boundary" => "boundary",
          "long_content" => "long_content",
          "duplicate_display_labels" =>
            "duplicate_labels keeps two account IDs and destinations distinct despite one email label.",
          "responsive" =>
            "Not measurable in static HTML: 320/321 CSS px remains a browser viewport check."
        },
        supported_controls: [
          control(
            "data_table_filter",
            "Search and submit the source-supported Connect filters",
            @list_live,
            "handle_event/3 and connect_filter_fields/1"
          ),
          control(
            "account_detail_link",
            "Open the selected connected-account detail and preserve the supported list return path",
            @list_live,
            "account_link/5"
          ),
          control(
            "copy_connected_account_id",
            "Copy the connected-account identifier",
            @list_live,
            "IdBadge inside account_link/5"
          )
        ],
        excluded_controls: [
          exclusion(
            "create_or_onboard_account",
            "No Connect account creation or onboarding action is rendered in this Admin screen.",
            @list_live
          ),
          exclusion(
            "deauthorize_or_disconnect",
            "No collection-level mutation or disconnect handler is rendered; stored deauthorization is shown as a provider observation.",
            @list_live
          )
        ],
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: adversarial_fixtures()
      }
    end

    defp detail_entry do
      router =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/connect/:id\", ConnectAccountLive, :show)"
        )

      renderer =
        source_ref("Current repository behavior", @detail_live, "ConnectAccountLive.render/1")

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: #{@detail_id}"
        )

      %{
        id: @detail_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [router, renderer, scenario],
        route_keys: ["/connect/:id"],
        nav_keys: ["/connect"],
        section_anchors: [
          "section.connected-account.identity",
          "section.connected-account.capabilities-requirements",
          "section.connected-account.fee-policy",
          "section.connected-account.action-review",
          "section.connected-account.related-events",
          "section.connected-account.activity",
          "section.connected-account.raw-data",
          "section.connected-account.return"
        ],
        registry_refs: [
          "group:page-header-actions-breadcrumbs",
          "group:detail-header-metadata-actions"
        ],
        audience:
          "Admin billing operator reviewing one connected-account record; actor and authorization remain host-owned.",
        job:
          "Check the selected account's stored identity, readiness, capabilities, requirements, local fee policy, and related event evidence.",
        workflow: [
          "Open a connected-account record from the scoped Connect list",
          "Compare the account identity and owner reference",
          "Review the last stored provider status, capabilities, and requirements",
          "Review the local platform fee policy and supported override action",
          "Inspect activity or raw local payload only when it answers an evidence question",
          "Return through the validated Connect destination"
        ],
        domain_language: [
          "connected account",
          "owner reference",
          "last stored Stripe snapshot",
          "capabilities",
          "requirements",
          "local platform fee override",
          "activity",
          "raw data"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "ConnectAccountLive renders local account identity, stored provider observations, capability/requirement fields, effective local fee policy, related events, lazy activity, and raw payload.",
            "high for current renderer facts",
            [router, renderer],
            "Provider values may be stale; the page says it does not track when Stripe last reported them."
          ),
          evidence(
            "Current repository behavior",
            "The detail loader checks the connected-account record against the current owner scope; a platform-fee override is reloaded, reviewed, guarded by fresh step-up, and saved to local account data with an audit event.",
            "high for the server-side source contract",
            [
              source_ref(
                "Current repository behavior",
                @detail_live,
                "load_account/2, execute_override_save/2, step_up_action/1, record_override_update/3"
              )
            ],
            "A static render does not exercise scope authorization, step-up, optimistic locking, persistence, or audit dispatch."
          ),
          evidence(
            "Synthetic demo scenario",
            "The adapter supplies a local account fixture and deterministic assigns to the existing production renderer.",
            "high for static output",
            [scenario, renderer],
            "The fixture cannot prove the current actor, billed customer, provider response, or persisted outcome."
          )
        ],
        confidence:
          "High for source and renderer behavior; current provider freshness, host actor authorization, and operator comprehension are not established by a static story.",
        unknowns: [
          "The account owner_type/owner_id is not proof of a billed customer or application tenant.",
          "Current Admin actor and host policy are absent from static fixtures.",
          "Capability, requirement, charges, payouts, and onboarding values are the last locally stored provider snapshot with no displayed report time.",
          "An action result in a static fixture does not prove persistence or provider completion."
        ],
        state_matrix: [
          state(
            "default",
            true,
            "A resolved deterministic record renders through the existing ConnectAccountLive page; lazy activity and JSON remain in their source-owned unloaded state.",
            @detail_live,
            @page_story
          ),
          state(
            "review_override",
            true,
            "The source-supported local override drawer is shown for review; no event, step-up, write, or provider call is submitted.",
            @detail_live,
            @page_story
          ),
          state(
            "stale_unknown",
            true,
            "Missing local provider fields render the source Unavailable fallback and visible freshness note.",
            @detail_live,
            @page_story
          ),
          state(
            "boundary",
            true,
            "Missing account contact fields and absent stored observation fields render source fallbacks; readiness columns remain schema-required booleans.",
            @detail_live,
            @page_story
          ),
          state(
            "owner_identity_unknown",
            true,
            "A platform-scope fixture with nil owner_type/owner_id displays the production owner fallback without resolving a billed customer.",
            @detail_live,
            @page_story
          ),
          state(
            "long_content",
            true,
            "Long Unicode and hostile-looking identity and payload values are escaped by the existing HEEx renderer.",
            @detail_live,
            @page_story
          ),
          state(
            "loading",
            false,
            "Not applicable after render/1 receives a resolved record; mount owns loading and no detail loading assign exists.",
            @detail_live,
            @page_story
          ),
          state(
            "empty",
            false,
            "Not applicable: a missing account ID is redirected to /connect by the source mount rather than rendered as an empty detail.",
            @detail_live,
            @page_story
          ),
          state(
            "permission_disabled",
            false,
            "Not applicable: load_account/2 and the host mount enforce scope before this resolved-record renderer; no permission or disabled page is rendered.",
            @detail_live,
            @page_story
          ),
          state(
            "failure",
            false,
            "Not applicable: missing or out-of-scope records are redirected at mount; render/1 has no read-failure state.",
            @detail_live,
            @page_story
          ),
          state(
            "duplicate_labels",
            false,
            "Not applicable: detail selection is by one stable local account ID; duplicate list labels are covered by the collection story.",
            @detail_live,
            @page_story
          ),
          state(
            "responsive",
            false,
            "Not applicable to static HTML: adjacent 320/321 CSS-pixel layout requires browser viewport evidence.",
            @detail_live,
            @page_story
          )
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.ConnectAccountLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios",
        state_dimensions: %{
          "loading" =>
            "Not applicable: mount resolves the record before render/1; the detail renderer has no loading assign.",
          "empty" =>
            "Not applicable: a missing record redirects to /connect instead of rendering an empty detail.",
          "permission_disabled" =>
            "Not applicable: the host mount and load_account/2 enforce scope; the renderer has no permission or disabled state.",
          "failure" =>
            "Not applicable: missing or out-of-scope records redirect at mount; render/1 has no failure page.",
          "success" => "default",
          "unknown_stale_evidence" =>
            "stale_unknown renders missing stored fields as Unavailable; the source states there is no provider report timestamp.",
          "boundary" =>
            "boundary exercises missing contact and stored observation fields through the renderer; readiness columns are schema-required booleans.",
          "long_content" => "long_content",
          "duplicate_display_labels" =>
            "Not applicable: a detail screen is selected by a stable account ID; duplicate display labels belong to the collection.",
          "responsive" =>
            "Not measurable in static HTML: 320/321 CSS px remains a browser viewport check."
        },
        supported_controls: [
          control(
            "open_override_drawer",
            "Review the local platform fee override for this account",
            @detail_live,
            "handle_event/3 and data-ax-primary-action"
          ),
          control(
            "validate_override",
            "Preview a proposed local fee override without persistence",
            @detail_live,
            "override_drawer_form/1 phx-change"
          ),
          control(
            "save_override",
            "Save a reviewed local platform fee override after a fresh step-up check",
            @detail_live,
            "handle_event/3, StepUp.require_fresh/3, execute_override_save/2"
          ),
          control(
            "cancel_override_drawer",
            "Dismiss the local override review",
            @detail_live,
            "handle_event/3"
          ),
          control(
            "load_activity",
            "Load up to 25 account-scoped local events",
            @detail_live,
            "handle_event/3 and timeline_events/1"
          ),
          control(
            "load_raw_json",
            "Reveal this record's local payload",
            @detail_live,
            "handle_event/3 and raw_payload/1"
          ),
          control(
            "step_up_submit",
            "Submit the host-provided step-up challenge when present",
            @detail_live,
            "handle_event/3"
          ),
          control(
            "step_up_escape",
            "Dismiss a pending challenge with Escape",
            @detail_live,
            "phx-window-keydown and handle_event/3"
          ),
          control(
            "step_up_dismiss",
            "Dismiss a pending challenge when the modal offers it",
            @detail_live,
            "handle_event/3"
          )
        ],
        excluded_controls: [
          exclusion(
            "change_provider_capabilities",
            "Capability and requirement fields are stored observations; this page exposes no provider capability mutation.",
            @detail_live
          ),
          exclusion(
            "disconnect_or_deauthorize",
            "No disconnect or deauthorization event is rendered or handled on this page.",
            @detail_live
          ),
          exclusion(
            "submit_static_story_actions",
            "Story rendering never submits LiveView events, runs step-up, writes local data, or contacts Stripe.",
            @scenario_path
          )
        ],
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: adversarial_fixtures()
      }
    end

    defp flow_entry do
      source =
        source_ref(
          "Current repository behavior",
          @detail_live,
          "render/1 actions, event handlers, and handle_params/3 return destination"
        )

      journey =
        source_ref("Phase 255 journey evidence", @phase_255, "Unknowns and validation triggers")

      %{
        id: @flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [source, journey],
        route_keys: ["/connect", "/connect/:id"],
        nav_keys: ["/connect"],
        section_anchors: [],
        registry_refs: [],
        audience: "Admin billing operator; connected-account job priority remains a hypothesis.",
        job:
          "Identify a connected account, inspect only its stored evidence, decide whether the supported local fee-policy review is warranted, and return to the same scoped results.",
        workflow: [
          "Enter through /connect",
          "Confirm the selected connected-account ID and current host scope",
          "Compare stored provider observations with local policy",
          "Review a supported local override only when needed and authorized",
          "Report the result with source and freshness limits",
          "Return to Connect with the validated list context"
        ],
        domain_language: [
          "connected account",
          "provider snapshot",
          "current Admin",
          "account owner",
          "platform fee override",
          "local event"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The production list and detail renderers share the same connected-account route, and the detail page validates its return destination against the current owner scope.",
            "high for source composition",
            [
              source_ref(
                "Current repository behavior",
                @router,
                "live routes /connect and /connect/:id"
              ),
              source
            ],
            "The static composition cannot prove mounted scope continuity or authorization."
          ),
          evidence(
            "Current repository behavior",
            "The only fee mutation on this page updates the local platform-fee override after fresh target review and step-up; provider capabilities and onboarding requirements are read-only here.",
            "high for handler contract",
            [source],
            "The flow story does not execute the mutation, step-up, event, or audit."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 supports treating evidence, actor, billed entity, uncertainty, and return context as explicit journey questions, but does not validate this connected-account workflow's prevalence.",
            "high for evidence boundary; low for task prevalence",
            [journey],
            "Connected-account operator comprehension remains unmeasured."
          )
        ],
        confidence:
          "High for source-backed route and action boundaries; low for workflow prevalence; actor identity and operator comprehension are unmeasured.",
        unknowns: [
          "The current Admin actor, billed customer, provider freshness, and authorization outcome cannot be inferred from this static composition.",
          "No adopter evidence establishes whether the connected-account flow matches a common support task.",
          "A static return path does not prove mounted scope preservation."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "Ordered collection and detail compositions use existing production renderers and show a bounded return destination.",
            @detail_live,
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.ConnectedAccounts.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios",
        responsive_boundaries: responsive_boundaries(),
        flow_contract: %{
          actor_roles: %{
            actor:
              "Host-authenticated Admin actor; static story identity is synthetic and has no authority.",
            billed_customer: "Not represented by the connected-account record.",
            billed_owner:
              "owner_type/owner_id may be absent; when present it is only a local reference and does not establish billed identity or host scope.",
            current_admin:
              "Resolved by the host mount and authorization policy; unknown in this static story.",
            event_actor: "Unknown unless a separate local event records an actor."
          },
          scope:
            "The current Admin's host-owned global or organization scope and the exact selected ConnectAccount ID; do not infer billed-customer scope from account owner fields.",
          evidence:
            "The render shows local account fields and the last stored Stripe snapshot. It does not track Stripe report time, current authorization, or provider completion.",
          decisions: [
            "Verify the connected-account identifier and current host scope before interpreting its owner reference.",
            "Keep stored charges, payouts, onboarding, capabilities, and requirements separate from local fee policy and from billed-customer identity.",
            "Change a local fee override only when the current source action is available, the target is freshly reloaded, and host step-up succeeds.",
            "If fields are missing or stale, report them as unknown and use the responsible provider/host evidence path; do not infer readiness."
          ],
          steps: [
            %{
              id: "connected-account-entry",
              order: 1,
              entry_id: @collection_id,
              state: "default",
              decision: "Find the intended connected account in the current Connect list scope.",
              action:
                "Use the source-supported search, filter, attention/all lens, or account link.",
              outcome:
                "A local account row is identified by its connected-account ID and owner reference.",
              recovery:
                "If no row matches, preserve the current filters and scope; do not widen organization scope.",
              evidence: "ConnectAccountsLive uses the local connected-account projection."
            },
            %{
              id: "connected-account-evidence",
              order: 2,
              entry_id: @detail_id,
              state: "default",
              decision:
                "Compare account identity, stored provider observations, capabilities, requirements, and local fee policy.",
              action:
                "Inspect current rendered fields; request activity or raw local data only when useful.",
              outcome:
                "Known stored facts stay distinct from unknown billed identity and from current Stripe state.",
              recovery:
                "Use the host/provider evidence owner for missing or stale observations; static story examples confer no authority.",
              evidence:
                "ConnectAccountLive explicitly limits freshness and separates provider snapshot from local override."
            },
            %{
              id: "connected-account-review-override",
              order: 3,
              entry_id: @detail_id,
              state: "review_override",
              decision:
                "Decide whether the source-supported local platform-fee override needs review.",
              action:
                "Open the local review drawer and inspect its preview; do not submit the static story action.",
              outcome:
                "The story shows existing review controls without claiming a saved result or provider change.",
              recovery:
                "Cancel the review or follow the mounted host's fresh-target and step-up checks before any real save.",
              evidence:
                "ConnectAccountLive owns the local fee preview, save handler, fresh-target check, step-up gate, and audit event."
            },
            %{
              id: "connected-account-return",
              order: 4,
              entry_id: @collection_id,
              state: "default",
              decision: "Return to the same Connect results context.",
              action: "Use the validated Connect destination represented by the flow link.",
              outcome:
                "The static return target matches the collection story's all-accounts scope.",
              recovery:
                "If a real destination fails or scope changes, let the host route recompute its authorized destination.",
              evidence:
                "The source detail handler validates return parameters against the current OwnerScope."
            }
          ],
          recovery:
            "If the record is missing or no longer in scope, the production mount returns to Connect. If provider observations are absent or stale, retain Unknown and consult the responsible host/provider evidence. A static flow does not submit a fee override or claim its result.",
          return_context: %{
            entry_id: @collection_id,
            href: "/pages/connected_accounts?tab=collection_default",
            source_href: "/billing/connect?org=storybook-connected-accounts&view=all",
            label: "Return to Connect results in the same story scope"
          }
        }
      }
    end

    defp sections do
      [
        section(
          "section.connected-accounts.queue",
          "Connected-account queue",
          "Review the stored account list in the current owner scope and open the intended account.",
          @list_live,
          "render/1: DataTable id=connect-accounts"
        ),
        section(
          "section.connected-accounts.filters",
          "Search, filters, and attention lens",
          "Narrow by connected-account ID, email, owner ID, type, stored charges/payouts/onboarding values, or local deauthorization status.",
          @list_live,
          "connect_filter_fields/1 and ConnectAccountsLive.handle_event(data_table_filter)"
        ),
        section(
          "section.connected-accounts.identity",
          "Connected-account identity and owner reference",
          "Keep the Stripe connected-account ID and local owner_type/owner_id distinct from the billed customer and Admin actor.",
          @list_live,
          "account_link/5 and owner_summary/1"
        ),
        section(
          "section.connected-accounts.readiness",
          "Stored readiness and local override",
          "Read last stored Stripe observations separately from the local platform-fee override and list count summaries.",
          @list_live,
          "readiness_summary/2 and override_summary/2"
        ),
        section(
          "section.connected-account.identity",
          "Account identity and status",
          "Identify the selected local ConnectAccount record and the last stored provider status.",
          @detail_live,
          "Detail.summary_card in render/1"
        ),
        section(
          "section.connected-account.capabilities-requirements",
          "Capabilities and requirements",
          "Inspect stored provider capability and requirement fields without calling them current provider state.",
          @detail_live,
          "data-ax-drill-section=capabilities-requirements and capability_requirement_fields/1"
        ),
        section(
          "section.connected-account.fee-policy",
          "Effective platform fee policy",
          "Compare the locally stored override, default policy, preview amount, and computed fee.",
          @detail_live,
          "data-ax-drill-section=platform-fee-policy and platform_fee_policy_fields/3"
        ),
        section(
          "section.connected-account.action-review",
          "Local fee override review",
          "Review and preview the supported local override; save is gated by fresh target review and step-up.",
          @detail_live,
          "data-ax-action-band; handle_event(save_override); execute_override_save/2"
        ),
        section(
          "section.connected-account.related-events",
          "Related local events",
          "Open the ConnectAccount-filtered event destination for this exact local record.",
          @detail_live,
          "related_items/3 and maybe_add_events_row/4"
        ),
        section(
          "section.connected-account.activity",
          "Lazy local activity",
          "Load the bounded local timeline only when event evidence is relevant.",
          @detail_live,
          "data-ax-lazy-activity and handle_event(load_activity)"
        ),
        section(
          "section.connected-account.raw-data",
          "Stored local payload",
          "Reveal the local account payload only when the summary leaves an evidence question.",
          @detail_live,
          "data-ax-lazy-json and handle_event(load_raw_json)"
        ),
        section(
          "section.connected-account.return",
          "Return to Connect results",
          "Return through the validated Connect destination while preserving the current host scope.",
          @detail_live,
          "handle_params/3 return_destination"
        )
      ]
    end

    defp ownership do
      %{
        billed_customer: "Not represented by a connected-account record or static story.",
        billed_owner:
          "owner_type/owner_id is a local connected-account owner reference; it does not prove the billed customer or host tenant.",
        current_admin:
          "Resolved by host authentication and scope at mount; unknown in static rendering.",
        event_actor: "Unknown unless a separate local event identifies the actor."
      }
    end

    defp responsive_boundaries do
      %{
        widths_css_px: [320, 321],
        meaning:
          "Adjacent CSS-pixel widths are recorded for a browser check; static story rendering does not measure viewport behavior."
      }
    end

    defp adversarial_fixtures do
      %{
        owner_identity:
          "owner_type/owner_id may be absent on the ownerless detail fixture; a present owner reference still does not establish billed customer identity",
        unicode: "顧客🧾",
        hostile_text: "<script>phase256-connected-account</script>",
        long_account_id: "acct_" <> String.duplicate("顧客🧾-", 14),
        duplicate_labels: "distinct account IDs may share one display email"
      }
    end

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
      %{
        id: id,
        parent_id: @area_id,
        label: label,
        audience: "Admin billing operator; job priority unvalidated",
        job: job,
        source_ref: source_ref("Current repository behavior", source_path, locator),
        anchor: id,
        source_anchor: locator,
        story: @area_story
      }
    end

    defp control(event, label, path, locator),
      do: %{
        event: event,
        label: label,
        source_refs: [source_ref("Current repository behavior", path, locator)]
      }

    defp exclusion(event, reason, path),
      do: %{
        event: event,
        reason: reason,
        source_refs: [
          source_ref("Current repository behavior", path, "render/1 and supported handlers")
        ]
      }
  end
end
