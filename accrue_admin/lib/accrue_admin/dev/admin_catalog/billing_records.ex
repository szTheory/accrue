if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.BillingRecords do
    @moduledoc false

    @audit_path ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"
    @area_id "area.billing-records"
    @invoice_collection_id "screen.invoice.collection"
    @invoice_detail_id "screen.invoice.detail"
    @invoice_flow_id "flow.invoice-investigation"
    @payment_collection_id "screen.payment.collection"
    @payment_detail_id "screen.payment.detail"
    @payment_flow_id "flow.payment-investigation"
    @area_story "storybook/areas/billing_records.story.exs"
    @page_story "storybook/pages/billing_records.story.exs"
    @flow_story "storybook/flows/billing_records.story.exs"
    @payment_scenario_states ~w(
      questioned_payment missing_evidence zero_refundable fully_refunded braintree_capability
      unsupported_processor review_refund awaiting_step_up dispatching result_confirmed
      result_pending result_failed result_unconfirmed long_content
    )

    @area_sections [
      "section.billing-records.invoice-work-queue",
      "section.billing-records.invoice-filters",
      "section.billing-records.invoice-identity",
      "section.billing-records.invoice-actions",
      "section.billing-records.invoice-evidence",
      "section.billing-records.invoice-return",
      "section.billing-records.payment-work-queue",
      "section.billing-records.payment-filters",
      "section.billing-records.payment-identity",
      "section.billing-records.payment-refunds",
      "section.billing-records.payment-evidence",
      "section.billing-records.payment-compatibility",
      "section.billing-records.payment-return"
    ]

    @doc "Returns source-linked billing records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [
        area_entry(),
        invoice_collection_entry(),
        invoice_detail_entry(),
        invoice_flow_entry(),
        payment_collection_entry(),
        payment_detail_entry(),
        payment_flow_entry()
      ]
    end

    defp area_entry do
      nav =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/nav.ex",
          "Nav.items/2: Billing group"
        )

      router =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/router.ex",
          "live routes for /invoices and /invoices/:id"
        )

      %{
        id: @area_id,
        tier: "Area",
        parent_id: nil,
        source_refs: [nav, router],
        route_keys: [],
        nav_keys: ["/invoices", "/payments"],
        section_anchors: @area_sections,
        registry_refs: [
          "group:table-empty-loading-error-pagination",
          "group:detail-header-metadata-actions",
          "group:tabs-subviews"
        ],
        audience: "Vendor billing support operator and Admin maintainer",
        job:
          "investigate invoice and payment evidence and find the supported next step for a billing question",
        workflow: [
          "Open the scoped invoice or payment work queue",
          "Review record identity, balance, status, owner scope, and available evidence",
          "Use only a supported action after reviewing its fresh target and effect",
          "Check the recorded outcome and return to the same scoped queue"
        ],
        domain_language: ["invoice", "payment", "refund", "balance", "due date", "billed owner"],
        ownership:
          ownership(
            "invoice and customer facts come from the static scenario",
            "billed owner is the customer owner_type and owner_id; host identity mapping is unknown"
          ),
        evidence: [
          evidence(
            "Owner / brand direction",
            "The Admin support job is to explain billing facts before considering a supported action.",
            "high for selected direction; job frequency is unknown",
            [
              source_ref(
                "Owner / brand direction",
                ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
                "Admin answer and content priorities"
              )
            ],
            "The selected job is not evidence of prevalence or operator comprehension."
          ),
          evidence(
            "Current repository behavior",
            "The router and navigation expose invoice and payment collection/detail screens, with legacy charges redirects.",
            "high",
            [nav, router],
            "Source inspection establishes mounted routes and navigation data, not access to a particular record."
          )
        ],
        confidence:
          "claim-specific; source and route high, operator comprehension and adopter preference unmeasured",
        unknowns: [
          "Host identity for a raw billed-owner ID is unknown.",
          "Operator comprehension, job frequency, and adopter preference are unmeasured."
        ],
        state_matrix: [
          state(
            "catalog",
            true,
            "The Area story links the scoped invoice collection, detail screen, and ordered investigation flow.",
            "accrue_admin/lib/accrue_admin/nav.ex",
            @area_story
          )
        ],
        section_records:
          [
            section(
              "section.billing-records.invoice-work-queue",
              @area_id,
              "Invoice work queue",
              "Find an invoice from its stored billing facts.",
              "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
              @area_story
            ),
            section(
              "section.billing-records.invoice-filters",
              @area_id,
              "Invoice filters",
              "Narrow by supported status and invoice fields.",
              "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
              @area_story
            ),
            section(
              "section.billing-records.invoice-identity",
              @area_id,
              "Invoice identity",
              "Separate invoice number, customer and processor identity.",
              "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
              @area_story
            ),
            section(
              "section.billing-records.invoice-actions",
              @area_id,
              "Invoice actions",
              "Review the exact supported action before confirmation.",
              "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
              @area_story
            ),
            section(
              "section.billing-records.invoice-evidence",
              @area_id,
              "Invoice evidence",
              "Inspect tax, documents, related records and activity with source limits.",
              "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
              @area_story
            ),
            section(
              "section.billing-records.invoice-return",
              @area_id,
              "Invoice return",
              "Return to the same scoped invoice queue.",
              "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
              @area_story
            )
          ] ++ payment_section_records(),
        compatibility_records: [
          %{
            id: "compat.billing-records.legacy-charges",
            source_refs: [
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/router.ex",
                "GET /charges redirects to /payments"
              )
            ],
            route_keys: ["/charges"],
            destination_entry_id: "screen.payment.collection",
            destination_route: "/payments",
            reason: "The legacy collection bookmark redirects to the current payment list."
          },
          %{
            id: "compat.billing-records.legacy-charge-detail",
            source_refs: [
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/router.ex",
                "GET /charges/:id redirects to /payments/:id"
              )
            ],
            route_keys: ["/charges/:id"],
            destination_entry_id: "screen.payment.detail",
            destination_route: "/payments/:id",
            reason: "The legacy detail bookmark redirects to its payment detail record."
          }
        ],
        story_refs: [@area_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Areas.BillingRecords.render/1",
        scenario_provider: "AccrueAdmin.Dev.AdminCatalog.BillingRecords"
      }
    end

    defp invoice_collection_entry do
      route =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/router.ex",
          "GET /invoices is mounted by InvoicesLive.index"
        )

      nav =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/nav.ex",
          "items/3: /invoices destination"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
          "InvoicesLive.render/1"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
          "assigns!/2: screen.invoice.collection"
        )

      %{
        id: @invoice_collection_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, nav, renderer, scenario],
        route_keys: ["/invoices"],
        nav_keys: ["/invoices"],
        section_anchors: [
          "section.billing-records.invoice-work-queue",
          "section.billing-records.invoice-filters",
          "section.billing-records.invoice-identity"
        ],
        registry_refs: [
          "group:table-empty-loading-error-pagination",
          "group:toolbar-search-filter-sort"
        ],
        audience: "Vendor billing support operator",
        job: "find the invoice whose current billing state needs an explanation",
        workflow: [
          "Open the invoice work queue",
          "Compare invoice identity and visible billing facts",
          "Open the matching invoice detail"
        ],
        domain_language: ["invoice", "status", "balance", "due date", "collection method"],
        ownership:
          ownership(
            "customer represented by the invoice row",
            "customer owner_type and owner_id represented by the invoice row; host identity mapping is unknown"
          ),
        evidence: [
          evidence(
            "Current repository behavior",
            "InvoicesLive renders the routed invoice collection and its supported filters.",
            "high",
            [route, nav, renderer],
            "A static render does not establish the current actor's mounted authorization."
          ),
          evidence(
            "Synthetic demo scenario",
            "The list story renders deterministic TestRepo invoice rows through InvoicesLive.render/1.",
            "high for the static render",
            [scenario, renderer],
            "Fixture rows do not establish live account data or provider state."
          )
        ],
        confidence:
          "high for route and renderer; row freshness and operator comprehension are unmeasured",
        unknowns: [
          "Invoice event freshness depends on the source timestamp available for each record.",
          "Operator comprehension and adopter preference are unmeasured."
        ],
        state_matrix: [
          state(
            "default",
            true,
            "The open invoice queue shows three realistic records that need collection.",
            renderer.path,
            @page_story
          ),
          state(
            "search",
            true,
            "A search for INV-2026-0042 narrows the queue to one matching open invoice.",
            renderer.path,
            @page_story
          ),
          state(
            "send_invoice",
            true,
            "A customer invoice with an explicit payment deadline uses the send-invoice collection method.",
            renderer.path,
            @page_story
          ),
          state(
            "filtered_empty",
            true,
            "A query with no invoice matches keeps its search context and clear destination.",
            renderer.path,
            @page_story
          ),
          state(
            "loading",
            true,
            "The existing loading fixture renders the production table skeleton.",
            renderer.path,
            @page_story
          ),
          state(
            "long_content",
            true,
            "A clinic location with a long billing reference is visible beside the normal queue records.",
            renderer.path,
            @page_story
          ),
          state(
            "duplicate_labels",
            true,
            "Two distinct invoice records share the same customer display name.",
            renderer.path,
            @page_story
          ),
          state(
            "permission",
            false,
            "Mounted authorization is enforced outside render/1 and is not simulated by static Storybook assigns.",
            "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
            @page_story
          ),
          state(
            "failure",
            false,
            "The list renderer has no source-backed database failure assign; no failure markup is invented.",
            "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
            @page_story
          )
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.InvoicesLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
        state_dimensions: %{
          "loading" => "loading",
          "empty" => "filtered_empty",
          "permission" => "non-applicable to render/1",
          "failure" => "non-applicable without a renderer-owned failure assign",
          "success" => "default",
          "collection_method" => "send_invoice",
          "unknown" => "record source identity remains distinct from display labels",
          "long_content" => "long_content",
          "duplicate_labels" => "duplicate_labels"
        },
        supported_controls: [
          control(
            "data_table_filter",
            "Filter the invoice work queue",
            "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
            "handle_event/3"
          ),
          control(
            "invoice_detail_link",
            "Open the selected invoice detail",
            "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
            "invoice_identity_cell/4"
          )
        ],
        excluded_controls: [
          exclusion(
            "mounted authorization",
            "Storybook calls the existing render/1 function without mounting a LiveView; host scope checks remain server-owned.",
            "accrue_admin/lib/accrue_admin/live/invoices_live.ex"
          )
        ],
        adversarial_fixtures: %{
          owner_identity: "unknown beyond customer.owner_id=2f552ed5-7e29-4052-9900-7031f3d4ea1d",
          text: "<script>phase257-customer 顧客🧾</script> and two matching customer labels"
        },
        responsive_boundaries: %{
          widths_css_px: [320, 321],
          evidence: "static renderer only; viewport behavior requires browser evidence"
        }
      }
    end

    defp invoice_detail_entry do
      route =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/router.ex",
          "GET /invoices/:id is mounted by InvoiceLive.show"
        )

      nav =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/nav.ex",
          "items/3: invoice work queue destination"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
          "InvoiceLive.render/1"
        )

      handlers =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
          "handle_event/3: invoice action, evidence, PDF, and line-item controls"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
          "assigns!/2: screen.invoice.detail"
        )

      %{
        id: @invoice_detail_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, nav, renderer, handlers, scenario],
        route_keys: ["/invoices/:id"],
        nav_keys: ["/invoices"],
        section_anchors: [
          "section.billing-records.invoice-identity",
          "section.billing-records.invoice-actions",
          "section.billing-records.invoice-evidence",
          "section.billing-records.invoice-return"
        ],
        registry_refs: [
          "group:detail-header-metadata-actions",
          "group:tabs-subviews",
          "group:modal-confirm",
          "group:drawer-form"
        ],
        audience: "Vendor billing support operator",
        job:
          "explain the selected invoice's current status, amount, ownership, and available next step",
        workflow: [
          "Open the invoice from its scoped queue",
          "Explain the remaining balance, amounts paid and due, and the recorded collection and deadline facts",
          "Use activity, tax, documents, and related records when they can explain the outcome",
          "Review an available action before confirmation",
          "Check the recorded result and return with scope intact"
        ],
        domain_language: [
          "invoice",
          "amount due",
          "amount remaining",
          "amount paid",
          "collection method",
          "tax and documents"
        ],
        ownership:
          ownership(
            "customer associated with the selected invoice",
            "customer owner_type and owner_id; host identity mapping is unknown",
            "synthetic Admin actor; mounted authorization is unverified",
            "unknown unless a source event identifies an actor"
          ),
        evidence: [
          evidence(
            "Current repository behavior",
            "The invoice detail renderer exposes source-owned billing evidence and action controls.",
            "high",
            [route, renderer, handlers],
            "A static render does not prove mounted authorization, persistence, action dispatch, PDF generation, or processor completion."
          ),
          evidence(
            "Owner / brand direction",
            "The support map orders scope and target, invoice/payment facts, conditional event evidence, authorized next step, and truthful result/recovery.",
            "high for the selected design direction; case prevalence is unknown",
            [
              source_ref(
                "Owner / brand direction",
                ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
                "Admin questioned-charge investigation: steps 1–5"
              )
            ],
            "This ordered map is a design input, not a validated operator workflow."
          ),
          evidence(
            "Synthetic demo scenario",
            "The invoice story supplies deterministic fields to the production InvoiceLive renderer.",
            "high for the static render",
            [scenario, renderer],
            "Scenario facts do not establish live invoice freshness or action results."
          )
        ],
        confidence:
          "claim-specific; renderer and event owners high, freshness and operator comprehension unmeasured",
        unknowns: [
          "The host identity behind the billed-owner ID is unknown.",
          "Event freshness depends on source timestamps, not the Storybook capture.",
          "Operator comprehension and adopter preference are unmeasured."
        ],
        state_matrix: [
          state(
            "default",
            true,
            "The selected open invoice is rendered through InvoiceLive.render/1 with a deterministic customer and source evidence.",
            renderer.path,
            @page_story
          ),
          state(
            "partial_payment",
            true,
            "The seeded send-invoice record shows the paid amount, remaining balance, separate due and finalized dates, and the result of a local activity read.",
            renderer.path,
            @page_story
          ),
          state(
            "action_review",
            true,
            "The production invoice action drawer displays the exact staged target and amount without confirmation.",
            renderer.path,
            @page_story
          ),
          state(
            "tax_failure",
            true,
            "Stored tax and finalization error fields render the production recovery guidance.",
            renderer.path,
            @page_story
          ),
          state(
            "missing_evidence",
            true,
            "Missing processor identity, payment deadline, and unloaded activity are explicit. The local invoice identity is retained.",
            renderer.path,
            @page_story
          ),
          state(
            "boundary",
            true,
            "The invoice balance uses one integer minor unit at the supported review boundary.",
            renderer.path,
            @page_story
          ),
          state(
            "success",
            true,
            "A source-shaped paid invoice remains distinct from its former due balance.",
            renderer.path,
            @page_story
          ),
          state(
            "long_content",
            true,
            "A long clinic name and location-qualified invoice number fit the same production detail.",
            renderer.path,
            @page_story
          ),
          state(
            "step_up",
            true,
            "The existing step-up modal is rendered as a static challenge state only.",
            renderer.path,
            @page_story
          ),
          state(
            "loading",
            false,
            "Invoice detail render/1 has no loading state; loading belongs to route/data loading.",
            renderer.path,
            @page_story
          ),
          state(
            "permission",
            false,
            "Mounted authorization is not represented by a static detail assign.",
            renderer.path,
            @page_story
          )
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.InvoiceLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
        state_dimensions: %{
          "loading" => "non-applicable to render/1",
          "empty" => "line-item empty group is explicit",
          "permission" => "non-applicable to static render",
          "failure" => "tax_failure",
          "success" => "success",
          "unknown" => "missing_evidence",
          "boundary" => "boundary",
          "partial_payment" => "partial_payment",
          "long_content" => "long_content"
        },
        supported_controls: [
          control(
            "open_action_drawer",
            "Review an action for this invoice",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "prepare_action",
            "Stage an invoice action for review",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "cancel_pending_action",
            "Close or cancel the staged invoice action",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "confirm_action",
            "Confirm after the fresh-target check",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "step_up_submit",
            "Submit the host-owned step-up challenge",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "step_up_dismiss",
            "Dismiss the step-up challenge",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "open_pdf",
            "Request the existing PDF render path",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "load_activity",
            "Load scoped invoice activity",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "load_raw_json",
            "Load the stored invoice projection",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "step_up_escape",
            "Dismiss the step-up overlay with Escape",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "add_manual_item_change",
            "Validate a draft line item",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "add_manual_item",
            "Add a draft manual line item",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "stage_remove_item",
            "Stage removal of a manual line item",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "cancel_remove_item",
            "Cancel staged line-item removal",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          ),
          control(
            "confirm_remove_item",
            "Confirm staged line-item removal",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "handle_event/3"
          )
        ],
        excluded_controls: [
          exclusion(
            "mounted action dispatch",
            "Story output never invokes a handler or causes an invoice write.",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex"
          ),
          exclusion(
            "mounted authorization",
            "Host authorization and fresh-target checks remain server-owned.",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex"
          )
        ],
        adversarial_fixtures: %{
          owner_identity: "unknown outside customer.owner_id",
          text: "Long clinic legal name and location-qualified invoice number"
        },
        responsive_boundaries: %{
          widths_css_px: [320, 321],
          evidence: "static renderer only; viewport behavior requires browser evidence"
        }
      }
    end

    defp invoice_flow_entry do
      %{
        id: @invoice_flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [
          source_ref(
            "Owner / brand direction",
            ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
            "Admin answer and content priorities: steps 1–5"
          ),
          source_ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/router.ex",
            "invoice collection and detail routes"
          ),
          source_ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            "InvoiceLive.render/1 and handle_event/3"
          )
        ],
        route_keys: [],
        nav_keys: ["/invoices"],
        section_anchors: [
          "section.billing-records.invoice-actions",
          "section.billing-records.invoice-evidence",
          "section.billing-records.invoice-return"
        ],
        registry_refs: [],
        audience: "Vendor billing support operator",
        job:
          "Explain why Riverside Dental's invoice INV-2026-0042 still has a $125.00 balance, using its stored facts and available evidence.",
        workflow: [
          "Find INV-2026-0042 in the owner-scoped invoice queue",
          "Confirm Riverside Dental and the $125.00 open balance",
          "Review invoice and related evidence",
          "If tax finalization failed, repair the customer tax location before retrying",
          "Return to the same invoice queue and owner scope"
        ],
        domain_language: [
          "invoice",
          "billed customer",
          "billed owner",
          "current Admin",
          "event actor",
          "source evidence"
        ],
        ownership:
          ownership(
            "customer represented by the invoice record",
            "customer owner_type and owner_id; host identity mapping is unknown",
            "synthetic Admin actor; mounted authorization is unverified",
            "unknown unless a source event identifies an actor"
          ),
        evidence: [
          evidence(
            "Owner / brand direction",
            "The support map keeps scope, invoice/payment facts, conditional evidence, authorized action, and truthful result/recovery in that order.",
            "high for selected direction; actual case distribution unknown",
            [
              source_ref(
                "Owner / brand direction",
                ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
                "Admin answer and content priorities"
              )
            ],
            "The map does not prove that operators understand or prefer this flow."
          ),
          evidence(
            "Synthetic demo scenario",
            "Each step links to a static production page render.",
            "high for rendered composition",
            [
              source_ref(
                "Synthetic demo scenario",
                @page_story,
                "invoice collection and detail tabs"
              )
            ],
            "No event is submitted and no mounted effect or processor result is established."
          )
        ],
        confidence:
          "high for the seeded invoice facts, scoped source links and static renderer order; comprehension and adopter fit unmeasured",
        unknowns: [
          "The sequence is a source-backed design path, not an observed end-to-end operator workflow.",
          "Mounted authorization, processor completion, and return behavior under real operator use are unverified."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The ordered flow shows production invoice collection and detail compositions with static evidence limits.",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.BillingRecords.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
        flow_contract: %{
          steps: [
            %{
              id: "invoice-entry",
              order: 1,
              entry_id: @invoice_collection_id,
              state: "default",
              decision: "Find INV-2026-0042 in invoices needing collection"
            },
            %{
              id: "invoice-review",
              order: 2,
              entry_id: @invoice_detail_id,
              state: "default",
              decision: "Explain Riverside Dental's $125.00 open balance"
            }
          ],
          actor_roles: %{
            actor: "vendor billing support operator",
            billed_customer: "customer represented by the invoice",
            billed_owner: "customer owner_type and owner_id; host identity unknown",
            event_actor: "unknown unless source evidence identifies one"
          },
          scope:
            "Preserve the organization owner scope from entry through return; re-check authorization only in the mounted Admin.",
          evidence:
            "Use invoice fields, source timestamps, related records, and events only when their source and limits are visible.",
          decisions: [
            "Match the invoice ID and Riverside Dental before interpreting the balance",
            "Explain only stored facts supported by the invoice",
            "Keep tax finalization failure distinct from missing processor evidence"
          ],
          outcomes: [
            "Invoice facts explained",
            "The open $125.00 balance remains visible",
            "Tax recovery guidance is available when finalization needs location inputs",
            "Missing evidence remains unknown"
          ],
          recovery:
            "For customer_tax_location_invalid, repair the customer's tax location and then retry finalization from Accrue. Keep absent processor or event evidence unknown.",
          return_context: %{
            entry_id: @invoice_collection_id,
            href: "#invoice-entry",
            source_href: "/billing/invoices?org=storybook-customer-billing&status=open"
          },
          controls: [
            %{
              screen_id: @invoice_detail_id,
              event: "open_action_drawer",
              source: "accrue_admin/lib/accrue_admin/live/invoice_live.ex"
            }
          ]
        }
      }
    end

    defp payment_section_records do
      [
        section(
          "section.billing-records.payment-work-queue",
          @area_id,
          "Payment work queue",
          "Find a payment from stored status, amount and customer identity.",
          "accrue_admin/lib/accrue_admin/live/charges_live.ex",
          @area_story
        ),
        section(
          "section.billing-records.payment-filters",
          @area_id,
          "Payment filters",
          "Narrow by status, customer identity and fee settlement.",
          "accrue_admin/lib/accrue_admin/live/charges_live.ex",
          @area_story
        ),
        section(
          "section.billing-records.payment-identity",
          @area_id,
          "Payment identity",
          "Keep local charge ID and provider ID as separate source identities.",
          "accrue_admin/lib/accrue_admin/live/charge_live.ex",
          @area_story
        ),
        section(
          "section.billing-records.payment-refunds",
          @area_id,
          "Refunds",
          "Review recorded refunds and their status for this payment.",
          "accrue_admin/lib/accrue_admin/live/charge_live.ex",
          @area_story
        ),
        section(
          "section.billing-records.payment-evidence",
          @area_id,
          "Payment evidence",
          "Inspect stored provider fields, refund rows and scoped activity without treating stale projections as current provider truth.",
          "accrue_admin/lib/accrue_admin/live/charge_live.ex",
          @area_story
        ),
        section(
          "section.billing-records.payment-compatibility",
          @area_id,
          "Legacy charges compatibility",
          "Follow old /charges bookmarks to the current /payments destination.",
          "accrue_admin/lib/accrue_admin/router.ex",
          @area_story
        ),
        section(
          "section.billing-records.payment-return",
          @area_id,
          "Payment return",
          "Return to payments with the organization scope and list context intact.",
          "accrue_admin/lib/accrue_admin/live/charge_live.ex",
          @area_story
        )
      ]
    end

    defp payment_collection_entry do
      route =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/router.ex",
          "GET /payments is mounted by ChargesLive.index"
        )

      nav =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/nav.ex",
          "items/3: /payments destination"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/charges_live.ex",
          "ChargesLive.render/1"
        )

      filters =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/charges_live.ex",
          "payment_filter_fields/0 and handle_event/3"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
          "assigns!/2: screen.payment.collection"
        )

      %{
        id: @payment_collection_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, nav, renderer, filters, scenario],
        route_keys: ["/payments"],
        nav_keys: ["/payments"],
        section_anchors: [
          "section.billing-records.payment-work-queue",
          "section.billing-records.payment-filters",
          "section.billing-records.payment-identity"
        ],
        registry_refs: [
          "group:table-empty-loading-error-pagination",
          "group:toolbar-search-filter-sort"
        ],
        audience: "Vendor billing support operator",
        job: "find a stored payment record that can explain a billing question",
        workflow: [
          "Open the payments list",
          "Find the customer by name or email and scan the recorded dates",
          "Set a UTC recorded date range in More filters when the list is long",
          "Open the matching payment detail while preserving owner scope"
        ],
        domain_language: [
          "payment",
          "charge status",
          "amount",
          "payment ID",
          "recorded date (UTC)",
          "fee settlement",
          "billed customer"
        ],
        ownership:
          ownership(
            "customer associated with the charge",
            "customer owner_type and owner_id; host identity mapping is unknown"
          ),
        evidence: [
          evidence(
            "Current repository behavior",
            "The routed payment list exposes status, amount, fee and customer search fields.",
            "high",
            [route, nav, renderer, filters],
            "The stored charge projection can lag provider state."
          ),
          evidence(
            "Synthetic demo scenario",
            "The test-backed list renders a deterministic local charge through ChargesLive.render/1.",
            "high for the static renderer",
            [scenario, renderer],
            "The row is fixture data and does not establish provider or account state."
          )
        ],
        confidence:
          "high for current route, list and handler; stored-state freshness and operator comprehension unmeasured",
        unknowns: [
          "Provider events can be delayed or absent from the local projection.",
          "Host identity for a billed-owner ID and the event actor may be unknown.",
          "Operator comprehension and adopter preference are unmeasured."
        ],
        state_matrix: [
          state(
            "browse",
            true,
            "Payments opens with All statuses before searching for the customer.",
            renderer.path,
            @page_story
          ),
          state(
            "default",
            true,
            "The all-payment story view provides a deterministic succeeded payment row through the production table.",
            renderer.path,
            @page_story
          ),
          state(
            "filtered_empty",
            true,
            "A no-match search preserves its query and reset destination.",
            renderer.path,
            @page_story
          ),
          state(
            "loading",
            true,
            "The existing loading fixture renders the production payments table skeleton.",
            renderer.path,
            @page_story
          ),
          state(
            "long_content",
            true,
            "The table includes a long Unicode customer/provider identity that remains escaped.",
            renderer.path,
            @page_story
          ),
          state(
            "duplicate_labels",
            true,
            "Distinct payment records with the same customer display name remain separate rows.",
            renderer.path,
            @page_story
          ),
          state(
            "permission",
            false,
            "Mounted authorization remains outside the static render/1 contract.",
            renderer.path,
            @page_story
          ),
          state(
            "failure",
            false,
            "ChargesLive has no source-backed static database-failure assign.",
            renderer.path,
            @page_story
          )
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.ChargesLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
        state_dimensions: %{
          "loading" => "loading",
          "empty" => "filtered_empty",
          "permission" => "non-applicable to render/1",
          "failure" => "non-applicable without a renderer-owned failure assign",
          "success" => "default",
          "unknown" => "local projection identity can be absent",
          "long_content" => "long_content",
          "duplicate_labels" => "duplicate_labels"
        },
        supported_controls: [
          control(
            "data_table_filter",
            "Filter payment records",
            "accrue_admin/lib/accrue_admin/live/charges_live.ex",
            "handle_event/3"
          ),
          control(
            "payment_detail_link",
            "Open a payment by local charge ID",
            "accrue_admin/lib/accrue_admin/live/charges_live.ex",
            "payment_identity_cell/5"
          ),
          control(
            "copy_payment_id",
            "Copy the exact payment ID",
            "accrue_admin/lib/accrue_admin/live/charges_live.ex",
            "payment_identity_cell/5"
          ),
          control(
            "payment_customer_link",
            "Open the billed customer's record",
            "accrue_admin/lib/accrue_admin/live/charges_live.ex",
            "payment_customer_cell/4"
          )
        ],
        excluded_controls: [
          exclusion(
            "mounted authorization",
            "Storybook renders a component without mounting the authenticated LiveView.",
            "accrue_admin/lib/accrue_admin/live/charges_live.ex"
          )
        ],
        adversarial_fixtures: %{
          owner_identity: "unknown outside the explicit customer owner ID",
          text: "<script>phase257-customer 顧客🧾</script> and repeated Riverside Dental labels"
        },
        responsive_boundaries: %{
          widths_css_px: [320, 321],
          evidence: "static render only; viewport behavior requires browser evidence"
        }
      }
    end

    defp payment_detail_entry do
      route =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/router.ex",
          "GET /payments/:id is mounted by ChargeLive.show"
        )

      renderer =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/charge_live.ex",
          "ChargeLive.payment_page/1"
        )

      handlers =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/live/charge_live.ex",
          "handle_event/3: refund review, fresh-target confirmation, activity and evidence"
        )

      existing_story =
        source_ref(
          "Synthetic demo scenario",
          "storybook/pages/payment.story.exs",
          "Pages.Payment and PaymentPageScenarios"
        )

      scenario =
        source_ref(
          "Synthetic demo scenario",
          "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
          "attributes/2 and assigns!/2: screen.payment.detail"
        )

      %{
        id: @payment_detail_id,
        tier: "Screen",
        parent_id: @area_id,
        source_refs: [route, renderer, handlers, existing_story, scenario],
        route_keys: ["/payments/:id"],
        nav_keys: ["/payments"],
        section_anchors: [
          "section.billing-records.payment-identity",
          "section.billing-records.payment-refunds",
          "section.billing-records.payment-evidence",
          "section.billing-records.payment-return"
        ],
        registry_refs: [
          "group:detail-header-metadata-actions",
          "group:tabs-subviews",
          "group:modal-confirm",
          "group:drawer-form"
        ],
        audience: "Vendor billing support operator",
        job: "explain stored payment and refund evidence before offering a supported next step",
        workflow: [
          "Open the scoped payment record",
          "Confirm local charge and provider identity",
          "Review amount, processor capability and existing refunds",
          "Stage an exact minor-unit refund and revalidate the fresh target before confirmation",
          "Classify confirmed, pending, failed or uncertain result",
          "Return with payment scope intact"
        ],
        domain_language: [
          "payment",
          "charge",
          "refund",
          "refundable balance",
          "provider capability",
          "billed owner",
          "event actor"
        ],
        ownership:
          ownership(
            "customer represented by the charge",
            "customer owner_type and owner_id; host identity mapping is unknown",
            "synthetic Admin actor; mounted authorization is unverified",
            "unknown unless a source event identifies an actor"
          ),
        evidence: [
          evidence(
            "Current repository behavior",
            "ChargeLive renders stored payment, fee, refund, activity and provider evidence, with staged refund controls.",
            "high",
            [route, renderer, handlers],
            "Static output does not prove mounted authorization, fresh-target dispatch, provider completion or settlement."
          ),
          evidence(
            "Synthetic demo scenario",
            "The existing PaymentPageScenarios cover refund review, step-up, dispatch boundary and distinct outcomes.",
            "high for the static page output",
            [existing_story, scenario],
            "Scenario states are not live provider outcomes."
          ),
          evidence(
            "Owner / brand direction",
            "The Phase 255 question-charge journey keeps scope, stored facts, source event, reviewed action and truthful result in order.",
            "high for selected direction; case frequency is unknown",
            [
              source_ref(
                "Owner / brand direction",
                ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
                "questioned charge support steps 1–5"
              )
            ],
            "The journey is not a measure of operator comprehension or adopter preference."
          )
        ],
        confidence:
          "high for source renderer and action boundaries; provider freshness and operator comprehension unmeasured",
        unknowns: [
          "The event actor may not be present in source events.",
          "A pending or uncertain provider response is not a settled outcome.",
          "Operator comprehension and adopter preference are unmeasured."
        ],
        state_matrix:
          Enum.map(@payment_scenario_states, fn name ->
            state(name, true, payment_state_reason(name), renderer.path, @page_story)
          end) ++
            [
              state(
                "loading",
                false,
                "ChargeLive.detail has no source-backed loading render state.",
                renderer.path,
                @page_story
              ),
              state(
                "permission",
                false,
                "Mounted authorization remains server-owned and is not fabricated as a page state.",
                renderer.path,
                @page_story
              )
            ],
        story_refs: ["storybook/pages/payment.story.exs", @page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.ChargeLive.payment_page/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
        state_dimensions: %{
          "loading" => "non-applicable to payment_page/1",
          "empty" => "refunds empty or populated by scenario",
          "permission" => "non-applicable to static render",
          "failure" => "result_failed",
          "success" => "result_confirmed",
          "unknown" => "missing_evidence",
          "eligibility" =>
            "unsupported_processor; missing_evidence and braintree_capability remain eligible",
          "boundary" => "dispatching: one minor unit",
          "long_content" => "long_content",
          "uncertain" => "result_unconfirmed"
        },
        supported_controls: [
          control(
            "open_refund_drawer",
            "Open the refund dialog",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          ),
          control(
            "submit_refund",
            "Confirm the amount and complete identity verification if required",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          ),
          control(
            "cancel_pending_refund",
            "Close the refund dialog",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          ),
          control(
            "step_up_submit",
            "Submit host-owned step-up challenge",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          ),
          control(
            "step_up_escape",
            "Dismiss step-up challenge with Escape",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          ),
          control(
            "step_up_dismiss",
            "Dismiss step-up challenge",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          ),
          control(
            "load_activity",
            "Load scoped charge activity",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          ),
          control(
            "load_raw_json",
            "Load stored charge projection",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "handle_event/3"
          )
        ],
        storybook_preview_controls: [
          preview_control(
            "refund_charge_request_preview",
            "Refund charge",
            "../pages/payment?tab=review_refund#refund-request",
            "storybook/pages/payment.story.exs",
            "Shows the refund request dialog using the scenario amount."
          )
        ],
        excluded_controls: [
          exclusion(
            "provider refund dispatch",
            "Provider calls are server-owned and are never invoked by Storybook rendering.",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex"
          ),
          exclusion(
            "mounted authorization",
            "Static review does not bypass host authorization or fresh-target validation.",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex"
          )
        ],
        adversarial_fixtures: %{
          owner_identity: "unknown beyond customer.owner_id",
          text: "Long Unicode provider IDs and <script>payload</script> remain escaped"
        },
        responsive_boundaries: %{
          widths_css_px: [320, 321],
          evidence: "static render only; viewport behavior requires browser evidence"
        }
      }
    end

    defp payment_flow_entry do
      %{
        id: @payment_flow_id,
        tier: "Flow",
        parent_id: @area_id,
        source_refs: [
          source_ref(
            "Owner / brand direction",
            ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
            "questioned charge support steps 1–5"
          ),
          source_ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/router.ex",
            "payment and legacy charges routes"
          ),
          source_ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            "payment_page/1 and refund handlers"
          )
        ],
        route_keys: [],
        nav_keys: ["/payments"],
        section_anchors: [
          "section.billing-records.payment-refunds",
          "section.billing-records.payment-evidence",
          "section.billing-records.payment-return"
        ],
        registry_refs: [],
        audience: "Support staff who handle billing questions",
        job:
          "explain a payment, refund the extra amount when eligible, and tell the customer what happened",
        workflow: [
          "Enter from payments or a legacy charges bookmark",
          "Confirm owner scope and local/provider target",
          "Review current stored payment evidence and provider capability",
          "Open Refund charge, enter the amount and reason, and review the request",
          "Confirm the refund and wait for the processor’s reply",
          "Check the outcome and reply to the customer"
        ],
        domain_language: [
          "payment",
          "refund",
          "refund request",
          "submitting refund",
          "refund pending",
          "minor unit",
          "processor capability",
          "current Admin",
          "billed owner",
          "event actor"
        ],
        ownership:
          ownership(
            "customer represented by the charge",
            "customer owner_type and owner_id; host identity mapping is unknown",
            "synthetic Admin actor; mounted authorization is unverified",
            "unknown unless a source event identifies one"
          ),
        evidence: [
          evidence(
            "Owner / brand direction",
            "The support map places target/scope and stored facts before a reviewed action and bounded result/recovery.",
            "high for selected direction; operator comprehension unmeasured",
            [
              source_ref(
                "Owner / brand direction",
                ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
                "questioned charge support steps 1–5"
              )
            ],
            "No adopter or operator comprehension evidence is claimed."
          ),
          evidence(
            "Synthetic demo scenario",
            "Flow steps reuse whole payment production compositions for collection, review, dispatch boundary and uncertain result.",
            "high for static composition",
            [
              source_ref(
                "Synthetic demo scenario",
                "storybook/pages/payment.story.exs",
                "PaymentPageScenarios"
              )
            ],
            "No event is submitted and no provider outcome is produced."
          )
        ],
        confidence:
          "high for route and staged-action source boundaries; live authorization, provider response and comprehension remain unmeasured",
        unknowns: [
          "A static step cannot verify a fresh payment or refundable balance.",
          "An unconfirmed provider result requires scoped activity review before another action.",
          "Host owner identity and event actor can remain unknown."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The flow shows production list and payment pages for entry, review, boundary and result states.",
            "accrue_admin/lib/accrue_admin/live/charge_live.ex",
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Storybook.Flows.BillingRecords.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
        flow_contract: %{
          steps: [
            %{
              id: "payment-browse",
              order: 1,
              entry_id: @payment_collection_id,
              state: "browse",
              decision: "Open Payments from the sidebar."
            },
            %{
              id: "payment-entry",
              order: 2,
              entry_id: @payment_collection_id,
              state: "default",
              decision: "Find the payment"
            },
            %{
              id: "payment-review",
              order: 3,
              entry_id: @payment_detail_id,
              state: "questioned_payment",
              decision: "Check the amount and invoice"
            },
            %{
              id: "refund-request",
              order: 4,
              entry_id: @payment_detail_id,
              state: "questioned_payment",
              decision: "Enter the refund amount and reason"
            },
            %{
              id: "refund-result",
              order: 5,
              entry_id: @payment_detail_id,
              state: "result_confirmed",
              decision: "Check the refund status"
            }
          ],
          actor_roles: %{
            actor: "support staff",
            billed_customer: "customer represented by the charge",
            billed_owner: "customer owner_type and owner_id; host identity unknown",
            current_admin: "synthetic actor; mounted authorization unverified",
            event_actor: "unknown unless source evidence identifies one"
          },
          scope:
            "Carry organization scope and return context across the payment list and detail; only mounted Admin code can authorize an action.",
          evidence:
            "Compare local charge identity, provider ID, integer minor-unit amount, fee/event timestamps, refund rows and scoped activity; each source can be missing or stale.",
          decisions: [
            "Verify processor-specific refund capability and existing refundable balance",
            "Review the exact amount and target",
            "Revalidate fresh charge and balance immediately before confirmation",
            "Keep uncertain results separate from confirmed, pending and failed outcomes"
          ],
          outcomes: [
            "Refund confirmed",
            "Refund pending",
            "Provider declined the refund",
            "Outcome not confirmed; no automatic retry"
          ],
          recovery:
            "For uncertain outcomes, inspect charge-scoped activity and provider evidence before deciding whether another action is needed.",
          return_context: %{
            entry_id: @payment_collection_id,
            href: "/pages/billing-records?tab=payment_collection_default"
          },
          controls: [
            %{
              screen_id: @payment_collection_id,
              event: "data_table_filter",
              source: "accrue_admin/lib/accrue_admin/live/charges_live.ex"
            },
            %{
              screen_id: @payment_detail_id,
              event: "open_refund_drawer",
              source: "accrue_admin/lib/accrue_admin/live/charge_live.ex"
            },
            %{
              screen_id: @payment_detail_id,
              event: "submit_refund",
              source: "accrue_admin/lib/accrue_admin/live/charge_live.ex"
            },
            %{
              screen_id: @payment_detail_id,
              event: "step_up_submit",
              source: "accrue_admin/lib/accrue_admin/live/charge_live.ex"
            }
          ]
        }
      }
    end

    defp payment_state_reason("questioned_payment"),
      do: "Stored succeeded charge with a partial refund row; no provider freshness claim."

    defp payment_state_reason("missing_evidence"),
      do:
        "Stored payment remains visible while provider identity and event timestamps are absent."

    defp payment_state_reason("zero_refundable"),
      do: "Zero charge amount disables refund amount entry."

    defp payment_state_reason("fully_refunded"),
      do: "Stored refund amount equals the charge amount; refundable balance is zero."

    defp payment_state_reason("braintree_capability"),
      do:
        "Braintree-specific eligibility copy remains visible and is not treated as final processor truth."

    defp payment_state_reason("unsupported_processor"),
      do:
        "The source rejects this processor for refunds; the full payment shows the exact unavailability reason."

    defp payment_state_reason("review_refund"),
      do: "Refund request with the customer and the amount in the payment currency."

    defp payment_state_reason("awaiting_step_up"),
      do: "Existing host-owned step-up challenge is shown without submitting it."

    defp payment_state_reason("dispatching"),
      do: "One-minor-unit refund at the dispatch boundary; no provider request is sent."

    defp payment_state_reason("result_confirmed"),
      do: "Stored succeeded refund outcome remains distinct from the charge status."

    defp payment_state_reason("result_pending"),
      do: "Pending refund row does not claim settlement."

    defp payment_state_reason("result_failed"),
      do: "Provider-decline copy says no refund was accepted."

    defp payment_state_reason("result_unconfirmed"),
      do: "Uncertain outcome directs scoped activity review and prohibits automatic retry."

    defp payment_state_reason("long_content"),
      do: "A long practice name wraps while the payment ID and invoice remain easy to find."

    defp ownership(
           customer,
           owner,
           admin \\ "fixture actor; mounted authorization is unverified",
           actor \\ "unknown unless a source event identifies one"
         ) do
      %{billed_customer: customer, billed_owner: owner, current_admin: admin, event_actor: actor}
    end

    defp source_ref(type, path, locator), do: %{type: type, path: path, locator: locator}

    defp evidence(type, claim, confidence, source_refs, limit) do
      %{type: type, claim: claim, confidence: confidence, source_refs: source_refs, limit: limit}
    end

    defp state(name, applicable, reason, source, story) do
      %{name: name, applicable: applicable, reason: reason, source: source, story: story}
    end

    defp section(id, parent_id, label, job, source, story) do
      %{
        id: id,
        parent_id: parent_id,
        label: label,
        audience: "Vendor billing support operator",
        job: job,
        source_ref: source_ref("Current repository behavior", source, label),
        anchor: id,
        story: story
      }
    end

    defp control(event, label, path, locator) do
      %{
        event: event,
        label: label,
        source_refs: [source_ref("Current repository behavior", path, locator)]
      }
    end

    defp preview_control(id, label, href, path, locator) do
      %{
        id: id,
        label: label,
        href: href,
        kind: "static_navigation",
        source_refs: [source_ref("Current Storybook behavior", path, locator)]
      }
    end

    defp exclusion(event, reason, path) do
      %{
        event: event,
        reason: reason,
        source_refs: [source_ref("Current repository behavior", path, "handler and UI owner")]
      }
    end
  end
end
