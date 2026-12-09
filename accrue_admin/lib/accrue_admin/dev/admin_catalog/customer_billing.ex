if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog.CustomerBilling do
    @moduledoc false

    @audit ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"
    @page_story "storybook/pages/customer_billing.story.exs"
    @customer_detail_story "storybook/pages/customer.story.exs"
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
          "find a customer by name, email, or ID and check their default payment method",
          "AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios",
          [
            state(
              "overview",
              true,
              "The customer list opens with no search or filters in a populated organization.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              "storybook/pages/customers/overview.story.exs"
            ),
            state(
              "busy",
              true,
              "An operator browses an unfiltered directory of established dental practices with mixed payment-method states.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              "storybook/pages/customers/overview.story.exs"
            ),
            state(
              "by_payment_provider",
              true,
              "An operator narrows a mixed directory to its Braintree customer records.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              "storybook/pages/customers/overview.story.exs"
            ),
            state(
              "browse",
              true,
              "The selected organization's customer list opens before entering a search.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              @page_story
            ),
            state(
              "default",
              true,
              "The production list renders rows in the organization scope represented by the fixture.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              @page_story
            ),
            state(
              "filtered_empty",
              true,
              "A search query finds no matching customer rows and the editable filters remain visible.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              @page_story
            ),
            state(
              "loading",
              true,
              "The loading view mirrors the name, email, ID, and payment-method shape of the customer rows.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              @page_story
            ),
            state(
              "long_content",
              true,
              "The production list renders a long Unicode name and hostile-looking display text as escaped text.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              @page_story
            ),
            state(
              "duplicate_labels",
              true,
              "Distinct fixture records intentionally share the same customer display label.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              @page_story
            ),
            not_applicable_state(
              "permission_disabled",
              "Authorization is resolved by the mounted host/session boundary and this static render does not mount or impersonate it.",
              "accrue_admin/lib/accrue_admin/router.ex"
            ),
            state(
              "read_failure",
              true,
              "A simulated database read connection error shows why the list couldn’t load and how to retry.",
              "accrue_admin/lib/accrue_admin/components/data_table.ex",
              "storybook/pages/customers/overview.story.exs"
            ),
            not_applicable_state(
              "stale_evidence",
              "The collection lists local records; evidence freshness belongs to the customer or subscription detail state and remains source-limited.",
              "accrue_admin/lib/accrue_admin/queries/customers.ex"
            ),
            not_applicable_state(
              "viewport_320",
              "This renderer does not control CSS viewport width; the adjacent 320/321 px boundary remains unmeasured here.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex"
            ),
            not_applicable_state(
              "viewport_321",
              "This renderer does not control CSS viewport width; the adjacent 320/321 px boundary remains unmeasured here.",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex"
            )
          ],
          [
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/customers\", CustomersLive, :index)"
            ),
            ref(
              "Current repository behavior",
              "accrue_admin/lib/accrue_admin/live/customers_live.ex",
              "render/1, customer_filter_fields/4, owner_type_filter_fields/3"
            )
          ],
          [
            "section.customer-billing.customer-search",
            "section.customer-billing.customer-results",
            "section.customer-billing.customer-empty"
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
            "long_content",
            not_applicable_state(
              "loading",
              "The whole-page fixture renders settled production output; mount/async loading requires a mounted LiveView.",
              "accrue_admin/lib/accrue_admin/live/customer_live.ex",
              @customer_detail_story
            ),
            not_applicable_state(
              "permission_disabled",
              "The page renderer receives fixture assigns after host/session authorization; it cannot prove a denied mounted session.",
              "accrue_admin/lib/accrue_admin/router.ex",
              @customer_detail_story
            ),
            not_applicable_state(
              "viewport_320",
              "Static page rendering cannot set or measure a browser viewport; 320 px remains unverified.",
              "accrue_admin/lib/accrue_admin/live/customer_live.ex",
              @customer_detail_story
            ),
            not_applicable_state(
              "viewport_321",
              "Static page rendering cannot set or measure a browser viewport; 321 px remains unverified.",
              "accrue_admin/lib/accrue_admin/live/customer_live.ex",
              @customer_detail_story
            )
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
            "section.customer-billing.customer-identity",
            "section.customer-billing.customer-record-sets",
            "section.customer-billing.customer-evidence",
            "section.customer-billing.customer-actions"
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
          [
            state(
              "default",
              true,
              "The default past-due or ending queue renders a source-backed row in the selected organization scope.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
              @page_story
            ),
            state(
              "all",
              true,
              "The existing all-view query renders rows without the default queue status restriction.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
              @page_story
            ),
            state(
              "filtered_empty",
              true,
              "A real customer search finds no matching subscriptions while preserving the filter and reset affordance.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
              @page_story
            ),
            state(
              "loading",
              true,
              "The existing test-only loading fixture selects the production DataTable skeleton.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
              @page_story
            ),
            state(
              "long_content",
              true,
              "The production list renders a long customer label and processor identity as escaped row text.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
              @page_story
            ),
            state(
              "duplicate_labels",
              true,
              "Distinct subscription records intentionally share a customer display label.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
              @page_story
            ),
            not_applicable_state(
              "permission_disabled",
              "Authorization is resolved by the mounted host/session boundary and this static render does not mount or impersonate it.",
              "accrue_admin/lib/accrue_admin/router.ex"
            ),
            not_applicable_state(
              "read_failure",
              "The DataTable has retry UI for Repo read failures, but inducing a Repo outage is outside deterministic static rendering.",
              "accrue_admin/lib/accrue_admin/components/data_table.ex"
            ),
            not_applicable_state(
              "stale_evidence",
              "The queue displays the local subscription projection; event freshness and provider state are represented on the detail screen.",
              "accrue_admin/lib/accrue_admin/queries/subscriptions.ex"
            ),
            not_applicable_state(
              "viewport_320",
              "This renderer does not control CSS viewport width; the adjacent 320/321 px boundary remains unmeasured here.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
            ),
            not_applicable_state(
              "viewport_321",
              "This renderer does not control CSS viewport width; the adjacent 320/321 px boundary remains unmeasured here.",
              "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
            )
          ],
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
            "section.customer-billing.subscription-filters",
            "section.customer-billing.subscription-queue",
            "section.customer-billing.subscription-empty"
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
            "Nav.items/2: Customers and Subscriptions destinations"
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

    # credo:disable-for-next-line Credo.Check.Refactor.FunctionArity
    defp screen(id, route, renderer, job, provider, states, sources, anchors, groups, label) do
      story_ref = if id == "screen.customer.detail", do: @customer_detail_story, else: @page_story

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
          Enum.map(states, fn
            %{name: _name} = state_row ->
              state_row

            name ->
              state(
                name,
                true,
                "#{label} uses this state in its production-backed Storybook renderer.",
                hd(sources).path,
                story_ref
              )
          end),
        state_dimensions: state_dimensions(id),
        supported_controls: supported_controls(id),
        excluded_controls: excluded_controls(id),
        responsive_boundaries: %{
          widths_css_px: [320, 321],
          result: "not measured by static rendering",
          reason:
            "The story can preserve long content and structure; it cannot establish viewport fit or operator comprehension."
        },
        adversarial_fixtures: %{
          owner_identity:
            "Synthetic organization scope is explicit; mapping the raw billed-owner UUID to a host identity remains unknown.",
          unicode: "Japanese and emoji text are rendered in deterministic fixture names and IDs.",
          hostile_text:
            "A display name resembles executable HTML and must render as escaped text.",
          duplicate_labels: "Different persisted records intentionally share a display label.",
          empty_groups:
            "Customer detail has an empty-record state that keeps the record-set group visible."
        },
        story_refs: [story_ref],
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
          "section.customer-billing.flow-entry",
          "section.customer-billing.flow-review",
          "section.customer-billing.flow-action",
          "section.customer-billing.flow-recovery",
          "section.customer-billing.flow-return"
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
        scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios",
        flow_contract: flow_contract()
      }
    end

    defp state_dimensions("screen.customer.collection") do
      %{
        success: %{
          states: [
            "overview",
            "busy",
            "by_payment_provider",
            "default",
            "long_content",
            "duplicate_labels"
          ],
          source: "accrue_admin/lib/accrue_admin/live/customers_live.ex"
        },
        empty: %{
          states: ["filtered_empty"],
          source: "accrue_admin/lib/accrue_admin/live/customers_live.ex"
        },
        loading: %{
          states: ["loading"],
          source:
            "accrue_admin/lib/accrue_admin/live/customers_live.ex:phase197_loading_fixture?/1"
        },
        permission_disabled: %{
          applicable: false,
          reason:
            "Mounted authorization is owned by the host session and is not fabricated in a static renderer."
        },
        failure: %{
          states: ["read_failure"],
          source: "accrue_admin/lib/accrue_admin/components/data_table.ex"
        },
        unknown_stale_evidence: %{
          applicable: false,
          reason:
            "Collections show local rows; detail stories own evidence completeness and freshness caveats."
        },
        boundary: %{
          states: ["viewport_320", "viewport_321"],
          applicable: false,
          reason: "Viewport behavior is not measurable through static rendering."
        },
        long_content: %{
          states: ["long_content"],
          source: "accrue_admin/lib/accrue_admin/live/customers_live.ex"
        }
      }
    end

    defp state_dimensions("screen.subscription.collection") do
      %{
        success: %{
          states: ["default", "all", "long_content", "duplicate_labels"],
          source: "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
        },
        empty: %{
          states: ["filtered_empty"],
          source: "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
        },
        loading: %{
          states: ["loading"],
          source:
            "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex:phase196_loading_fixture?/1"
        },
        permission_disabled: %{
          applicable: false,
          reason:
            "Mounted authorization is owned by the host session and is not fabricated in a static renderer."
        },
        failure: %{
          applicable: false,
          reason:
            "Retry UI is source-backed, but a Repo read outage is not induced by the deterministic fixture."
        },
        unknown_stale_evidence: %{
          applicable: false,
          reason:
            "The list shows local projection rows; detail stories own evidence completeness and freshness caveats."
        },
        boundary: %{
          states: ["viewport_320", "viewport_321"],
          applicable: false,
          reason: "Viewport behavior is not measurable through static rendering."
        },
        long_content: %{
          states: ["long_content"],
          source: "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
        }
      }
    end

    defp state_dimensions("screen.customer.detail") do
      %{
        success: %{
          states: ["launch"],
          source: "accrue_admin/lib/accrue_admin/live/customer_live.ex"
        },
        empty: %{
          states: ["empty_records"],
          source: "accrue_admin/storybook/_support/customer_page_scenarios.ex"
        },
        failure: %{
          states: ["action_failed"],
          source: "accrue_admin/storybook/_support/customer_page_scenarios.ex"
        },
        unknown_stale_evidence: %{
          states: ["incomplete_evidence", "evidence_unavailable"],
          source: "accrue_admin/storybook/_support/customer_page_scenarios.ex"
        },
        loading: %{
          applicable: false,
          reason:
            "The whole-page fixture renders settled output; mounted async loading is not fabricated."
        },
        permission_disabled: %{
          applicable: false,
          reason:
            "Mounted authorization belongs to the host/session boundary and is not represented by static assigns."
        },
        boundary: %{
          states: ["viewport_320", "viewport_321"],
          applicable: false,
          reason: "The browser viewport is not available to static page rendering."
        },
        long_content: %{
          states: ["long_content"],
          source: "accrue_admin/storybook/_support/customer_page_scenarios.ex"
        }
      }
    end

    defp state_dimensions(_id), do: %{}

    defp supported_controls("screen.customer.collection"),
      do:
        collection_controls(
          "CustomersLive",
          "accrue_admin/lib/accrue_admin/live/customers_live.ex"
        )

    defp supported_controls("screen.subscription.collection"),
      do:
        collection_controls(
          "SubscriptionsLive",
          "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
        )

    defp supported_controls("screen.customer.detail") do
      live_controls("accrue_admin/lib/accrue_admin/live/customer_live.ex", "CustomerLive", [
        {"load_activity", "Load scoped customer activity"},
        {"load_raw_json", "Load customer raw JSON"}
      ])
    end

    defp supported_controls("screen.subscription.detail") do
      live_controls(
        "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
        "SubscriptionLive",
        [
          {"open_action_drawer", "Open supported subscription action review"},
          {"prepare_action", "Prepare reviewed subscription action"},
          {"confirm_action", "Confirm the staged action"},
          {"cancel_pending_action", "Cancel action review"},
          {"step_up_submit", "Submit the step-up challenge"},
          {"step_up_dismiss", "Dismiss the step-up challenge"},
          {"step_up_escape", "Dismiss step-up challenge with Escape"},
          {"load_activity", "Load scoped subscription activity"},
          {"load_raw_json", "Load subscription raw JSON"}
        ]
      )
    end

    defp supported_controls(_id), do: []

    defp collection_controls(owner, path) do
      [
        %{
          control: "search and filter fields",
          event: "data_table_filter",
          handler: "#{owner}.handle_event/3",
          source: "accrue_admin/lib/accrue_admin/components/data_table.ex:filter_toolbar/1",
          event_kind: ["phx-change", "phx-submit"]
        },
        %{
          control: "load another page",
          event: "load-more",
          handler: "AccrueAdmin.Components.DataTable.handle_event/3",
          source: "accrue_admin/lib/accrue_admin/components/data_table.ex:handle_event/3",
          event_kind: ["phx-click"]
        },
        %{
          control: "retry a failed row read",
          event: "retry-read",
          handler: "AccrueAdmin.Components.DataTable.handle_event/3",
          source: "accrue_admin/lib/accrue_admin/components/data_table.ex:handle_event/3",
          event_kind: ["phx-click"],
          condition: "only present when the corresponding read fails"
        },
        %{
          control: "pagination viewport observer",
          event: nil,
          handler: "Pagination JavaScript hook",
          source: "accrue_admin/lib/accrue_admin/components/data_table.ex:Pagination hook",
          event_kind: ["phx-hook"],
          reason:
            "Internal viewport observer; it requests a page but is not a direct operator command."
        }
      ]
      |> Enum.map(&Map.put(&1, :screen_source, path))
    end

    defp live_controls(path, owner, events) do
      Enum.map(events, fn {event, control} ->
        %{
          control: control,
          event: event,
          handler: "#{owner}.handle_event/3",
          source: path,
          event_kind: event_kind(event)
        }
      end)
    end

    defp event_kind("step_up_escape"), do: ["phx-window-keydown"]
    defp event_kind("step_up_submit"), do: ["phx-submit"]
    defp event_kind("prepare_action"), do: ["phx-submit"]
    defp event_kind(_event), do: ["phx-click"]

    defp excluded_controls("screen.customer.collection") do
      [
        %{
          control: "user sorting",
          reason:
            "Customers are ordered by inserted_at and id in the query; the screen exposes no sort selection.",
          source: "accrue_admin/lib/accrue_admin/queries/customers.ex:list/1"
        },
        %{
          control: "row selection",
          reason: "CustomersLive does not enable DataTable selection for this collection.",
          source: "accrue_admin/lib/accrue_admin/live/customers_live.ex:DataTable invocation"
        }
      ]
    end

    defp excluded_controls("screen.subscription.collection") do
      [
        %{
          control: "user sorting",
          reason:
            "Subscriptions are ordered by inserted_at and id in the query; the screen exposes no sort selection.",
          source: "accrue_admin/lib/accrue_admin/queries/subscriptions.ex:list/1"
        },
        %{
          control: "row selection",
          reason: "SubscriptionsLive does not enable DataTable selection for this collection.",
          source: "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex:DataTable invocation"
        }
      ]
    end

    defp excluded_controls("screen.customer.detail") do
      [
        %{
          control: "payment-method action buttons",
          event: "open_payment_method_action",
          reason:
            "The existing CustomerPageScenarios keep payment_methods empty, so conditional action buttons do not appear in these catalog variations.",
          source:
            "accrue_admin/lib/accrue_admin/live/customer_live.ex:payment_method_action_rows/2"
        },
        %{
          control: "payment-method synchronization event",
          event: "sync_payment_methods",
          reason:
            "A server handler exists, but the reviewed detail template has no bound user-facing phx event for it.",
          source: "accrue_admin/lib/accrue_admin/live/customer_live.ex:handle_event/3"
        }
      ]
    end

    defp excluded_controls("screen.subscription.detail"), do: []

    defp excluded_controls(_id), do: []

    defp flow_contract do
      %{
        actor_roles: %{
          current_admin: "synthetic support operator; live role and authorization are unverified",
          event_actor: "unknown until a source event records one",
          billed_customer: "the customer record represented in the fixture",
          billed_owner:
            "the organization owner ID is shown as raw data; host identity mapping is unknown"
        },
        scope: %{
          mode: "organization",
          source: "OwnerScope fixture representing selected organization",
          preserved_context: ["org", "view", "status", "q", "customer_id"]
        },
        evidence_limit:
          "Screen compositions are static. No event, authorization decision, persistence or provider outcome is performed.",
        steps: [
          flow_step(
            1,
            "customer-browse",
            "screen.customer.collection",
            "browse",
            "Open Customers",
            nil,
            nil,
            "accrue_admin/lib/accrue_admin/live/customers_live.ex"
          ),
          flow_step(
            2,
            "customer-entry",
            "screen.customer.collection",
            "default",
            "Find the customer",
            "data_table_filter",
            "CustomersLive.handle_event/3",
            "accrue_admin/lib/accrue_admin/live/customers_live.ex"
          ),
          flow_step(
            3,
            "customer-review",
            "screen.customer.detail",
            "launch",
            "Review related records and owner scope",
            nil,
            nil,
            "accrue_admin/lib/accrue_admin/live/customer_live.ex"
          ),
          flow_step(
            4,
            "subscription-queue",
            "screen.subscription.collection",
            "all",
            "Open the scoped subscription queue",
            "data_table_filter",
            "SubscriptionsLive.handle_event/3",
            "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
          ),
          flow_step(
            5,
            "action-review",
            "screen.subscription.detail",
            "review_cancel_now",
            "Review the action and target facts",
            "prepare_action",
            "SubscriptionLive.handle_event/3",
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            6,
            "step-up",
            "screen.subscription.detail",
            "awaiting_step_up",
            "Complete the source-supported step-up challenge",
            "step_up_submit",
            "SubscriptionLive.handle_event/3",
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            7,
            "dispatch",
            "screen.subscription.detail",
            "dispatching",
            "Observe the dispatching presentation without dispatching",
            "confirm_action",
            "SubscriptionLive.handle_event/3",
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            8,
            "confirmed-result",
            "screen.subscription.detail",
            "result_confirmed",
            "Inspect a confirmed result presentation",
            nil,
            nil,
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            9,
            "pending-result",
            "screen.subscription.detail",
            "result_pending",
            "Inspect a pending result that is not yet confirmed",
            nil,
            nil,
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            10,
            "failed-result",
            "screen.subscription.detail",
            "result_failed",
            "Inspect a definitive failure presentation",
            nil,
            nil,
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            11,
            "uncertain-result",
            "screen.subscription.detail",
            "result_unconfirmed",
            "Inspect an unconfirmed result and avoid assuming retry is safe",
            nil,
            nil,
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            12,
            "recovery-activity",
            "screen.subscription.detail",
            "result_unconfirmed",
            "Inspect scoped activity before deciding whether another action is needed",
            "load_activity",
            "SubscriptionLive.handle_event/3",
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
          ),
          flow_step(
            13,
            "context-return",
            "screen.subscription.collection",
            "all",
            "Return to the same organization scope and all-subscriptions view",
            nil,
            nil,
            "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"
          )
        ],
        controls: [
          %{
            screen_id: "screen.customer.collection",
            control: "search and filter fields",
            event: "data_table_filter",
            handler: "CustomersLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/components/data_table.ex:filter_toolbar/1",
            event_kind: ["phx-change", "phx-submit"]
          },
          %{
            screen_id: "screen.customer.detail",
            control: "Load customer activity",
            event: "load_activity",
            handler: "CustomerLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/customer_live.ex",
            event_kind: ["phx-click"]
          },
          %{
            screen_id: "screen.customer.detail",
            control: "Load customer raw JSON",
            event: "load_raw_json",
            handler: "CustomerLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/customer_live.ex",
            event_kind: ["phx-click"]
          },
          %{
            screen_id: "screen.subscription.collection",
            control: "Search and filter fields",
            event: "data_table_filter",
            handler: "SubscriptionsLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/components/data_table.ex:filter_toolbar/1",
            event_kind: ["phx-change", "phx-submit"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Open supported action review",
            event: "open_action_drawer",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-click"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Prepare action review",
            event: "prepare_action",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-submit"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Confirm staged action",
            event: "confirm_action",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-click"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Cancel action review",
            event: "cancel_pending_action",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-click"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Submit step-up challenge",
            event: "step_up_submit",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-submit"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Dismiss the step-up challenge",
            event: "step_up_dismiss",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex",
            event_kind: ["phx-click"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Escape from step-up",
            event: "step_up_escape",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-window-keydown"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Load subscription activity",
            event: "load_activity",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-click"]
          },
          %{
            screen_id: "screen.subscription.detail",
            control: "Load subscription raw JSON",
            event: "load_raw_json",
            handler: "SubscriptionLive.handle_event/3",
            source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            event_kind: ["phx-click"]
          }
        ],
        internal_or_excluded_controls: [
          %{
            screen_id: "screen.customer.detail",
            event: "sync_payment_methods",
            reason:
              "A server handler exists but is not bound to a visible phx event in the reviewed template.",
            source: "accrue_admin/lib/accrue_admin/live/customer_live.ex"
          },
          %{
            screen_id: "screen.customer.collection",
            event: "Pagination",
            reason:
              "The hook observes the viewport and requests more rows; it is an internal browser mechanism rather than a direct user action.",
            source: "accrue_admin/lib/accrue_admin/components/data_table.ex"
          }
        ],
        outcomes: ["confirmed", "pending", "failed", "unconfirmed"],
        recovery: %{
          event: "load_activity",
          handler: "SubscriptionLive.handle_event/3",
          source: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
          rule:
            "Inspect scoped activity before deciding whether another action is needed; no automatic retry."
        },
        return_context: %{
          entry_id: "screen.subscription.collection",
          state: "all",
          preserves: ["organization scope", "view", "filters"],
          href: "/billing/subscriptions?org=storybook-customer-billing&view=all"
        }
      }
    end

    defp flow_step(order, id, entry_id, state_name, decision, event, handler, source) do
      %{
        order: order,
        id: id,
        entry_id: entry_id,
        state: state_name,
        decision: decision,
        event: event,
        handler: handler,
        source: source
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

    defp not_applicable_state(name, reason, source),
      do: not_applicable_state(name, reason, source, @page_story)

    defp not_applicable_state(name, reason, source, story),
      do: state(name, false, reason, source, story)

    defp ref(type, path, locator), do: %{type: type, path: path, locator: locator}
  end
end
