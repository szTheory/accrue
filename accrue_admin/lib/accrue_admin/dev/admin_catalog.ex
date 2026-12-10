if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.AdminCatalog do
    @moduledoc """
    Source-linked JTBD records for the Phoenix Storybook catalog.

    Component and group details remain owned by `ComponentRegistry`; this module adds
    route, navigation, job, ownership, evidence, and story crosswalks around those facts.
    """

    alias AccrueAdmin.Dev.ComponentRegistry

    @type source_ref :: %{
            type: String.t(),
            path: String.t(),
            locator: String.t()
          }

    @type evidence :: %{
            type: String.t(),
            claim: String.t(),
            confidence: String.t(),
            source_refs: [source_ref()],
            limit: String.t()
          }

    @type state :: %{
            name: String.t(),
            applicable: boolean(),
            reason: String.t(),
            source: String.t(),
            story: String.t()
          }

    @type ownership :: %{
            billed_customer: String.t(),
            billed_owner: String.t(),
            current_admin: String.t(),
            event_actor: String.t()
          }

    @type entry :: %{
            id: String.t(),
            tier: String.t(),
            parent_id: String.t() | nil,
            source_refs: [source_ref()],
            route_keys: [String.t()],
            nav_keys: [String.t()],
            section_anchors: [String.t()],
            registry_refs: [String.t()],
            audience: String.t(),
            job: String.t(),
            workflow: [String.t()],
            domain_language: [String.t()],
            ownership: ownership(),
            evidence: [evidence()],
            confidence: String.t(),
            unknowns: [String.t()],
            state_matrix: [state()],
            story_refs: [String.t()],
            audit_refs: [String.t()],
            production_renderer: String.t(),
            scenario_provider: String.t()
          }

    @tiers ["Primitive", "Pattern", "Area", "Screen", "Flow"]
    @subscription_id "screen.subscription.detail"
    @subscription_story "storybook/pages/subscription.story.exs"
    @registry_path "accrue_admin/lib/accrue_admin/dev/component_registry.ex"
    @component_story "storybook/components/component_registry.story.exs"
    @group_story "storybook/groups/component_groups.story.exs"
    @audit_path ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"
    @standalone_story_links %{
      "storybook/components/action_menu.story.exs" =>
        "pattern.group.detail-header-metadata-actions",
      "storybook/components/button.story.exs" => "primitive.button",
      "storybook/components/breadcrumbs.story.exs" => "primitive.breadcrumbs",
      "storybook/components/disclosure.story.exs" => "primitive.disclosure",
      "storybook/components/filter_field.story.exs" => "pattern.group.toolbar-search-filter-sort",
      "storybook/components/filter_chip.story.exs" => "pattern.group.toolbar-search-filter-sort",
      "storybook/components/id_badge.story.exs" => "primitive.id-badge",
      "storybook/components/detail.story.exs" => "pattern.group.detail-header-metadata-actions",
      "storybook/components/overlay.story.exs" => "pattern.group.modal-confirm",
      "storybook/components/page_header.story.exs" =>
        "pattern.group.page-header-actions-breadcrumbs",
      "storybook/groups/active_organization.story.exs" =>
        "pattern.group.page-header-actions-breadcrumbs",
      "storybook/groups/identity_verification.story.exs" => "pattern.group.modal-confirm",
      "storybook/groups/sidebar.story.exs" => "pattern.group.page-header-actions-breadcrumbs",
      "storybook/groups/audit_event_filters.story.exs" =>
        "pattern.group.toolbar-search-filter-sort",
      "storybook/sections/payment_detail/payment_overview.story.exs" => "screen.payment.detail",
      "storybook/sections/payment_detail/fee_breakdown.story.exs" => "screen.payment.detail",
      "storybook/sections/payment_detail/payment_diagnostics.story.exs" =>
        "screen.payment.detail",
      "storybook/sections/payment_detail/payment_activity.story.exs" => "screen.payment.detail",
      "storybook/sections/payment_detail/payment_data.story.exs" => "screen.payment.detail",
      "storybook/sections/payment_detail/refunds.story.exs" => "screen.payment.detail",
      "storybook/groups/payments/refund_request.story.exs" => "screen.payment.detail",
      "storybook/groups/payments/refund_outcome.story.exs" => "screen.payment.detail",
      "storybook/groups/payments/active_filters.story.exs" =>
        "pattern.group.table-empty-loading-error-pagination",
      "storybook/groups/subscription_detail.story.exs" =>
        "pattern.group.detail-header-metadata-actions",
      "storybook/groups/subscriptions_collection.story.exs" =>
        "pattern.group.table-empty-loading-error-pagination",
      "storybook/pages/customer.story.exs" => "screen.customer.detail",
      "storybook/components/window_selector.story.exs" => "pattern.group.tabs-subviews",
      "storybook/groups/collection_controls.story.exs" =>
        "pattern.group.toolbar-search-filter-sort",
      "storybook/groups/detail_summary.story.exs" =>
        "pattern.group.detail-header-metadata-actions",
      "storybook/groups/display_preferences.story.exs" =>
        "pattern.group.page-header-actions-breadcrumbs",
      "storybook/pages/audit_events/event_detail.story.exs" => "screen.event.detail",
      "storybook/pages/audit_events/overview.story.exs" => "screen.event.collection",
      "storybook/pages/connect/connected_account_detail.story.exs" =>
        "screen.connected-account.detail",
      "storybook/pages/connect/overview.story.exs" => "screen.connected-account.collection",
      "storybook/pages/coupons/coupon_detail.story.exs" => "screen.coupon.detail",
      "storybook/pages/coupons/overview.story.exs" => "screen.coupon.collection",
      "storybook/pages/customers/customer_detail.story.exs" => "screen.customer.detail",
      "storybook/pages/customers/overview.story.exs" => "screen.customer.collection",
      "storybook/pages/invoices/invoice_detail.story.exs" => "screen.invoice.detail",
      "storybook/pages/invoices/overview.story.exs" => "screen.invoice.collection",
      "storybook/pages/payment_recovery/overview.story.exs" => "screen.recovery.overview",
      "storybook/pages/payment_recovery/recovery_campaign.story.exs" =>
        "screen.recovery.campaign",
      "storybook/pages/payments/overview.story.exs" => "screen.payment.collection",
      "storybook/pages/payments/payment_detail.story.exs" => "screen.payment.detail",
      "storybook/pages/promotion_codes/overview.story.exs" => "screen.promotion-code.collection",
      "storybook/pages/promotion_codes/promotion_code_detail.story.exs" =>
        "screen.promotion-code.detail",
      "storybook/pages/recent_activity.story.exs" => "screen.activity-development.dashboard",
      "storybook/pages/subscriptions/overview.story.exs" => "screen.subscription.collection",
      "storybook/pages/subscriptions/subscription_detail.story.exs" =>
        "screen.subscription.detail",
      "storybook/pages/webhooks/overview.story.exs" => "screen.webhook.collection",
      "storybook/pages/webhooks/webhook_detail.story.exs" => "screen.webhook.detail"
    }
    @rendered_group_links %{
      "sidebar-group-section-customer-billing" => "area.customer-billing",
      "sidebar-group-section-recovery" => "area.recovery-analytics",
      "sidebar-group-section-audit" => "area.audit-delivery",
      "sidebar-group-section-developer" => "area.activity-development",
      "sidebar-group-section-catalog" => "area.commercial",
      "sidebar-group-section-connect" => "area.connected-accounts"
    }
    @registry_reference_dispositions %{
      "group:related-resources-empty" => %{
        reason:
          "This empty related-resource state is screen-specific markup, not a ComponentRegistry contract.",
        owner: "AccrueAdmin maintainers",
        source_ref: %{
          type: "screen template",
          path: "accrue_admin/lib/accrue_admin/live/webhook_live.ex",
          locator: "related-resources empty state"
        }
      }
    }

    @doc "Returns all compiled area fragments, the subscription tracer, and registry-derived entries."
    @spec entries() :: [entry()]
    def entries do
      (primitive_entries() ++ pattern_entries() ++ area_entries() ++ [subscription_entry()])
      |> normalize_area_section_anchors()
      |> link_standalone_stories()
      |> link_rendered_groups()
      |> apply_registry_reference_dispositions()
      |> add_screen_responsive_boundaries()
      |> Enum.sort_by(fn entry -> {Enum.find_index(@tiers, &(&1 == entry.tier)), entry.id} end)
    end

    @doc "Fetches one catalog record or raises with the requested ID and available IDs."
    @spec entry!(String.t()) :: entry()
    def entry!(id) when is_binary(id) do
      case Enum.find(entries(), &(&1.id == id)) do
        nil ->
          available = entries() |> Enum.map(& &1.id) |> Enum.join(", ")

          raise ArgumentError,
                "unknown Admin catalog entry #{inspect(id)}; available IDs: #{available}"

        entry ->
          entry
      end
    end

    @doc "Normalizes independently harvested runtime and Storybook sources without dropping duplicate identities."
    @spec source_rows(map()) :: [map()]
    def source_rows(sources) when is_map(sources) do
      [:router, :nav, :group, :registry, :story, :story_module, :storybook_entry]
      |> Enum.flat_map(fn source ->
        values =
          Map.get(
            sources,
            source,
            case source do
              :story -> Map.get(sources, :stories, [])
              :group -> Map.get(sources, :groups, [])
              _ -> []
            end
          )

        source_values(source, values)
        |> Enum.map(fn value ->
          %{
            source: source,
            key: source_key(source, value),
            reference_keys: source_reference_keys(source, value),
            source_ref: source_reference(source, value),
            value: value
          }
        end)
      end)
    end

    @doc "Compares independent runtime source sets with catalog links and explicit source-backed exclusions."
    @spec reconciliation(map()) :: map()
    def reconciliation(sources) when is_map(sources) do
      rows = source_rows(sources)
      entries = entries()
      exclusions = exclusions(sources)
      duplicate_keys = duplicate_source_keys(rows)
      invalid_source_rows = Enum.filter(rows, &blank?(&1.key))

      resolved =
        Enum.map(rows, fn row ->
          entry_ids = matching_entries(row, entries) |> Enum.map(& &1.id)
          exclusion_ids = matching_exclusions(row, exclusions, sources) |> Enum.map(& &1.id)

          status =
            cond do
              entry_ids != [] and exclusion_ids != [] -> :covered_with_disposition
              entry_ids != [] -> :covered
              exclusion_ids != [] -> :excluded
              true -> :missing
            end

          row
          |> Map.put(:entry_ids, entry_ids)
          |> Map.put(:exclusion_ids, exclusion_ids)
          |> Map.put(:status, status)
          |> Map.put(:diagnostic, row_diagnostic(row, status))
        end)

      missing = Enum.filter(resolved, &(&1.status == :missing))
      covered = Enum.filter(resolved, &(&1.status in [:covered, :covered_with_disposition]))
      excluded = Enum.filter(resolved, &(&1.status == :excluded))
      invalid_exclusions = invalid_exclusions(exclusions)
      stale_exclusions = stale_exclusions(exclusions, rows, sources)
      stale_links = stale_catalog_links(entries, rows)
      orphan_parents = orphan_parents(entries, rows)

      complete? =
        missing == [] and duplicate_keys == [] and invalid_source_rows == [] and
          invalid_exclusions == [] and stale_exclusions == [] and stale_links == [] and
          orphan_parents == []

      %{
        complete?: complete?,
        covered: covered,
        excluded: excluded,
        missing: missing,
        rows: resolved,
        duplicate_keys: duplicate_keys,
        invalid_source_rows: invalid_source_rows,
        exclusions: exclusions,
        invalid_exclusions: invalid_exclusions,
        stale_exclusions: stale_exclusions,
        stale_links: stale_links,
        orphan_parents: orphan_parents
      }
    end

    @doc "Raises actionable errors for duplicate IDs or malformed catalog records."
    @spec validate!() :: :ok
    def validate! do
      all = entries()
      ids = Enum.map(all, & &1.id)
      duplicates = ids -- Enum.uniq(ids)

      if duplicates != [] do
        raise ArgumentError,
              "duplicate Admin catalog IDs: #{Enum.uniq(duplicates) |> Enum.join(", ")}"
      end

      Enum.each(all, fn entry ->
        missing =
          ~w(id tier source_refs route_keys nav_keys section_anchors registry_refs audience job workflow domain_language ownership evidence confidence unknowns state_matrix story_refs audit_refs production_renderer scenario_provider)a
          |> Enum.reject(&Map.has_key?(entry, &1))

        if missing != [] do
          raise ArgumentError,
                "Admin catalog entry #{inspect(entry[:id])} is missing fields: #{inspect(missing)}"
        end

        roles = Map.keys(entry.ownership)
        expected_roles = [:billed_customer, :billed_owner, :current_admin, :event_actor]

        if Enum.sort(roles) != Enum.sort(expected_roles) do
          raise ArgumentError,
                "Admin catalog entry #{entry.id} must keep billed customer, billed owner, current Admin, and event actor separate"
        end
      end)

      :ok
    end

    @doc false
    @spec subscription_id() :: String.t()
    def subscription_id, do: @subscription_id

    defp primitive_entries do
      ComponentRegistry.entries()
      |> Enum.group_by(& &1.family)
      |> Enum.map(fn {family, records} ->
        states = records |> Enum.flat_map(&List.wrap(&1[:applicable_states])) |> Enum.uniq()
        na_states = records |> Enum.flat_map(&List.wrap(&1[:na_states]))

        %{
          id: "primitive.#{slug(family)}",
          tier: "Primitive",
          parent_id: nil,
          source_refs: [
            source_ref("Current repository behavior", @registry_path, "entries/0: #{family}")
          ],
          route_keys: [],
          nav_keys: [],
          section_anchors: [],
          registry_refs: Enum.map(records, &"#{&1.family}/#{&1.variant}"),
          audience: "Admin UI maintainer",
          job: "inspect the supported #{family} component variants and state contract",
          workflow: [
            "Open the component registry story",
            "Compare variants and applicable states"
          ],
          domain_language: [family],
          ownership: generic_ownership("reusable component"),
          evidence: [
            evidence(
              "Current repository behavior",
              "The component variant and state metadata comes from ComponentRegistry.",
              "high",
              [source_ref("Current repository behavior", @registry_path, "entries/0: #{family}")],
              "Registry metadata describes the component contract; it does not establish mounted authorization or adopter comprehension."
            )
          ],
          confidence: "high for registry metadata; operator comprehension unmeasured",
          unknowns: ["Operator comprehension and adopter preference are unmeasured."],
          state_matrix: registry_state_matrix(states, na_states),
          story_refs: [@component_story],
          audit_refs: [@audit_path],
          production_renderer: "AccrueAdmin.Storybook.Components.ComponentRegistry.render/1",
          scenario_provider: "AccrueAdmin.Dev.ComponentRegistry"
        }
      end)
    end

    defp pattern_entries do
      ComponentRegistry.group_contracts()
      |> Enum.map(fn contract ->
        source =
          source_ref(
            "Current repository behavior",
            @registry_path,
            "group_contracts/0: #{contract.slug}"
          )

        %{
          id: "pattern.group.#{slug(contract.slug)}",
          tier: "Pattern",
          parent_id: nil,
          source_refs: [source],
          route_keys: [],
          nav_keys: [],
          section_anchors: contract.locators,
          registry_refs: ["group:#{contract.slug}"],
          audience: "Admin UI maintainer",
          job: "inspect the #{contract.name} pattern contract and its required states",
          workflow: ["Open the component group story", "Review hierarchy and behavior contracts"],
          domain_language: contract.primary_components,
          ownership: generic_ownership("reusable pattern"),
          evidence: [
            evidence(
              "Current repository behavior",
              "The group name, required states, components, hierarchy, and behavior contracts come from ComponentRegistry.",
              "high",
              [source],
              "A static group contract does not prove that every mounted screen uses the pattern correctly."
            )
          ],
          confidence: "high for the source contract; screen adoption is checked by later plans",
          unknowns: ["Operator comprehension and adopter preference are unmeasured."],
          state_matrix:
            Enum.map(contract.required_states, fn state ->
              %{
                name: state,
                applicable: true,
                reason: "The source contract requires this pattern state.",
                source: @registry_path,
                story: @group_story
              }
            end),
          story_refs: [@group_story],
          audit_refs: [@audit_path],
          production_renderer: "AccrueAdmin.Storybook.Groups.ComponentGroups.render/1",
          scenario_provider: "AccrueAdmin.Dev.ComponentRegistry.group_contracts/0"
        }
      end)
    end

    defp area_entries do
      "Elixir.AccrueAdmin.Dev.AdminCatalog."
      |> compiled_modules()
      |> Enum.filter(&function_exported?(&1, :catalog_entries, 0))
      |> Enum.flat_map(&apply(&1, :catalog_entries, []))
    end

    defp normalize_area_section_anchors(entries) do
      Enum.map(entries, fn
        %{tier: "Area", section_records: [_ | _] = records} = entry ->
          anchors = Enum.map(records, &(Map.get(&1, :anchor) || Map.get(&1, :id)))
          Map.put(entry, :section_anchors, anchors)

        entry ->
          entry
      end)
    end

    defp compiled_modules(prefix) do
      application_modules =
        case :application.get_key(:accrue_admin, :modules) do
          {:ok, modules} -> modules
          _ -> []
        end

      loaded = Enum.map(:code.all_loaded(), fn {module, _file} -> module end)
      available = Enum.map(:code.all_available(), fn {module, _file, _loaded} -> module end)

      (application_modules ++ loaded ++ available)
      |> Enum.uniq()
      |> Enum.filter(fn module ->
        is_atom(module) and String.starts_with?(Atom.to_string(module), prefix) and
          Code.ensure_loaded?(module)
      end)
    end

    defp subscription_entry do
      source_refs = [
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/router.ex",
          "live(\"/subscriptions/:id\", SubscriptionLive, :show)"
        ),
        source_ref(
          "Current repository behavior",
          "accrue_admin/lib/accrue_admin/nav.ex",
          "items/3: Subscriptions destination"
        ),
        source_ref(
          "Synthetic demo scenario",
          "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
          "attributes/2"
        )
      ]

      %{
        id: @subscription_id,
        tier: "Screen",
        parent_id: "area.subscription-investigation",
        source_refs: source_refs,
        route_keys: ["/subscriptions/:id"],
        nav_keys: ["/subscriptions"],
        section_anchors: [],
        registry_refs: [],
        audience: "Vendor billing support operator and Admin maintainer",
        job: "understand subscription state and choose a supported next action",
        workflow: [
          "Enter from the subscription queue or a source-linked route",
          "Review the subscription state, owner scope, and evidence",
          "Choose a supported action and inspect its bounded result",
          "Return to the subscription queue with the current scope"
        ],
        domain_language: [
          "customer",
          "subscription",
          "billed owner",
          "current Admin",
          "event actor"
        ],
        ownership: %{
          billed_customer: "customer represented by the subscription fixture",
          billed_owner: "owner scope represented by the subscription fixture",
          current_admin: "fixture actor; mounted authorization is unverified",
          event_actor: "unknown unless a source event identifies one"
        },
        evidence: [
          evidence(
            "Owner / brand direction",
            "The selected support job is to understand subscription state and choose a supported next action.",
            "high for selected direction; job prevalence is unknown",
            [
              source_ref(
                "Owner / brand direction",
                ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
                "subscription support job"
              )
            ],
            "This priority is not evidence of job frequency or representativeness."
          ),
          evidence(
            "Current repository behavior",
            "The router exposes a subscription detail LiveView and the navigation exposes the subscription queue.",
            "high",
            Enum.take(source_refs, 2),
            "Repository evidence establishes source behavior, not operator comprehension."
          ),
          evidence(
            "Synthetic demo scenario",
            "SubscriptionPageScenarios supplies deterministic state facts to the production page renderer.",
            "high for the static render",
            [Enum.at(source_refs, 2)],
            "The fixture does not establish mounted authorization, persistence, action dispatch, or provider completion."
          )
        ],
        confidence:
          "claim-specific; route and renderer high, operator comprehension and adopter preference unmeasured",
        unknowns: [
          "Host identity beyond the represented billed-owner scope is unknown.",
          "Actual operator comprehension and adopter preference are unmeasured.",
          "A static scenario does not prove mounted authorization or provider completion."
        ],
        state_matrix: subscription_states(),
        story_refs: [@subscription_story],
        audit_refs: [@audit_path],
        production_renderer: "AccrueAdmin.Live.SubscriptionLive.subscription_page/1",
        scenario_provider: "AccrueAdmin.Storybook.SubscriptionPageScenarios"
      }
    end

    defp subscription_states do
      story = AccrueAdmin.Storybook.Pages.Subscription

      if Code.ensure_loaded?(story) and function_exported?(story, :variations, 0) do
        apply(story, :variations, [])
        |> Enum.map(fn variation ->
          name = to_string(variation.id)

          %{
            name: name,
            applicable: true,
            reason:
              "The existing production-backed story exposes this named state through a static whole-page render.",
            source: "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
            story: @subscription_story
          }
        end)
      else
        raise ArgumentError,
              "subscription catalog entry requires compiled AccrueAdmin.Storybook.Pages.Subscription variations"
      end
    end

    defp source_values(:registry, %{entries: entries} = registry) do
      List.wrap(entries) ++
        List.wrap(Map.get(registry, :groups, Map.get(registry, :group_contracts)))
    end

    defp source_values(:registry, values), do: List.wrap(values)
    defp source_values(_source, values), do: List.wrap(values)

    defp source_key(:router, %{route: route} = source) do
      router = Map.get(source, :router, "unknown-router")
      method = route |> Map.get(:verb, "*") |> to_string() |> String.upcase()
      path = Map.get(route, :path, "")
      {plug, action} = route_target(route)
      "#{router}|#{method}|#{path}|#{plug}|#{action}"
    end

    defp source_key(:router, %{path: path}), do: path

    defp source_key(:nav, %{href: href} = value) when is_binary(href) do
      "#{Map.get(value, :group, "")}::#{Map.get(value, :label, "")}::#{href}"
    end

    defp source_key(:story, %{path: path}), do: path
    defp source_key(:story_module, %{path: path, module: module}), do: "#{path}|#{module}"
    defp source_key(:storybook_entry, %{path: path}), do: path

    defp source_key(:group, %{id: id, hrefs: hrefs} = value),
      do: "#{group_mount(value)}#{id}::#{Enum.join(hrefs, ",")}"

    defp source_key(:group, %{id: id} = value), do: "#{group_mount(value)}#{id}"
    defp source_key(:group, %{group: group} = value), do: "#{group_mount(value)}#{group}"
    defp source_key(:registry, %{family: family, variant: variant}), do: "#{family}/#{variant}"
    defp source_key(:registry, %{slug: slug}), do: "group:#{slug}"
    defp source_key(_source, value) when is_binary(value), do: value
    defp source_key(_source, _value), do: nil

    defp source_reference_keys(:router, %{route: route} = source) do
      mount = Map.get(source, :mount, "/")
      path = Map.get(route, :path, "")

      [path, strip_mount(path, mount)]
      |> Enum.reject(&blank?/1)
      |> Enum.uniq()
    end

    defp source_reference_keys(:router, %{path: path}), do: [path]

    defp source_reference_keys(:nav, %{href: href} = value) when is_binary(href) do
      path = URI.parse(href).path || ""
      [path, strip_mount(path, Map.get(value, :mount, "/")), href] |> Enum.reject(&blank?/1)
    end

    defp source_reference_keys(:group, %{id: id} = value) do
      mount = Map.get(value, :mount, "/")
      hrefs = List.wrap(Map.get(value, :hrefs, []))
      [id, "#{mount}|#{id}"] ++ Enum.flat_map(hrefs, &[&1, strip_mount(&1, mount)])
    end

    defp source_reference_keys(:registry, %{family: family, variant: variant}),
      do: ["#{family}/#{variant}", "group:#{family}"]

    defp source_reference_keys(:registry, %{slug: slug}), do: ["group:#{slug}"]

    defp source_reference_keys(:storybook_entry, %{path: path}) do
      [path, story_file_from_route(path)] |> Enum.reject(&blank?/1)
    end

    defp source_reference_keys(:story, path) when is_binary(path), do: [path]

    defp source_reference_keys(source, value) when source in [:story, :story_module],
      do: [Map.get(value, :path), Map.get(value, :module)] |> Enum.reject(&blank?/1)

    defp source_reference_keys(_source, value) when is_binary(value), do: [value]
    defp source_reference_keys(_source, _value), do: []

    defp source_reference(:router, %{route: route} = source) do
      {plug, action} = route_target(route)

      %{
        type: "router",
        path: "accrue_admin/lib/accrue_admin/router.ex",
        locator:
          "#{Map.get(source, :router, "unknown-router")} #{route |> Map.get(:verb, "*") |> to_string() |> String.upcase()} #{Map.get(route, :path, "")} -> #{plug}.#{action}"
      }
    end

    defp source_reference(:nav, _value),
      do: %{
        type: "navigation",
        path: "accrue_admin/lib/accrue_admin/nav.ex",
        locator: "Nav.items/2"
      }

    defp source_reference(:registry, _value),
      do: %{type: "registry", path: @registry_path, locator: "ComponentRegistry"}

    defp source_reference(source, %{path: path, module: module}) when source in [:story_module],
      do: %{type: "storybook module", path: path, locator: to_string(module)}

    defp source_reference(source, %{path: path}) when source in [:story, :storybook_entry],
      do: %{type: "storybook story", path: path, locator: "Phoenix Storybook discovery"}

    defp source_reference(:story, path) when is_binary(path),
      do: %{type: "storybook story", path: path, locator: "source file discovery"}

    defp source_reference(:group, value),
      do: %{
        type: "rendered navigation group",
        path: "accrue_admin/lib/accrue_admin/nav.ex",
        locator: Map.get(value, :id, "")
      }

    defp source_reference(_source, _value), do: %{type: "source", path: "", locator: ""}

    defp refs_for(entry, :router) do
      root_alias = if entry.id == "screen.event.collection", do: ["/"], else: []

      compatibility_aliases =
        case entry.id do
          "screen.payment.collection" -> ["/charges"]
          "screen.payment.detail" -> ["/charges/:id"]
          _ -> []
        end

      entry.route_keys ++ entry.nav_keys ++ root_alias ++ compatibility_aliases
    end

    defp refs_for(entry, :nav), do: entry.nav_keys
    defp refs_for(entry, :group), do: Map.get(entry, :group_refs, [])
    defp refs_for(entry, :registry), do: entry.registry_refs
    defp refs_for(entry, :story), do: Map.get(entry, :discovered_story_refs, entry.story_refs)

    defp refs_for(entry, source) when source in [:story_module, :storybook_entry],
      do: Map.get(entry, :discovered_story_refs, entry.story_refs)

    defp route_target(route) do
      plug = Map.get(route, :plug)
      opts = Map.get(route, :plug_opts)

      cond do
        match?(
          {module, action, _args, _meta} when is_atom(module) and is_atom(action),
          Map.get(route, :metadata, %{})[:phoenix_live_view]
        ) ->
          {module, action, _args, _meta} =
            Map.fetch!(Map.get(route, :metadata, %{}), :phoenix_live_view)

          {inspect(module), inspect(action)}

        is_tuple(opts) and tuple_size(opts) >= 2 ->
          {inspect(elem(opts, 0)), inspect(elem(opts, 1))}

        is_atom(plug) ->
          {inspect(plug), ""}

        true ->
          {inspect(plug), ""}
      end
    end

    defp strip_mount(path, "/"), do: path

    defp strip_mount(path, mount) when is_binary(path) and is_binary(mount) do
      case String.replace_prefix(path, String.trim_trailing(mount, "/"), "") do
        "" -> "/"
        value -> value
      end
    end

    defp group_mount(%{mount: mount}), do: "#{mount}|"
    defp group_mount(_value), do: ""

    defp story_file_from_route(path) when is_binary(path) do
      relative = String.trim_leading(path, "/")
      if relative == "", do: nil, else: "storybook/#{relative}.story.exs"
    end

    defp link_standalone_stories(entries) do
      Enum.map(entries, fn entry ->
        standalone_refs =
          Enum.flat_map(@standalone_story_links, fn {story_path, entry_id} ->
            if entry.id == entry_id, do: [story_path], else: []
          end)

        standalone_refs =
          if entry.tier == "Flow" do
            [AccrueAdmin.Storybook.FlowStory.story_ref(entry.id) | standalone_refs]
          else
            standalone_refs
          end

        Map.put(entry, :discovered_story_refs, Enum.uniq(entry.story_refs ++ standalone_refs))
      end)
    end

    defp link_rendered_groups(entries) do
      Enum.map(entries, fn entry ->
        group_refs =
          Enum.flat_map(@rendered_group_links, fn {group_id, entry_id} ->
            if entry.id == entry_id, do: [group_id], else: []
          end)

        Map.put(entry, :group_refs, group_refs)
      end)
    end

    defp apply_registry_reference_dispositions(entries) do
      Enum.map(entries, fn entry ->
        {dispositions, registry_refs} =
          Enum.split_with(
            entry.registry_refs,
            &Map.has_key?(@registry_reference_dispositions, &1)
          )

        records =
          Enum.map(dispositions, fn ref ->
            @registry_reference_dispositions
            |> Map.fetch!(ref)
            |> Map.put(:key, ref)
            |> Map.put(:source, "registry")
          end)

        entry
        |> Map.put(:registry_refs, registry_refs)
        |> Map.put(:reference_dispositions, records)
      end)
    end

    defp add_screen_responsive_boundaries(entries) do
      Enum.map(entries, fn
        %{tier: "Screen"} = entry ->
          existing = Map.get(entry, :responsive_boundaries, %{})

          Map.put(entry, :responsive_boundaries, %{
            widths_css_px: [320, 321],
            result: Map.get(existing, :result, "not measured by static rendering"),
            reason:
              Map.get(
                existing,
                :reason,
                "The 320/321 CSS px adjacent-width assumption is inventoried for browser verification; static markup does not establish viewport fit."
              )
          })

        entry ->
          entry
      end)
    end

    defp duplicate_source_keys(rows) do
      rows
      |> Enum.group_by(&{&1.source, &1.key})
      |> Enum.filter(fn {{_source, key}, occurrences} ->
        not blank?(key) and length(occurrences) > 1
      end)
      |> Enum.map(fn {identity, occurrences} ->
        %{identity: identity, count: length(occurrences)}
      end)
    end

    defp exclusions(sources), do: List.wrap(Map.get(sources, :exclusions, []))

    defp invalid_exclusions(exclusions) do
      exclusions
      |> Enum.with_index()
      |> Enum.filter(fn {item, _index} ->
        blank?(Map.get(item, :id)) or blank?(Map.get(item, :reason)) or
          blank?(Map.get(item, :owner)) or not is_map(Map.get(item, :source_ref)) or
          List.wrap(Map.get(item, :matches)) == [] or not Map.has_key?(item, :source)
      end)
      |> Enum.map(fn {item, index} -> %{index: index, exclusion: item} end)
    end

    defp stale_exclusions(exclusions, rows, _sources) do
      Enum.filter(exclusions, fn exclusion ->
        matches = List.wrap(Map.get(exclusion, :matches))

        not Enum.any?(rows, fn row ->
          row.source == Map.get(exclusion, :source) and
            (row.key in matches or Enum.any?(row.reference_keys, &(&1 in matches)))
        end)
      end)
    end

    defp matching_entries(row, entries) do
      candidates = [row.key | row.reference_keys] |> Enum.reject(&blank?/1)

      Enum.filter(entries, fn entry ->
        Enum.any?(matching_refs_for(entry, row.source), &(&1 in candidates))
      end)
    end

    defp matching_refs_for(entry, :nav), do: entry.nav_keys ++ entry.route_keys
    defp matching_refs_for(entry, source), do: refs_for(entry, source)

    defp matching_exclusions(row, exclusions, _sources) do
      Enum.filter(exclusions, fn exclusion ->
        Map.get(exclusion, :source) == row.source and
          Enum.any?(List.wrap(Map.get(exclusion, :matches)), fn match ->
            match == row.key or match in row.reference_keys
          end)
      end)
    end

    defp row_diagnostic(row, :covered),
      do: "#{row.source} source #{inspect(row.key)} maps to the catalog"

    defp row_diagnostic(row, :excluded),
      do: "#{row.source} source #{inspect(row.key)} has a source-backed exclusion"

    defp row_diagnostic(row, :covered_with_disposition),
      do: "#{row.source} source #{inspect(row.key)} maps to the catalog and a disposition"

    defp row_diagnostic(row, :missing),
      do: "No catalog entry or exclusion links #{row.source} source #{inspect(row.key)}"

    defp stale_catalog_links(entries, rows) do
      for entry <- entries,
          source <- [:router, :nav, :registry, :story],
          ref <- refs_for(entry, source),
          not Enum.any?(rows, fn row ->
            (row.source == source or
               (source == :story and row.source in [:story_module, :storybook_entry])) and
              (row.key == ref or ref in row.reference_keys)
          end),
          do: %{entry_id: entry.id, source: source, key: ref}
    end

    defp orphan_parents(entries, rows) do
      ids = MapSet.new(Enum.map(entries, & &1.id))

      catalog_orphans =
        entries
        |> Enum.filter(&(&1.parent_id && not MapSet.member?(ids, &1.parent_id)))
        |> Enum.map(&%{entry_id: &1.id, parent_id: &1.parent_id})

      source_orphans =
        rows
        |> Enum.filter(fn row ->
          (row.source == :group and Map.get(row.value, :parent_id)) &&
            not MapSet.member?(ids, Map.get(row.value, :parent_id))
        end)
        |> Enum.map(&%{source_key: &1.key, parent_id: Map.get(&1.value, :parent_id)})

      catalog_orphans ++ source_orphans
    end

    defp blank?(value), do: is_nil(value) or (is_binary(value) and String.trim(value) == "")

    defp source_ref(type, path, locator), do: %{type: type, path: path, locator: locator}

    defp evidence(type, claim, confidence, source_refs, limit) do
      %{type: type, claim: claim, confidence: confidence, source_refs: source_refs, limit: limit}
    end

    defp generic_ownership(kind) do
      %{
        billed_customer: "not represented by this #{kind}",
        billed_owner: "not represented by this #{kind}",
        current_admin: "maintainer inspects the #{kind} source contract",
        event_actor: "not represented by this #{kind}"
      }
    end

    defp registry_state_matrix([], []),
      do: [
        %{
          name: "state-contract-unspecified",
          applicable: false,
          reason:
            "ComponentRegistry does not define an applicable or non-applicable state for this family.",
          source: @registry_path,
          story: @component_story
        }
      ]

    defp registry_state_matrix(states, na_states) do
      Enum.map(states, fn state ->
        %{
          name: state,
          applicable: true,
          reason: "ComponentRegistry marks this state applicable.",
          source: @registry_path,
          story: @component_story
        }
      end) ++
        Enum.map(na_states, fn item ->
          %{
            name: item.state,
            applicable: false,
            reason: item.reason,
            source: @registry_path,
            story: @component_story
          }
        end)
    end

    defp slug(value),
      do: String.replace(value, ~r/[^a-zA-Z0-9]+/, "-") |> String.trim("-") |> String.downcase()
  end

  defmodule AccrueAdmin.Dev.AdminCatalog.Investigation do
    @moduledoc false

    @doc "One source-linked subscription investigation area fragment for the catalog."
    def catalog_entries do
      audit =
        ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"

      story = "storybook/areas/investigation.story.exs"
      source = "accrue_admin/lib/accrue_admin/nav.ex"

      [
        %{
          id: "area.subscription-investigation",
          tier: "Area",
          parent_id: nil,
          source_refs: [
            %{
              type: "Current repository behavior",
              path: source,
              locator: "Nav.items/2: Subscriptions and Customers group"
            }
          ],
          route_keys: [],
          nav_keys: ["/subscriptions"],
          section_anchors: ["subscription-investigation", "subscription-investigation-audit"],
          registry_refs: [],
          audience: "Vendor billing support operator and Admin maintainer",
          job: "investigate subscription state and locate the supported next step",
          workflow: [
            "Open the subscription screen",
            "Review source-backed evidence",
            "Follow the supported next step"
          ],
          domain_language: ["customer", "subscription", "billed owner"],
          ownership: %{
            billed_customer: "customer represented by the subscription fixture",
            billed_owner: "owner scope represented by the subscription fixture",
            current_admin: "fixture actor; mounted authorization is unverified",
            event_actor: "unknown unless a source event identifies one"
          },
          evidence: [
            %{
              type: "Owner / brand direction",
              claim: "Subscription investigation is a selected support job.",
              confidence: "high for selected direction",
              source_refs: [
                %{
                  type: "Owner / brand direction",
                  path:
                    ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
                  locator: "subscription support job"
                }
              ],
              limit: "Priority does not establish prevalence or adopter fit."
            }
          ],
          confidence: "selected direction; prevalence and operator comprehension unmeasured",
          unknowns: ["Operator comprehension and adopter preference are unmeasured."],
          state_matrix: [
            %{
              name: "catalog",
              applicable: true,
              reason: "The area story links the source-backed screen record.",
              source: source,
              story: story
            }
          ],
          story_refs: [story],
          audit_refs: [audit],
          production_renderer: "AccrueAdmin.Storybook.Areas.Investigation.render/1",
          scenario_provider: "AccrueAdmin.Dev.AdminCatalog.Investigation.catalog_entries/0"
        }
      ]
    end
  end
end
