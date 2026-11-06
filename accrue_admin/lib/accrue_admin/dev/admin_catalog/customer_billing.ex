if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.CustomerBilling do
    @moduledoc false

    @audit ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"
    @page_story "storybook/pages/customer_billing.story.exs"
    @area_story "storybook/areas/customer_billing.story.exs"
    @flow_story "storybook/flows/customer_billing.story.exs"
    @registry "accrue_admin/lib/accrue_admin/dev/component_registry.ex"
    @jobs ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md"

    @doc "Source-linked customer and subscription investigation records for the canonical catalog."
    def catalog_entries do
      [
        area(),
        screen(
          "screen.customer.collection",
          "/customers",
          "AccrueAdmin.Live.CustomersLive.render/1",
          "find a customer by name, contact, owner, or processor ID",
          "AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios",
          ["default", "filtered_empty"],
          [
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/customers\", CustomersLive, :index)"
            ),
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              "render/1, customer_filter_fields/2, customer_lens_chips/2"
            )
          ],
          [
            "section.customer.collection.summary",
            "section.customer.collection.filters",
            "section.customer.collection.results",
            "section.customer.collection.empty"
          ],
          ["toolbar-search-filter-sort", "table-empty-loading-error-pagination"],
          "Customers"
        ),
        screen(
          "screen.customer.detail",
          "/customers/:id",
          "AccrueAdmin.Live.CustomerLive.customer_page/1",
          "inspect a customer and related billing records while keeping its owner scope visible",
          "AccrueAdmin.Storybook.CustomerPageScenarios",
          [
            "launch",
            "empty_records",
            "incomplete_evidence",
            "evidence_unavailable",
            "action_failed",
            "long_content"
          ],
          [
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/customers/:id\", CustomerLive, :show)"
            ),
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/live/customer_live.ex",
              "customer_page/1, render/1, event handlers"
            )
          ],
          [
            "section.customer.detail.identity",
            "section.customer.detail.record-sets",
            "section.customer.detail.activity",
            "section.customer.detail.raw-data",
            "section.customer.detail.payment-method-actions"
          ],
          ["detail-header-metadata-actions", "tabs-subviews", "drawer-form", "modal-confirm"],
          "Customer detail"
        ),
        screen(
          "screen.subscription.collection",
          "/subscriptions",
          "AccrueAdmin.Live.SubscriptionsLive.render/1",
          "review past-due or ending subscriptions and narrow the queue by status or customer",
          "AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios",
          ["default", "all", "filtered_empty"],
          [
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/subscriptions\", SubscriptionsLive, :index)"
            ),
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
              "render/1, subscriptions_collection/1, subscription_filter_fields/0"
            )
          ],
          [
            "section.subscription.collection.summary",
            "section.subscription.collection.filters",
            "section.subscription.collection.queue",
            "section.subscription.collection.empty"
          ],
          ["toolbar-search-filter-sort", "table-empty-loading-error-pagination"],
          "Subscriptions"
        ),
        flow()
      ]
    end

    defp area do
      %{
        id: "area.customer-billing",
        tier: "Area",
        parent_id: nil,
        source_refs: [
          ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/nav.ex",
            "Nav.items/3: Customers and Subscriptions destinations"
          )
        ],
        route_keys: [],
        nav_keys: ["/customers", "/subscriptions"],
        section_anchors: [
          "section.customer-billing.customers",
          "section.customer-billing.subscriptions",
          "section.customer-billing.investigation-flow"
        ],
        registry_refs: [],
        audience: "Vendor billing support operator and Admin maintainer",
        job:
          "investigate a customer and follow the evidence to a supported subscription next step",
        workflow: [
          "Find a customer or subscription",
          "Review the billed customer and owner scope",
          "Inspect source-backed subscription evidence",
          "Choose a supported next step and return to the scoped queue"
        ],
        domain_language: [
          "customer",
          "subscription",
          "billed customer",
          "billed owner",
          "current Admin",
          "event actor"
        ],
        ownership: ownership(),
        evidence: [
          job_evidence(
            "Customer and subscription investigation is a selected support job.",
            "customer and subscription support jobs"
          )
        ],
        confidence:
          "selected direction; job prevalence and operator comprehension are unmeasured",
        unknowns: [
          "Host identity and real operator comprehension are unmeasured.",
          "Static stories do not establish mounted authorization or provider outcomes."
        ],
        state_matrix: [
          state(
            "catalog",
            true,
            "The area links the source-backed customer and subscription routes and investigation flow.",
            "accrue_admin/lib/accrue_admin/nav.ex",
            @area_story
          )
        ],
        story_refs: [@area_story],
        audit_refs: [@audit],
        production_renderer: "AccrueAdmin.Storybook.Areas.CustomerBilling.render/1",
        scenario_provider: "AccrueAdmin.Dev.AdminCatalog.CustomerBilling.catalog_entries/0"
      }
    end

    defp screen(id, route, renderer, job, provider, states, sources, anchors, groups, label) do
      %{
        id: id,
        tier: "Screen",
        parent_id: "area.customer-billing",
        source_refs:
          sources ++
            [
              ref(
                "Component contract",
                @registry,
                "group_contracts/0: #{Enum.join(groups, ", ")}"
              )
            ],
        route_keys: [route],
        nav_keys: [String.replace_suffix(route, "/:id", "")],
        section_anchors: anchors,
        registry_refs: Enum.map(groups, &"group:#{&1}"),
        audience: "Vendor billing support operator and Admin maintainer",
        job: job,
        workflow: [
          "Open #{label}",
          "Use the supported search, filter, or detail links",
          "Preserve the active owner scope when following a record"
        ],
        domain_language: ["customer", "subscription", "billed owner", "owner ID", "processor ID"],
        ownership: ownership(),
        evidence: [
          job_evidence(
            "The screen renders the named production owner with deterministic fixture facts.",
            "#{renderer} source and deterministic scenario adapter"
          ),
          %{
            type: "Synthetic demo scenario",
            claim:
              "This story shows the selected screen state and a synthetic current Admin context.",
            confidence: "high for static output",
            source_refs: sources,
            limit:
              "It does not establish mounted authorization, host identity, persistence, action dispatch, or provider completion."
          }
        ],
        confidence:
          "high for linked repository renderer; operator comprehension and live host identity unmeasured",
        unknowns: [
          "Host application identity is intentionally unknown.",
          "Mounted authorization, live-provider outcomes and operator comprehension are unmeasured."
        ],
        state_matrix:
          Enum.map(states, fn name ->
            state(
              name,
              true,
              "#{label} uses this state in its production-backed Storybook renderer.",
              hd(sources).path,
              @page_story
            )
          end),
        story_refs: [@page_story],
        audit_refs: [@audit],
        production_renderer: renderer,
        scenario_provider: provider
      }
    end

    defp flow do
      %{
        id: "flow.customer-subscription-investigation",
        tier: "Flow",
        parent_id: "area.customer-billing",
        source_refs: [
          ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/live/customers_live.ex",
            "customer_link/5 and data_table_filter/2"
          ),
          ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            "open_action_drawer/2, prepare_action/2, confirm_action/2, step_up_submit/2"
          ),
          ref(
            "Current repository behavior",
            "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
            "subscription collection return path and filter handler"
          )
        ],
        route_keys: ["/customers", "/customers/:id", "/subscriptions", "/subscriptions/:id"],
        nav_keys: ["/customers", "/subscriptions"],
        section_anchors: [
          "section.flow.customer-subscription.entry",
          "section.flow.customer-subscription.review",
          "section.flow.customer-subscription.action",
          "section.flow.customer-subscription.return"
        ],
        registry_refs: [
          "group:detail-header-metadata-actions",
          "group:drawer-form",
          "group:modal-confirm"
        ],
        audience: "Vendor billing support operator and Admin maintainer",
        job:
          "trace a customer question to subscription evidence, a bounded action result, and a context-preserving return",
        workflow: [
          "Enter from the customer or subscription list",
          "Actor: support operator; billed customer and owner remain separate",
          "Review the subscription, current scope and source evidence",
          "Review, complete step-up when required, and dispatch only a supported action",
          "Inspect confirmed, pending, failed, or unconfirmed output",
          "Recover from uncertainty using scoped activity and return with the existing filters"
        ],
        domain_language: [
          "current Admin",
          "billed customer",
          "billed owner",
          "event actor",
          "step-up",
          "pending",
          "unconfirmed"
        ],
        ownership: ownership(),
        evidence: [
          job_evidence(
            "The source exposes review, step-up, dispatch, result and return stages for the selected subscription job.",
            "SubscriptionLive and SubscriptionsLive source handlers"
          ),
          %{
            type: "Synthetic demo scenario",
            claim: "The ordered story shows static production screen compositions for each step.",
            confidence: "high for composition and copy",
            source_refs: [ref("Synthetic demo scenario", @flow_story, "ordered steps")],
            limit:
              "Static rendering does not invoke events, establish authorization, or prove a provider outcome."
          }
        ],
        confidence:
          "high for source-backed sequence; real-world operator comprehension and external outcome unknown",
        unknowns: [
          "Host identity is unknown.",
          "Whether a live provider confirms an action is external and unverified.",
          "Operator comprehension and recovery preference are unmeasured."
        ],
        state_matrix: [
          state(
            "journey",
            true,
            "The flow presents each supported production composition and a return path without dispatching events.",
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            @flow_story
          )
        ],
        story_refs: [@flow_story],
        audit_refs: [@audit],
        production_renderer: "AccrueAdmin.Storybook.Flows.CustomerBilling.render/1",
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios"
      }
    end

    defp ownership do
      %{
        billed_customer: "customer represented by the synthetic billing fixture",
        billed_owner:
          "organization scope represented by the fixture; raw owner ID is shown as observed data",
        current_admin: "synthetic support operator; mounted authorization is unverified",
        event_actor: "unknown unless a source event identifies one"
      }
    end

    defp job_evidence(claim, locator) do
      %{
        type: "Owner / brand direction",
        claim: claim,
        confidence: "high for selected direction; prevalence is unknown",
        source_refs: [ref("Owner / brand direction", @jobs, locator)],
        limit:
          "The roadmap prioritizes this job but does not establish its prevalence or operator comprehension."
      }
    end

    defp state(name, applicable, reason, source, story),
      do: %{name: name, applicable: applicable, reason: reason, source: source, story: story}

    defp ref(type, path, locator), do: %{type: type, path: path, locator: locator}
  end
end
