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
    @audit_path ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"

    @doc "Returns all compiled area fragments, the subscription tracer, and registry-derived entries."
    @spec entries() :: [entry()]
    def entries do
      (primitive_entries() ++ pattern_entries() ++ area_entries() ++ [subscription_entry()])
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

    @doc "Normalizes explicitly harvested router, navigation, registry, and story sources."
    @spec source_rows(map()) :: [map()]
    def source_rows(sources) when is_map(sources) do
      [:router, :nav, :registry, :story]
      |> Enum.flat_map(fn source ->
        values =
          Map.get(
            sources,
            source,
            if(source == :story, do: Map.get(sources, :stories, []), else: [])
          )

        source_values(source, values)
        |> Enum.map(fn value ->
          %{source: source, key: source_key(source, value), value: value}
        end)
      end)
      |> Enum.reject(&(&1.key in [nil, ""]))
      |> Enum.uniq_by(&{&1.source, &1.key})
      |> Enum.sort_by(&{&1.source, &1.key})
    end

    @doc "Compares explicit runtime source rows with linked catalog records and exposes every gap."
    @spec reconciliation(map()) :: map()
    def reconciliation(sources) when is_map(sources) do
      rows = source_rows(sources)
      entries = entries()

      {covered, missing} =
        Enum.split_with(rows, fn row ->
          Enum.any?(entries, fn entry -> row.key in refs_for(entry, row.source) end)
        end)

      covered =
        Enum.map(covered, fn row ->
          ids =
            entries |> Enum.filter(&(row.key in refs_for(&1, row.source))) |> Enum.map(& &1.id)

          Map.merge(row, %{entry_ids: ids, status: :covered})
        end)

      missing =
        Enum.map(missing, fn row ->
          Map.merge(row, %{
            entry_ids: [],
            status: :missing,
            diagnostic: "No catalog entry links #{row.source} source #{inspect(row.key)}"
          })
        end)

      %{complete?: missing == [], covered: covered, missing: missing, rows: covered ++ missing}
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
      |> Enum.filter(&is_atom/1)
      |> Enum.filter(&String.starts_with?(Atom.to_string(&1), prefix))
      |> Enum.filter(&Code.ensure_loaded?/1)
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

    defp source_key(:router, %{path: path}), do: path
    defp source_key(:nav, %{href: href}) when is_binary(href), do: URI.parse(href).path
    defp source_key(:story, %{path: path}), do: path
    defp source_key(:registry, %{family: family, variant: variant}), do: "#{family}/#{variant}"
    defp source_key(:registry, %{slug: slug}), do: "group:#{slug}"
    defp source_key(_source, value) when is_binary(value), do: value
    defp source_key(_source, _value), do: nil

    defp refs_for(entry, :router), do: entry.route_keys
    defp refs_for(entry, :nav), do: entry.nav_keys
    defp refs_for(entry, :registry), do: entry.registry_refs
    defp refs_for(entry, :story), do: entry.story_refs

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
        ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md"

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
              locator: "Nav.items/3: Subscriptions and Customers group"
            }
          ],
          route_keys: [],
          nav_keys: ["/subscriptions"],
          section_anchors: ["subscription-investigation"],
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
