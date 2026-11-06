if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.Commercial do
    @moduledoc false

    @audit_path ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-COVERAGE-AUDIT.md"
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

    @doc "Returns the commercial area records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [area_entry(), coupon_collection_entry(), coupon_detail_entry(), coupon_flow_entry()]
    end

    defp area_entry do
      sections = coupon_sections()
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
        nav_keys: ["/coupons"],
        section_anchors: Enum.map(sections, & &1.id),
        section_records: sections,
        registry_refs: [
          "group:table-empty-loading-error-pagination",
          "group:toolbar-search-filter-sort",
          "group:detail-header-metadata-actions",
          "group:tabs-subviews"
        ],
        audience:
          "Admin billing operator; role and coupon-job priority are inferred, not adopter-validated",
        job:
          "Review stored coupon terms and related customer-facing codes when a billing question needs their context.",
        workflow: [
          "Open the coupon queue and choose a source-matching definition",
          "Compare the stored discount, validity, duration, expiry, and redemption fields",
          "Follow a related promotion code or event only when the local projection provides it",
          "Return to the coupon results without treating a static example as an authorized action"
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
            "The Admin navigation and router expose coupon and promotion-code collection and detail surfaces, and the coupon renderers show stored definition fields and related code links.",
            "high for mounted route and rendered projection",
            [
              nav,
              router,
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
                "render/1 and summary_rows/2"
              )
            ],
            "Repository behavior does not establish a coupon operator's frequency, priorities, authority, or comprehension."
          ),
          evidence(
            "Phase 255 journey evidence",
            "Phase 255 selects a questioned-charge support journey; it does not validate coupon or promotion-code job prevalence.",
            "high for the documented boundary; coupon-job confidence remains low",
            [phase_255],
            "No coupon adopter interview, support-case sample, or operator-comprehension evidence is present."
          )
        ],
        confidence:
          "High for route and renderer facts; low for coupon-job priority; operator comprehension and adopter preference are unmeasured.",
        unknowns: [
          "Coupon-job frequency, operator role, and answer sufficiency are not established by Phase 255 or repository sources.",
          "Coupon has no owner_type or owner_id field; the host identity for any billed owner is unknown.",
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
          "Inspect optional activity or raw payload only when needed",
          "Return through the validated list destination"
        ],
        domain_language: [
          "coupon",
          "discount",
          "duration",
          "redeem by",
          "redemption limit",
          "promotion code",
          "processor projection"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "CouponLive renders the read-only coupon projection, related promotion codes, empty child state, activity/raw-data affordances, and retryable unavailable state.",
            "high for rendered behavior",
            [route, renderer],
            "The record does not contain an owner identity and the renderer does not establish provider freshness or mounted authorization."
          ),
          evidence(
            "Synthetic demo scenario",
            "The story supplies deterministic coupon and related-code assigns to CouponLive.render/1.",
            "high for static output",
            [scenario, renderer],
            "The fixture is not a provider response and lazy events are not submitted by the story."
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
            "load_activity",
            "Expand the coupon activity section",
            renderer.path,
            "handle_event/3 and data-ax-lazy-activity"
          ),
          control(
            "load_raw_json",
            "Expand the stored coupon payload",
            renderer.path,
            "handle_event/3 and data-ax-lazy-json"
          ),
          control(
            "promotion_code_link",
            "Open a related stored promotion code",
            renderer.path,
            "render/1 promotion-codes drill section"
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
            "load_activity_data",
            "The current activity_items/1 owner returns an empty list; no activity events are loaded by this story.",
            renderer.path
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
          "section.commercial.coupon.terms",
          "section.commercial.coupon.return"
        ],
        registry_refs: [],
        audience:
          "Admin billing operator; the coupon review job remains a repository-derived hypothesis.",
        job:
          "Trace a coupon from the list to its stored terms and related-code projection, then return with the same story scope.",
        workflow: [
          "Enter through the coupon list",
          "Match the stored definition",
          "Review terms and related-code evidence",
          "Return to the list context"
        ],
        domain_language: [
          "coupon",
          "discount",
          "promotion code",
          "stored projection",
          "return context"
        ],
        ownership: ownership(),
        evidence: [
          evidence(
            "Current repository behavior",
            "The story composes CouponsLive.render/1 and CouponLive.render/1 and reuses the rendered return destination.",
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
            "Ordered collection and detail compositions show source-supported entry, review, and return without submitting events.",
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
              id: "coupon-entry",
              order: 1,
              entry_id: @coupon_collection_id,
              state: "default",
              decision: "Open the coupon queue and select a definition using its stored identity."
            },
            %{
              id: "coupon-review",
              order: 2,
              entry_id: @coupon_detail_id,
              state: "default",
              decision:
                "Compare the stored discount, validity, duration, expiry, and redemption fields."
            },
            %{
              id: "coupon-return",
              order: 3,
              entry_id: @coupon_collection_id,
              state: "default",
              decision:
                "Return to the coupon list while preserving the synthetic scope and list destination."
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
            "Stored coupon terms are available for review",
            "Related codes are listed or the source-backed empty child state is shown",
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
            },
            %{
              screen_id: @coupon_detail_id,
              event: "load_activity",
              source: "accrue_admin/lib/accrue_admin/live/coupon_live.ex"
            },
            %{
              screen_id: @coupon_detail_id,
              event: "load_raw_json",
              source: "accrue_admin/lib/accrue_admin/live/coupon_live.ex"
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
          "queue_empty",
          true,
          "The Valid lens excludes the known invalid boundary fixture even when its processor ID is searched.",
          source,
          @page_story
        ),
        state(
          "filtered_empty",
          true,
          "A search with no result preserves the list filter context and reset affordance.",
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
          false,
          "CouponsLive has no source-backed collection failure assign or error markup.",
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
          "summary_rows/2"
        ),
        section(
          "section.commercial.coupon.promotion-codes",
          "Promotion-code relationships",
          "Follow only codes that the local coupon projection actually relates to this coupon.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "data-ax-drill-section=promotion-codes"
        ),
        section(
          "section.commercial.coupon.projection",
          "Coupon projection details",
          "Inspect the stored duration, currency, and processor fields, including unavailable values.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "data-ax-drill-section=projection-details"
        ),
        section(
          "section.commercial.coupon.related-resources",
          "Related codes and events",
          "Open the scoped promotion-code list or coupon-related event view when those records are useful.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "related_items/3"
        ),
        section(
          "section.commercial.coupon.activity",
          "Coupon activity",
          "Request the source-owned activity section and keep an empty activity result distinct from missing coupon facts.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "data-ax-lazy-activity and handle_event(load_activity)"
        ),
        section(
          "section.commercial.coupon.raw-data",
          "Stored coupon payload",
          "Open the local metadata and processor payload only when the summarized projection does not answer the question.",
          "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
          "data-ax-lazy-json and handle_event(load_raw_json)"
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
