if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.BillingRecords do
    @moduledoc false

    @audit_path ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"
    @area_id "area.billing-records"
    @invoice_collection_id "screen.invoice.collection"
    @invoice_detail_id "screen.invoice.detail"
    @invoice_flow_id "flow.invoice-investigation"
    @area_story "storybook/areas/billing_records.story.exs"
    @page_story "storybook/pages/billing_records.story.exs"
    @flow_story "storybook/flows/billing_records.story.exs"

    @area_sections [
      "section.billing-records.invoice-work-queue",
      "section.billing-records.invoice-filters",
      "section.billing-records.invoice-identity",
      "section.billing-records.invoice-actions",
      "section.billing-records.invoice-evidence",
      "section.billing-records.invoice-return"
    ]

    @doc "Returns source-linked invoice records as a fragment of the shared AdminCatalog."
    def catalog_entries do
      [area_entry(), invoice_collection_entry(), invoice_detail_entry(), invoice_flow_entry()]
    end

    defp area_entry do
      nav =
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/nav.ex",
          "Nav.items/3: Billing group"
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
          "investigate invoice evidence and find the supported next step for a billing question",
        workflow: [
          "Open the scoped invoice work queue",
          "Review invoice identity, balance, due date, collection method, and available evidence",
          "Use only a supported action after reviewing its target and effect",
          "Check the recorded outcome and return to the scoped invoice queue"
        ],
        domain_language: ["invoice", "balance", "due date", "collection method", "billed owner"],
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
            "The router and navigation expose invoice collection and detail screens.",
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
        section_records: [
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
        ],
        compatibility_records: [
          %{
            id: "compat.billing-records.legacy-charges",
            source_refs: [
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/router.ex",
                "GET /charges redirects to /payments"
              ),
              source_ref(
                "Current repository behavior",
                "accrue_admin/lib/accrue_admin/router.ex",
                "GET /charges/:id redirects to /payments/:id"
              )
            ],
            destination_entry_id: "screen.payment.collection",
            destination_route: "/payments",
            reason: "Bookmark compatibility routes; payment UI is the current destination."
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
            "The default queue uses the production invoice collection renderer and a deterministic open invoice row.",
            renderer.path,
            @page_story
          )
        ],
        story_refs: [@page_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.InvoicesLive.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
        state_dimensions: %{
          "loading" => "loading",
          "empty" => "empty",
          "permission" => "non-applicable to a static page render",
          "failure" => "non-applicable to the static list projection",
          "success" => "default"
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
          owner_identity: "unknown outside the explicit fixture owner ID",
          text: "Unicode and hostile-looking labels are added in the extended state pass"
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
          "Review invoice identity, ownership, status, money, tax/document evidence, and related records",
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
          "failure" => "invoice tax evidence has a source-backed failure state",
          "success" => "default",
          "unknown" => "missing source fields remain unknown"
        },
        supported_controls: [
          control(
            "open_action_drawer",
            "Review an action for this invoice",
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
          )
        ],
        excluded_controls: [
          exclusion(
            "confirm_action",
            "Only appears in the staged action review state; the static default story does not dispatch it.",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex"
          ),
          exclusion(
            "step_up_submit",
            "Only appears after a mounted action requests the host-owned step-up challenge.",
            "accrue_admin/lib/accrue_admin/live/invoice_live.ex"
          )
        ],
        adversarial_fixtures: %{
          owner_identity: "unknown outside customer.owner_id",
          text:
            "Unicode and hostile-looking invoice/customer fields are included in the extended state pass"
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
        job: "answer an invoice question using source-linked facts and a truthful next step",
        workflow: [
          "Enter from the invoice queue",
          "Confirm the target and active owner scope",
          "Review invoice and related evidence",
          "Consider only an available and authorized action",
          "Report the observed result and return to the same scope"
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
          "high for source order and static renderer links; comprehension and adopter fit unmeasured",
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
              decision: "Open the scoped invoice work queue"
            },
            %{
              id: "invoice-review",
              order: 2,
              entry_id: @invoice_detail_id,
              state: "default",
              decision: "Review the selected invoice and its available evidence"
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
            "Confirm the target and scope",
            "Explain only facts supported by the invoice",
            "Offer an action only when production UI makes it available"
          ],
          outcomes: [
            "Invoice facts explained",
            "Evidence remains incomplete",
            "Action result awaits mounted/provider evidence"
          ],
          recovery:
            "Keep missing or stale evidence unknown and use the responsible support or processor path; do not infer a payment result.",
          return_context: %{
            entry_id: @invoice_collection_id,
            href: "/pages/billing-records?tab=invoice_collection_default"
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

    defp exclusion(event, reason, path) do
      %{
        event: event,
        reason: reason,
        source_refs: [source_ref("Current repository behavior", path, "handler and UI owner")]
      }
    end
  end
end
