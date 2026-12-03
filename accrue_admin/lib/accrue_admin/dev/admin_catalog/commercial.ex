if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.Commercial do
    @moduledoc false

    @audit_path ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
    @phase_255 ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"
    @router "accrue_admin/lib/accrue_admin/router.ex"
    @nav "accrue_admin/lib/accrue_admin/nav.ex"
    @area_story "storybook/areas/commercial.story.exs"
    @page_story "storybook/pages/commercial.story.exs"
    @flow_story "storybook/flows/commercial.story.exs"
    @scenario_path "accrue_admin/storybook/_support/admin_catalog_commercial_scenarios.ex"
    @area_id "area.commercial"
    @coupon_collection_id "screen.coupon.collection"
    @coupon_detail_id "screen.coupon.detail"
    @coupon_flow_id "flow.coupon-review"
    @promotion_code_collection_id "screen.promotion-code.collection"
    @promotion_code_detail_id "screen.promotion-code.detail"
    @promotion_code_flow_id "flow.promotion-code-review"

    @doc "Returns the commercial area records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [
        area_entry(),
        coupon_collection_entry(),
        coupon_detail_entry(),
        coupon_flow_entry(),
        promotion_code_collection_entry(),
        promotion_code_detail_entry(),
        promotion_code_flow_entry()
      ]
    end

    defp area_entry do
      sections = coupon_sections() ++ promotion_code_sections()
      nav = source_ref("Current repository behavior", @nav, "items/3: Coupons destination")

      router =
        source_ref(
          "Current repository behavior",
          @router,
          "live routes for /coupons and /promotion-codes"
        )

      phase_255 =
        source_ref("Phase 255 journey evidence", @phase_255, "Unknowns and validation triggers")

      %{
        id: @area_id,
        tier: "Area",
        parent_id: nil,
        source_refs: [nav, router, phase_255],
        route_keys: [],
        nav_keys: ["/coupons", "/promotion-codes"],
        section_anchors: Enum.map(sections, & &1.id),
        section_records: sections,
        registry_refs: [
          "group:table-empty-loading-error-pagination",
          "group:toolbar-search-filter-sort",
          "group:detail-header-metadata-actions",
          "group:tabs-subviews"
        ],
        audience:
          "Admin billing operator; commercial-job priority and role are inferred, not adopter-validated",
        job:
          "Review stored coupon terms and customer-facing promotion-code state when a billing question needs that context.",
        workflow: [
          "Open the coupon queue and choose a source-matching definition",
          "Compare the stored discount, validity, duration, expiry, and redemption fields",
          "Follow a related promotion code or review its own activity, eligibility, limits, and expiry",
          "Return to the source-matching results without treating a static example as an authorized action"
        ],
        domain_language: [
          "coupon",
          "discount",
          "validity",
          "redeem by",
          "redemptions",
          "promotion code"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The Admin navigation and router expose coupon and promotion-code collection and detail surfaces. Their renderers show the locally stored coupon and code projections and the recorded parent relationship.",
            "high for mounted route and rendered projection",
            [
              nav,
              router,
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
                "render/1 coupon offer summary"
              )
            ],
            "Repository behavior does not establish commercial-job frequency, priorities, authority, freshness, or comprehension."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 selects a questioned-charge support journey; it does not validate coupon or promotion-code job prevalence.",
            "high for the documented boundary; coupon-job confidence remains low",
            [phase_255],
            "No coupon or promotion-code adopter interview, support-case sample, or operator-comprehension evidence is present."
          )
        ],
        confidence:
          "High for route and renderer facts; low for commercial-job priority; operator comprehension and adopter preference are unmeasured.",
        unknowns: [
          "Coupon-job frequency, operator role, and answer sufficiency are not established by Phase 255 or repository sources.",
          "Coupon has no owner_type or owner_id field; the host identity for any billed owner is unknown.",
          "PromotionCode has no owner identity either; a parent coupon relation is not proof of billed-owner scope.",
          "Whether processor projections are fresh is not established by the coupon renderer.",
          "Responsive layout at adjacent 320/321 CSS px boundaries and operator comprehension remain unmeasured."
        ],
        state_matrix: [
          state(
            "catalog",
            true,
            "The Area story links the coupon queue, detail, and source-backed review flow.",
            @nav,
            @area_story
          )
        ],
        story_refs: [@area_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Areas.Commercial.render/1",
        scenario_provider: "AccrueAdmin.Dev.AdminCatalog.Commercial"
      }
    end

    defp coupon_collection_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/coupons\", CouponsLive, :index)"
        )

      nav = source_ref("Current repository behavior", @nav, "items/3: /coupons destination")

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
          "CouponsLive.render/1"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: screen.coupon.collection"
        )

      %{
        id: @coupon_collection_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, nav, renderer, scenario],
        route_keys: ["/coupons"],
        nav_keys: ["/coupons"],
        section_anchors: Enum.take(Enum.map(coupon_sections(), & &1.id), 3),
        registry_refs: [
          "group:table-empty-loading-error-pagination",
          "group:toolbar-search-filter-sort"
        ],
        audience:
          "Admin operator reviewing a stored coupon projection; the role is inferred from the Admin surface.",
        job:
          "Find a coupon by its stored name or processor ID and compare its displayed validity and discount fields.",
        workflow: [
          "Open the coupon list",
          "Search or filter by the fields the source supports",
          "Open a matching coupon detail",
          "Return to the same list context"
        ],
        domain_language: ["coupon", "valid", "invalid", "discount", "redeem by", "redemptions"],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "CouponsLive renders the routed list, validity lens, search filter, discount/date/redemption columns, and detail links.",
            "high",
            [route, nav, renderer],
            "A static renderer call does not establish mounted host authorization or that a coupon belongs to the synthetic URL scope."
          ),
          evidence(
            "Synthetic demo scenario",
            "The catalog state adapter supplies TestRepo coupon rows to CouponsLive.render/1 without mounting or submitting events.",
            "high for static output",
            [scenario, renderer],
            "Synthetic rows do not establish live provider state, terms, or freshness."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 does not establish the prevalence or priority of coupon-list work.",
            "low for job priority",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Unknowns and validation triggers"
              )
            ],
            "The coupon task remains a hypothesis until attributable adopter or support evidence exists."
          )
        ],
        confidence:
          "High for list source and renderer; low for job priority; freshness, authorization and operator comprehension are unknown.",
        unknowns: [
          "The current source does not expose a coupon-owner identity in the list row.",
          "No browser viewport evidence at 320/321 CSS px was generated by this static story.",
          "No adopter evidence establishes which coupon fields operators need first."
        ],
        state_matrix: coupon_collection_states(renderer.path),
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.CouponsLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios",
        state_dimensions: %{
          "loading" => "loading",
          "empty" =>
            "queue_empty or filtered_empty; the empty result follows the rendered validity/search filter",
          "permission" =>
            "not represented by render/1; the host-owned mount and route gate authorization",
          "failure" =>
            "not represented by the list renderer; no database-failure assigns or markup are added",
          "success" => "default",
          "unknown" => "unknown projection values use the existing renderer fallbacks",
          "stale_evidence" => "not represented; CouponsLive exposes no source-freshness state",
          "boundary" => "boundary",
          "long_content" => "long_content",
          "duplicate_labels" => "duplicate_labels"
        },
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: adversarial_fixtures(),
        supported_controls: [
          control(
            "data_table_filter",
            "Search and filter coupon rows",
            "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
            "handle_event/3"
          ),
          control(
            "coupon_detail_link",
            "Open the selected coupon detail",
            "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
            "coupon_link/5"
          ),
          control(
            "promotion_codes_destination",
            "Open the promotion-code list",
            "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
            "render/1 description link"
          )
        ],
        excluded_controls: [
          exclusion(
            "create_coupon",
            "The coupon list has no create control or creation handler.",
            renderer.path
          ),
          exclusion(
            "update_coupon",
            "The coupon detail is a read-only stored projection with no update handler.",
            "accrue_admin/lib/accrue_admin/live/coupon_live.ex"
          ),
          exclusion(
            "archive_coupon",
            "No archive or delete control/handler is rendered for coupons.",
            "accrue_admin/lib/accrue_admin/live/coupon_live.ex"
          ),
          exclusion(
            "provider_mutation",
            "Static scenarios do not create provider sessions or submit mutations.",
            @scenario_path
          )
        ]
      }
    end

    defp coupon_detail_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/coupons/:id\", CouponLive, :show)"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "CouponLive.render/1"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: screen.coupon.detail"
        )

      %{
        id: @coupon_detail_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, renderer, scenario],
        route_keys: ["/coupons/:id"],
        nav_keys: [],
        section_anchors: Enum.drop(Enum.map(coupon_sections(), & &1.id), 3),
        registry_refs: ["group:detail-header-metadata-actions", "group:tabs-subviews"],
        audience:
          "Admin operator reviewing a coupon definition and its stored promotion-code relationships; role remains unvalidated.",
        job:
          "Understand the stored coupon terms, expiry, redemption boundaries, and locally related codes before returning to results.",
        workflow: [
          "Open a coupon from the list or a source-linked route",
          "Review summary facts and parent/child relationships",
          "Open coupon events from a global Admin view if the customer needs a record of the change",
          "Return through the validated list destination"
        ],
        domain_language: [
          "coupon",
          "discount",
          "duration",
          "redeem by",
          "redemption limit",
          "promotion code",
          "coupon ID"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "CouponLive renders the read-only coupon projection, linked promotion codes, an empty code state, and a retryable unavailable state.",
            "high for rendered behavior",
            [route, renderer],
            "The record does not contain an owner identity and the renderer does not establish provider freshness or mounted authorization."
          ),
          evidence(
            "Synthetic demo scenario",
            "The story supplies deterministic coupon and related-code assigns to CouponLive.render/1.",
            "high for static output",
            [scenario, renderer],
            "The fixture represents stored billing records from a local review database."
          ),
          evidence(
            "Phase 255 journey evidence",
            "The Phase 255 Admin map makes exact target, stored facts, conditional evidence, supported next step, and return context explicit for questioned-charge support; it does not validate coupon-job priority.",
            "high for the adjacent sequence; low for coupon-specific need",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Admin answer and content priorities"
              )
            ],
            "This is a bounded ordering analogy, not evidence of coupon operator comprehension or frequency."
          )
        ],
        confidence:
          "High for source-backed fields and read-only boundary; low for coupon-job priority; freshness, owner identity, and operator comprehension remain unknown.",
        unknowns: [
          "The host identity for any billed owner is unavailable because Coupon has no owner fields.",
          "A local projection may be stale; the page does not label its freshness.",
          "No evidence establishes whether coupon restrictions not recorded in the schema exist at the provider."
        ],
        state_matrix: coupon_detail_states(renderer.path),
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.CouponLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios",
        state_dimensions: %{
          "loading" =>
            "not applicable: the detail renderer receives an already resolved record or read-unavailable state",
          "empty" => "no_promotion_codes",
          "permission" => "not represented by render/1; the host-owned mount gate decides access",
          "failure" => "read_unavailable",
          "success" => "default is a stored read, not a mutation success",
          "unknown" => "missing_evidence",
          "stale_evidence" =>
            "not represented: no stale marker or freshness contract exists in this renderer",
          "boundary" => "boundary",
          "long_content" => "long_content",
          "disabled_controls" => "no record mutation controls are rendered"
        },
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: adversarial_fixtures(),
        supported_controls: [
          control(
            "retry_read",
            "Retry an unavailable coupon read",
            renderer.path,
            "handle_event/3"
          ),
          control(
            "promotion_code_link",
            "Open a related stored promotion code",
            renderer.path,
            "render/1 promotion-codes drill section"
          ),
          control(
            "coupon_events_link",
            "Find audit events for this coupon in the global Admin view",
            renderer.path,
            "coupon_events_path/3"
          )
        ],
        excluded_controls: [
          exclusion(
            "edit_coupon",
            "No coupon edit form or handler exists on this detail renderer.",
            renderer.path
          ),
          exclusion(
            "archive_coupon",
            "No archive or delete action is rendered or handled.",
            renderer.path
          ),
          exclusion(
            "authorize_scope",
            "The host-owned route/mount enforces access; static render assigns do not authorize a person.",
            @router
          ),
          exclusion(
            "coupon_events_link_in_organization_scope",
            "The organization-scoped Audit Events query does not match Coupon subjects.",
            "accrue_admin/lib/accrue_admin/queries/events.ex"
          )
        ]
      }
    end

    defp coupon_flow_entry do
      source =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "render/1 and handle_params/3"
        )

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "Admin answer and content priorities"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @flow_story,
          "coupon-review ordered production compositions"
        )

      %{
        id: @coupon_flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [source, journey, scenario],
        route_keys: ["/coupons", "/coupons/:id"],
        nav_keys: ["/coupons"],
        section_anchors: [
          "section.commercial.coupons.work-queue",
          "section.commercial.coupon.terms"
        ],
        registry_refs: [],
        audience:
          "Admin billing operator; the coupon review job remains a repository-derived hypothesis.",
        job:
          "Answer whether a customer can still use a coupon and how long its discount applies after use.",
        workflow: [
          "Enter through the coupon list",
          "Find the coupon and check its status in the list",
          "Open the coupon to confirm the duration and discount amount"
        ],
        domain_language: [
          "coupon",
          "discount",
          "promotion code",
          "duration"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The story shows the coupon status in the list and its discount terms in detail.",
            "high for static composition",
            [source, scenario],
            "The flow does not mount authentication, revalidate scope, dispatch an action, or establish provider state."
          ),
          evidence(
            "Phase 255 journey evidence",
            "The Phase 255 questioned-charge map gives a source-backed ordered-evidence pattern, while coupon-specific priority remains unvalidated.",
            "medium for sequence analogy; low for coupon-job claim",
            [journey],
            "No coupon user study or support-case evidence is claimed."
          )
        ],
        confidence:
          "High for route and composition links; low for coupon workflow prevalence; operator comprehension is unmeasured.",
        unknowns: [
          "Whether this flow matches a common operator task is unmeasured.",
          "The host's live identity, organization authorization, provider freshness, and event actor are not known in static composition."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The flow opens Coupons, finds the matching offer, and ends on the terms needed to answer the customer.",
            source.path,
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.Commercial.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios",
        responsive_boundaries: responsive_boundaries(),
        flow_contract: %{
          steps: [
            %{
              id: "coupon-browse",
              order: 1,
              entry_id: @coupon_collection_id,
              state: "browse",
              decision: "Open Coupons in the sidebar to see the valid coupon list."
            },
            %{
              id: "coupon-entry",
              order: 2,
              entry_id: @coupon_collection_id,
              state: "default",
              decision:
                "Read the coupon’s status in the results and open it to check the discount duration."
            },
            %{
              id: "coupon-review",
              order: 3,
              entry_id: @coupon_detail_id,
              state: "default",
              decision: "Confirm how long the discount lasts after it’s applied."
            }
          ],
          actor_roles: %{
            actor: "Admin operator inferred from the route; not validated with an adopter",
            billed_customer: "not identified by the Coupon record or this scenario",
            billed_owner: "Coupon has no owner_type/owner_id; host identity is unknown",
            current_admin: "synthetic story actor; mounted authorization is unverified",
            event_actor: "unknown; no event evidence is included"
          },
          scope:
            "The story's organization scope is a navigation fixture only; it does not establish that a global coupon projection belongs to that organization or authorize access.",
          evidence:
            "Use only the local Coupon and PromotionCode projection fields; their provider freshness and unrecorded restrictions remain unknown.",
          decisions: [
            "Match the definition by its stored name or processor ID",
            "Keep coupon terms distinct from customer-facing promotion-code eligibility",
            "Treat missing values as unknown rather than infer provider restrictions"
          ],
          outcomes: [
            "Support staff can answer whether the coupon is valid and how long the discount lasts.",
            "Record unavailable remains unknown until a read succeeds"
          ],
          recovery:
            "Retry only the read-unavailable state. For missing or stale provider facts, consult the host/processor source; this static story does not retry reads or provider operations.",
          return_context: %{
            entry_id: @coupon_collection_id,
            href: "/pages/commercial?tab=coupon_collection_default"
          },
          controls: [
            %{
              screen_id: @coupon_collection_id,
              event: "data_table_filter",
              source: "accrue_admin/lib/accrue_admin/live/coupons_live.ex"
            },
            %{
              screen_id: @coupon_detail_id,
              event: "retry_read",
              source: "accrue_admin/lib/accrue_admin/live/coupon_live.ex"
            }
          ]
        }
      }
    end

    defp promotion_code_collection_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/promotion-codes\", PromotionCodesLive, :index)"
        )

      nav =
        source_ref("Current repository behavior", @nav, "items/3: /promotion-codes destination")

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex",
          "PromotionCodesLive.render/1"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: screen.promotion-code.collection"
        )

      sections = promotion_code_sections()

      %{
        id: @promotion_code_collection_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, nav, renderer, scenario],
        route_keys: ["/promotion-codes"],
        nav_keys: ["/promotion-codes"],
        section_anchors: Enum.take(Enum.map(sections, & &1.id), 3),
        registry_refs: [
          "group:table-empty-loading-error-pagination",
          "group:toolbar-search-filter-sort"
        ],
        audience:
          "Admin operator reviewing customer-facing promotion codes; role is inferred from the Admin surface.",
        job:
          "Find a stored code and compare its active flag, parent coupon, expiry, and recorded redemptions.",
        workflow: [
          "Open the active-code queue or choose All codes",
          "Search by code, processor ID, or coupon name and optionally filter by exact coupon ID",
          "Open a matching code to review its own state and parent coupon projection",
          "Return to the code results with the validated filter context"
        ],
        domain_language: [
          "promotion code",
          "active",
          "coupon",
          "expires",
          "redemptions",
          "redemption limit",
          "customer restriction"
        ],
        ownership: promotion_code_ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "PromotionCodesLive renders the active lens, all-code view, supported code/processor-ID/coupon-name search, exact coupon-ID filter, status, parent coupon, expiry, and redemption columns.",
            "high for routes and rendered projection",
            [route, nav, renderer],
            "The list shows stored fields; it does not establish customer eligibility, effective provider state, authorization scope, or projection freshness."
          ),
          evidence(
            "Synthetic demo scenario",
            "The catalog adapter supplies deterministic TestRepo rows to PromotionCodesLive.render/1 without mounting or submitting filter events.",
            "high for static output",
            [scenario, renderer],
            "Synthetic code states do not establish live provider eligibility, issuance history, or customer use."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 selects questioned-charge support and does not validate promotion-code job prevalence or priority.",
            "low for this job claim",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Unknowns and validation triggers"
              )
            ],
            "No promotion-code adopter interview, support-case sample, or operator-comprehension evidence is present."
          )
        ],
        confidence:
          "High for list source and displayed fields; low for job priority, customer eligibility, freshness, and operator comprehension.",
        unknowns: [
          "PromotionCode has no billed-owner identity; the optional coupon relationship does not establish tenant ownership.",
          "The customer restriction comes from a thin data payload and may be unrecorded or incomplete.",
          "An active flag and expiry timestamp do not establish effective provider eligibility or freshness.",
          "No adopter evidence establishes which code or coupon facts operators need first."
        ],
        state_matrix: promotion_code_collection_states(renderer.path),
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.PromotionCodesLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios",
        state_dimensions: %{
          "loading" => "loading",
          "empty" =>
            "queue_empty or filtered_empty; the active filter and search remain distinct",
          "permission" =>
            "not represented by render/1; authorization belongs to the host-owned mount",
          "failure" =>
            "not represented by the collection renderer; no database-error state is fabricated",
          "success" => "default is a stored code row, not a mutation result",
          "unknown" => "missing projection values use production renderer fallbacks",
          "stale_evidence" => "not represented; the list has no source-freshness state",
          "boundary" => "boundary",
          "long_content" => "long_content",
          "duplicate_labels" =>
            "duplicate_labels uses canonically equivalent Unicode spellings and keeps distinct IDs"
        },
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: promotion_code_adversarial_fixtures(),
        supported_controls: [
          control(
            "data_table_filter",
            "Search and filter promotion-code rows",
            renderer.path,
            "handle_event/3"
          ),
          control(
            "promotion_code_detail_link",
            "Open a stored promotion code",
            renderer.path,
            "promotion_code_link/5"
          ),
          control(
            "coupon_detail_link",
            "Open the recorded parent coupon",
            renderer.path,
            "coupon_link/5 and coupon_label/1"
          )
        ],
        excluded_controls: [
          exclusion(
            "create_promotion_code",
            "The list has no creation control or handler.",
            renderer.path
          ),
          exclusion(
            "update_promotion_code",
            "The detail is read-only and has no update handler.",
            "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex"
          ),
          exclusion(
            "deactivate_promotion_code",
            "The active filter is a read lens; no deactivation control or handler is rendered.",
            renderer.path
          ),
          exclusion(
            "provider_mutation",
            "Static scenarios do not create provider sessions or submit mutations.",
            @scenario_path
          )
        ]
      }
    end

    defp promotion_code_detail_entry do
      route =
        source_ref(
          "Current repository behavior",
          @router,
          "live(\"/promotion-codes/:id\", PromotionCodeLive, :show)"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex",
          "PromotionCodeLive.render/1"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @scenario_path,
          "attributes/2 and assigns!/2: screen.promotion-code.detail"
        )

      sections = promotion_code_sections()

      %{
        id: @promotion_code_detail_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, renderer, scenario],
        route_keys: ["/promotion-codes/:id"],
        nav_keys: [],
        section_anchors: Enum.drop(Enum.map(sections, & &1.id), 3),
        registry_refs: ["group:detail-header-metadata-actions", "group:tabs-subviews"],
        audience:
          "Support staff or billing admins investigating a promotion code that did not apply at checkout.",
        job:
          "Check the code’s recorded status and terms and confirm which discount it would apply.",
        workflow: [
          "Open a code from search results or a source-linked route",
          "Check its status, redemptions, expiry, and any recorded customer restriction",
          "Confirm the linked coupon’s discount and duration"
        ],
        domain_language: [
          "promotion code",
          "active",
          "coupon",
          "expiry",
          "redemption count",
          "limit",
          "customer restriction",
          "stored projection"
        ],
        ownership: promotion_code_ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "PromotionCodeLive shows code status and redemption terms in a summary card, followed by one link to the coupon and its terms. Unlinked, missing and unverified coupon states are distinct.",
            "high for rendered fields and read-only boundary",
            [route, renderer],
            "A PromotionCode and its optional coupon do not carry billed-owner identity; static rendering does not authorize an actor or establish effective provider eligibility."
          ),
          evidence(
            "Synthetic demo scenario",
            "The story passes deterministic PromotionCode and preloaded Coupon projections to PromotionCodeLive.render/1.",
            "high for static output",
            [scenario, renderer],
            "The story does not mount the LiveView, call a provider, or verify freshness."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255's questioned-charge map provides an adjacent source-backed answer sequence but does not establish promotion-code job need or frequency.",
            "medium for sequence analogy; low for promotion-code need",
            [
              source_ref(
                "Phase 255 journey evidence",
                @phase_255,
                "Admin answer and content priorities"
              )
            ],
            "This is a bounded sequence analogy, not operator-comprehension or adopter-priority evidence."
          )
        ],
        confidence:
          "High for displayed stored fields and read-only behavior; low for job priority, customer eligibility, freshness, and operator comprehension.",
        unknowns: [
          "The host billed owner and customer identity are not represented on this record or its optional coupon.",
          "Customer restrictions are read from a thin data map and are explicitly unknown when absent.",
          "Stored active, expiry, redemption, and coupon fields may be stale relative to the provider.",
          "No evidence establishes whether the code is usable by a particular customer at checkout."
        ],
        state_matrix: promotion_code_detail_states(renderer.path),
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.PromotionCodeLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios",
        state_dimensions: %{
          "loading" =>
            "not applicable; render/1 receives a resolved record or the source's read-unavailable state",
          "empty" => "no_coupon shows the explicit unlinked-parent state",
          "permission" => "not represented by render/1; the host mount owns authorization",
          "failure" => "read_unavailable",
          "success" => "default is a stored read, not a mutation success",
          "unknown" => "missing_evidence",
          "stale_evidence" => "not represented; no freshness marker is provided",
          "boundary" => "boundary",
          "long_content" => "long_content",
          "disabled_controls" => "no record mutation controls are rendered or disabled"
        },
        responsive_boundaries: responsive_boundaries(),
        adversarial_fixtures: promotion_code_adversarial_fixtures(),
        supported_controls: [
          control(
            "retry_read",
            "Retry an unavailable code read",
            renderer.path,
            "handle_event/3"
          ),
          control(
            "parent_coupon_link",
            "Open the linked coupon when its identity is confirmed",
            renderer.path,
            "render/1 parent-coupon section"
          )
        ],
        excluded_controls: [
          exclusion(
            "edit_promotion_code",
            "No edit form or update handler exists on the detail renderer.",
            renderer.path
          ),
          exclusion(
            "deactivate_promotion_code",
            "No active-state mutation control or handler is rendered.",
            renderer.path
          ),
          exclusion(
            "authorize_scope",
            "Host-owned mount authorization is outside the static render contract.",
            @router
          )
        ]
      }
    end

    defp promotion_code_flow_entry do
      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex",
          "render/1 and handle_params/3"
        )

      journey =
        source_ref(
          "Phase 255 journey evidence",
          @phase_255,
          "Admin answer and content priorities"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          @flow_story,
          "promotion-code-review ordered production compositions"
        )

      %{
        id: @promotion_code_flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [renderer, journey, scenario],
        route_keys: ["/promotion-codes", "/promotion-codes/:id"],
        nav_keys: ["/promotion-codes"],
        section_anchors: [
          "section.commercial.promotion-codes.work-queue",
          "section.commercial.promotion-code.parent-coupon",
          "section.commercial.promotion-code.redemption-boundaries"
        ],
        registry_refs: [],
        audience:
          "Support staff answering a customer’s question about a promotion code that did not apply.",
        job:
          "Find the exact code the customer entered and check its status and the discount it points to.",
        workflow: [
          "Enter through promotion-code results",
          "Match the exact stored code",
          "Check the code’s status and confirm its linked discount"
        ],
        domain_language: [
          "promotion code",
          "coupon",
          "active",
          "redemption limit",
          "customer restriction"
        ],
        ownership: promotion_code_ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The flow composes PromotionCodesLive.render/1 and PromotionCodeLive.render/1 and ends once the code and coupon have been reviewed.",
            "high for static composition",
            [renderer, scenario],
            "The flow does not mount authentication, authorize a customer, or establish provider eligibility or freshness."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 supports a source-backed ordered-answer pattern for questioned charges, while promotion-code priority remains unvalidated.",
            "medium for sequence analogy; low for this job claim",
            [journey],
            "No code-specific user study or support-case evidence is claimed."
          )
        ],
        confidence:
          "High for source route and static composition; low for workflow prevalence and operator comprehension.",
        unknowns: [
          "Whether code review is a common operator task is unmeasured.",
          "The host actor, billed owner, customer eligibility, and provider freshness are unknown in static rendering."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The walkthrough opens the active list, finds the exact code, and ends on the detail that answers the checkout question.",
            renderer.path,
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.Commercial.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios",
        responsive_boundaries: responsive_boundaries(),
        flow_contract: %{
          steps: [
            %{
              id: "promotion-code-browse",
              order: 1,
              entry_id: @promotion_code_collection_id,
              state: "browse",
              decision: "Open Promotion codes in the sidebar to see the active code list."
            },
            %{
              id: "promotion-code-entry",
              order: 2,
              entry_id: @promotion_code_collection_id,
              state: "default",
              decision: "Search the stored code and preserve the active or all-code list lens."
            },
            %{
              id: "promotion-code-review",
              order: 3,
              entry_id: @promotion_code_detail_id,
              state: "default",
              decision:
                "Confirm ANNUAL15 is inactive and check the discount on its linked coupon."
            }
          ],
          actor_roles: %{
            actor: "Support staff in a fictional checkout investigation",
            billed_customer: "not identified by PromotionCode or its optional Coupon relation",
            billed_owner: "not represented on these records; the host identity is unknown",
            current_admin: "synthetic story actor; mounted authorization is unverified",
            event_actor: "unknown; no event evidence is included"
          },
          scope:
            "The synthetic organization is navigation context only; neither code nor coupon ownership is proven by the story.",
          evidence:
            "Use only locally stored PromotionCode and Coupon fields; their provider freshness and customer eligibility remain unknown.",
          decisions: [
            "Match the exact customer-facing code",
            "Keep code active/expiry distinct from coupon terms",
            "Treat absent limits and restrictions as unknown"
          ],
          outcomes: [
            "Stored code facts are available for review",
            "A parent coupon is linked or the source-backed no-coupon state is shown",
            "Unavailable reads remain unknown until the source succeeds"
          ],
          recovery:
            "Retry only the source read-unavailable state. Consult the host/provider for eligibility or freshness; this static story performs no retry or provider call.",
          return_context: %{
            entry_id: @promotion_code_collection_id,
            href: "/pages/commercial?tab=promotion_collection_default"
          },
          controls: [
            %{
              screen_id: @promotion_code_collection_id,
              event: "data_table_filter",
              source: "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex"
            },
            %{
              screen_id: @promotion_code_detail_id,
              event: "retry_read",
              source: "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex"
            }
          ]
        }
      }
    end

    defp coupon_collection_states(source) do
      [
        state(
          "default",
          true,
          "All coupons shows the exact fixture row and existing list identity/discount columns.",
          source,
          @page_story
        ),
        state(
          "browse",
          true,
          "The Valid view on arrival with no search applied.",
          source,
          @page_story
        ),
        state(
          "first_run_empty",
          true,
          "The coupon catalog has no records when Coupons opens.",
          source,
          @page_story
        ),
        state(
          "queue_empty",
          true,
          "The catalog has coupons, but no rows are marked valid.",
          source,
          @page_story
        ),
        state(
          "filtered_empty",
          true,
          "A search with no result in Valid keeps the entered query and offers a reset.",
          source,
          @page_story
        ),
        state(
          "loading",
          true,
          "The existing Phase 197 loading fixture renders the table skeleton.",
          source,
          @page_story
        ),
        state(
          "boundary",
          true,
          "The list shows the source's one-minor-unit discount and zero redemption boundary without a policy claim.",
          source,
          @page_story
        ),
        state(
          "long_content",
          true,
          "A long Unicode coupon name and processor ID render through the escaped production list.",
          source,
          @page_story
        ),
        state(
          "duplicate_labels",
          true,
          "Two distinct coupons share one display label while retaining separate record IDs.",
          source,
          @page_story
        ),
        state(
          "permission",
          false,
          "Authorization is owned by the host mount and is not a render/1 assign state.",
          source,
          @page_story
        ),
        state(
          "failure",
          true,
          "The coupon list read fails while leaving the filters and retry visible.",
          source,
          @page_story
        ),
        state(
          "stale_evidence",
          false,
          "The collection does not expose a freshness marker or stale projection state.",
          source,
          @page_story
        )
      ]
    end

    defp coupon_detail_states(source) do
      [
        state(
          "default",
          true,
          "A stored coupon definition and its actual related promotion code render through CouponLive.",
          source,
          @page_story
        ),
        state(
          "no_promotion_codes",
          true,
          "A coupon with no related code renders the source's empty child-state copy.",
          source,
          @page_story
        ),
        state(
          "read_unavailable",
          true,
          "The detail's source-backed read-unavailable panel is shown without exposing exception details.",
          source,
          @page_story
        ),
        state(
          "missing_evidence",
          true,
          "Missing processor ID, validity, and redemption count use the existing unknown-value fallbacks.",
          source,
          @page_story
        ),
        state(
          "boundary",
          true,
          "A zero redemption limit and one-minor-unit discount display the stored values without inferred policy.",
          source,
          @page_story
        ),
        state(
          "long_content",
          true,
          "Hostile-looking Unicode text and a long processor ID render as escaped output.",
          source,
          @page_story
        ),
        state(
          "permission",
          false,
          "The host mount authorizes the request; CouponLive.render/1 does not express permission state.",
          source,
          @page_story
        ),
        state(
          "success",
          false,
          "The detail is read-only and has no mutation success/result markup.",
          source,
          @page_story
        ),
        state(
          "stale_evidence",
          false,
          "The detail has no coupon freshness marker; stale provider evidence is not fabricated.",
          source,
          @page_story
        )
      ]
    end

    defp promotion_code_collection_states(source) do
      [
        state(
          "default",
          true,
          "A search across all statuses shows the inactive annual code and its linked coupon.",
          source,
          @page_story
        ),
        state(
          "browse",
          true,
          "The Active view on arrival with no search applied.",
          source,
          @page_story
        ),
        state(
          "queue_empty",
          true,
          "The active lens excludes the exact inactive code searched by the fixture.",
          source,
          @page_story
        ),
        state(
          "filtered_empty",
          true,
          "An all-code search with no matches keeps its reset context.",
          source,
          @page_story
        ),
        state(
          "loading",
          true,
          "The existing Phase 197 fixture renders the source-owned table skeleton.",
          source,
          @page_story
        ),
        state(
          "boundary",
          true,
          "The stored redemption count equals its recorded limit; no checkout eligibility is inferred.",
          source,
          @page_story
        ),
        state(
          "long_content",
          true,
          "A long Unicode code and processor ID pass through the escaped production table.",
          source,
          @page_story
        ),
        state(
          "duplicate_labels",
          true,
          "NFC and NFD spellings normalize to one display label while stored strings and record IDs remain distinct.",
          source,
          @page_story
        ),
        state(
          "permission",
          false,
          "The host mount owns authorization; PromotionCodesLive.render/1 has no permission state.",
          source,
          @page_story
        ),
        state(
          "failure",
          false,
          "The collection renderer has no source-backed failure assign or error state.",
          source,
          @page_story
        ),
        state(
          "stale_evidence",
          false,
          "The list exposes no provider-freshness marker or stale state.",
          source,
          @page_story
        )
      ]
    end

    defp promotion_code_detail_states(source) do
      [
        state(
          "default",
          true,
          "The stored code, its linked coupon, and source-owned summary fields render through PromotionCodeLive.",
          source,
          @page_story
        ),
        state(
          "no_coupon",
          true,
          "An unlinked code renders the explicit no-coupon state and has no parent link.",
          source,
          @page_story
        ),
        state(
          "read_unavailable",
          true,
          "The renderer's retryable unavailable panel does not expose an exception or missing record as fact.",
          source,
          @page_story
        ),
        state(
          "missing_evidence",
          true,
          "Unknown code, active, limit, count, and customer-restriction values use renderer fallbacks.",
          source,
          @page_story
        ),
        state(
          "boundary",
          true,
          "A one-use code at its recorded one-use limit retains its stored expiry without inferring usability.",
          source,
          @page_story
        ),
        state(
          "long_content",
          true,
          "Hostile-looking Unicode code and processor ID render as escaped text.",
          source,
          @page_story
        ),
        state(
          "permission",
          false,
          "Authorization belongs to the host mount and is not a render/1 state.",
          source,
          @page_story
        ),
        state(
          "success",
          false,
          "The source detail is read-only and has no mutation-success result.",
          source,
          @page_story
        ),
        state(
          "stale_evidence",
          false,
          "The detail has no freshness contract or stale-data marker.",
          source,
          @page_story
        )
      ]
    end

    defp promotion_code_ownership do
      %{
        billed_customer: "not identified by PromotionCode or its optional Coupon relation",
        billed_owner: "not represented on PromotionCode or Coupon; host identity is unknown",
        current_admin: "synthetic story actor only; mounted authorization is unverified",
        event_actor: "unknown unless a separate source event identifies one"
      }
    end

    defp promotion_code_adversarial_fixtures do
      %{
        owner_identity: "unknown; PromotionCode and Coupon have no owner identity fields",
        unicode: "NFC and NFD spellings of café normalize to the same visible label",
        hostile_text: "<script>phase256-commercial-code 顧客🧾</script>",
        long_code: "PROMO-" <> String.duplicate("顧客🧾-", 12),
        duplicate_labels:
          "NFC/NFD spellings display equivalently while code bytes and IDs remain distinct",
        empty_parent_group:
          "UNLINKED15 has no coupon_id and shows the source-owned no-coupon state"
      }
    end

    defp ownership do
      %{
        billed_customer: "not identified by the Coupon record or static story",
        billed_owner: "Coupon has no owner_type/owner_id; host identity is unknown",
        current_admin: "synthetic story actor only; mounted authorization is unverified",
        event_actor: "unknown unless a separate source event identifies one"
      }
    end

    defp coupon_sections do
      [
        section(
          "section.commercial.coupons.work-queue",
          "Coupon work queue",
          "Review the stored coupon projection and open the matching definition.",
          "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
          "render/1: DataTable id coupons"
        ),
        section(
          "section.commercial.coupons.filters",
          "Coupon search and validity filters",
          "Narrow the list by the supported name, processor ID, and validity fields.",
          "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
          "coupon_filter_fields/0 and handle_event(data_table_filter)"
        ),
        section(
          "section.commercial.coupons.identity",
          "Coupon identity and discount summary",
          "Distinguish the display name from processor identity, status, discount, date, and redemption count.",
          "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
          "coupon_link/5 and render/1 columns"
        ),
        section(
          "section.commercial.coupon.terms",
          "Coupon terms and redemption limits",
          "Review the locally projected discount, duration, expiry, and redemption limit without inferring unrecorded provider restrictions.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "render/1 coupon offer summary"
        ),
        section(
          "section.commercial.coupon.promotion-codes",
          "Promotion-code relationships",
          "Follow only codes that the local coupon projection actually relates to this coupon.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "data-ax-drill-section=promotion-codes"
        ),
        section(
          "section.commercial.coupon.related-resources",
          "Coupon events",
          "Find recorded coupon changes in Audit Events from the global Admin view.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "coupon_events_path/3"
        ),
        section(
          "section.commercial.coupon.return",
          "Return to coupon results",
          "Return through the validated coupon-list destination while retaining the current synthetic story scope.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "handle_params/3 return_destination"
        )
      ]
    end

    defp promotion_code_sections do
      [
        section(
          "section.commercial.promotion-codes.work-queue",
          "Promotion-code work queue",
          "Review the stored active code projection and open a matching code detail.",
          "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex",
          "render/1: DataTable id promotion-codes"
        ),
        section(
          "section.commercial.promotion-codes.filters",
          "Code, activity, and coupon filters",
          "Search code, processor ID, or coupon name and optionally filter by active flag and exact coupon ID.",
          "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex",
          "promotion_code_filter_fields/0 and handle_event(data_table_filter)"
        ),
        section(
          "section.commercial.promotion-codes.identity",
          "Code identity and stored state",
          "Keep the customer-facing code distinct from its processor ID, active flag, expiry, and redemption count.",
          "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex",
          "promotion_code_link/5 and render/1 columns"
        ),
        section(
          "section.commercial.promotion-code.parent-coupon",
          "Linked coupon",
          "Show the discount and its duration and link to the confirmed coupon. Explain when a coupon cannot be shown.",
          "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex",
          "data-ax-drill-section=parent-coupon"
        ),
        section(
          "section.commercial.promotion-code.redemption-boundaries",
          "Code status and redemption terms",
          "Show status, redemption count and any recorded limit, expiry, and customer restriction in the summary card.",
          "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex",
          "render/1: summary card and redemption terms"
        ),
        section(
          "section.commercial.promotion-code.return",
          "Return to promotion-code results",
          "Return through the validated destination while retaining the list filter context represented by the fixture.",
          "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex",
          "handle_params/3 return_destination"
        )
      ]
    end

    defp responsive_boundaries do
      %{
        widths_css_px: [320, 321],
        meaning:
          "Adjacent CSS-pixel boundaries are recorded for a future served-browser check; this static render does not measure viewport layout."
      }
    end

    defp adversarial_fixtures do
      %{
        owner_identity: "unknown; Coupon has no owner identity fields",
        unicode: "顧客🧾",
        hostile_text: "<script>phase256-commercial</script>",
        long_code: "SPRING-" <> String.duplicate("顧客🧾-", 14),
        duplicate_labels: "two distinct coupon IDs share one display label"
      }
    end

    defp source_ref(type, path, locator), do: %{type: type, path: path, locator: locator}

    defp evidence(type, claim, confidence, source_refs, limit) do
      %{type: type, claim: claim, confidence: confidence, source_refs: source_refs, limit: limit}
    end

    defp state(name, applicable, reason, source, story) do
      %{name: name, applicable: applicable, reason: reason, source: source, story: story}
    end

    defp section(id, label, job, source, locator) do
      %{
        id: id,
        parent_id: @area_id,
        label: label,
        audience: "Admin billing operator; job priority unvalidated",
        job: job,
        source_ref: source_ref("Current repository behavior", source, locator),
        anchor: id,
        source_anchor: locator,
        story: @area_story
      }
    end

    defp control(event, label, path, locator) do
      %{
        event: event,
        label: label,
        source_refs: [source_ref("Current repository behavior", path, locator)]
      }
    end

    defp exclusion(event, reason, path) do
      %{
        event: event,
        reason: reason,
        source_refs: [
          source_ref("Current repository behavior", path, "render and handler boundary")
        ]
      }
    end
  end
end
