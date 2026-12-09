if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.SubscriptionManifest do
    @moduledoc false

    alias AccrueAdmin.Dev.Storybook
    alias AccrueAdmin.Dev.ComponentRegistry
    alias AccrueAdmin.Storybook.SubscriptionScenarios
    alias AccrueAdmin.Storybook.SubscriptionCompositionsManifest
    alias PhoenixStorybook.{NavigationHelpers, StoryEntry}
    alias PhoenixStorybook.Stories.{Variation, VariationGroup}

    @storybook_root "/dev/storybook"
    @subscription_story_path "/groups/subscription_detail"
    @frozen_subscription_story_path "/components/subscription_detail"
    @caller_source_paths [
      "accrue_admin/lib/accrue_admin/dev/component_registry.ex",
      "accrue_admin/lib/accrue_admin/router.ex",
      "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
      "accrue_portal/lib/accrue_portal/router.ex",
      "accrue_portal/lib/accrue_portal/live/subscriptions_live.ex",
      "accrue_portal/lib/accrue_portal/live/subscription_live.ex"
    ]
    @manifest_source_paths [
      "accrue_admin/lib/accrue_admin/dev/storybook.ex",
      "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
      "accrue_admin/storybook/_support/subscription_manifest.ex",
      "accrue_admin/storybook/_support/subscription_scenarios.ex",
      "dev_support/ui_scenarios/cadence_subscriptions.exs",
      "storybook/groups/subscription_detail.story.exs"
    ]
    @source_paths @manifest_source_paths ++ @caller_source_paths

    # CIQ-02 (D-09): detail-tier cases depend on the story, the production renderer, the scenario
    # facts and this builder (@manifest_source_paths), never on the caller-map sources, which only
    # feed the caller map. A subset of @source_paths by construction; verify!/1 re-checks it
    # against the digests recorded in the file under test.
    @detail_depends_on Enum.sort(@manifest_source_paths)
    @phase253_guide_source_paths [
      "accrue_admin/lib/accrue_admin/dev/storybook.ex",
      "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
      "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
      "accrue_admin/lib/accrue_admin/queries/subscriptions.ex",
      "accrue_admin/lib/accrue_admin/router.ex",
      "accrue_admin/storybook/_support/subscription_collection.ex",
      "accrue_admin/storybook/_support/subscription_compositions_manifest.ex",
      "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
      "dev_support/ui_scenarios/cadence_subscriptions.exs",
      "storybook/groups/subscriptions_collection.story.exs",
      "storybook/pages/subscription.story.exs"
    ]

    # CURATE-01 (D-37..D-40). The frozen baseline is computed once, at the HEAD before the first
    # curation edit, and pinned here as literal data. frozen_baseline/0 never reads the current tree,
    # so later retirements cannot change it; verify_phase254_curation.mjs re-derives it from
    # `git show @frozen_source_commit:<path>` and fails on any drift.
    @frozen_source_commit "38322237bf42d42b6f7a0ad2070936f086b175fd"
    @frozen_subject_sources [
      "storybook/components/action_menu.story.exs",
      "storybook/components/detail.story.exs",
      "storybook/components/overlay.story.exs",
      "storybook/components/page_header.story.exs",
      "storybook/phase252-manifest.json"
    ]
    # {source path, story path, %Variation{} ids}. Manifest entries come from the tracked manifest,
    # every other source from the %Variation{ id: ... } struct literals of the story file.
    @frozen_subject_groups [
      {"storybook/components/action_menu.story.exs", "/components/action_menu",
       ~w(danger default focus open provider_pruned)},
      {"storybook/components/detail.story.exs", "/components/detail",
       ~w(change_actions long_labels read_only view_actions)},
      {"storybook/components/overlay.story.exs", "/components/overlay",
       ~w(drawer_desktop drawer_mobile modal_shell popover_shell reduced_motion)},
      {"storybook/components/page_header.story.exs", "/components/page_header",
       ~w(actions combined_controls default filter_toolbar long_content stat_strip)},
      {"storybook/phase252-manifest.json", @frozen_subscription_story_path,
       ~w(active braintree_pruned dunning_active incomplete_evidence populated scheduled_cancellation)}
    ]
    @frozen_subjects_sha256 "1082c32dfd875980f87ca450f77bbe70c26c039d6c61c429a60aaa6ac2a80905"
    @frozen_manifest_sha256 "e321f5210f3d2e1604eb4f14e52a67dc52362d35f400309ea5247ee61164adbf"
    @frozen_kitchen_test_digests %{
      "accrue_admin/e2e/kitchen-banner.spec.js" =>
        "571441982d7a944b40624923189fdcb6a04664adf2d4c3d91c7937f5b1502b64",
      "accrue_admin/test/accrue_admin/dev/component_group_registry_test.exs" =>
        "cc8902bf54c3c86f1988bf83d477778ca8e948da6c5a146b9aab09c2e552bd0a",
      "accrue_admin/test/accrue_admin/dev/component_kitchen_live_test.exs" =>
        "dc838913beebdb0c3f5752d69f803b7ea0d07336368581a0ca667544045206af",
      "accrue_admin/test/accrue_admin/dev/component_registry_test.exs" =>
        "ece76a9f5cb66ae79eaa1ca0bdc0b5f0471e725a1c39f24149e1cac64b630797"
    }
    # Source-anchored record of every component-kitchen test edited after the frozen baseline. The
    # frozen digests above never change; each entry names the tracked file's current sha256 and the
    # commit that produced it, and the Phase 254 curation verifier checks both against git history.
    @kitchen_test_updates [
      %{
        path: "accrue_admin/test/accrue_admin/dev/component_group_registry_test.exs",
        reason:
          "The Phase 252 stale-test repair aligned the group registry regression with the current Admin UI contract; the frozen digest remains unchanged and this records the later verified source state.",
        sha256: "b7b669db7c3ca73e450d74f506339e5a178eec32ce8d8390a0da275127432fba",
        source_commit: "ae8d3ad2671d7899834f0490f6ac0c949f2eb6d1"
      },
      %{
        path: "accrue_admin/test/accrue_admin/dev/component_kitchen_live_test.exs",
        reason:
          "Phase 257.5 tightened the kitchen regression to assert the rendered invoice label and scroll-container contract; the frozen digest remains unchanged and this records the later verified source state.",
        sha256: "6f107b7f59fa524de6f48d15f00a38398390ac9dd54e4afd709ccdbd2b7aaa05",
        source_commit: "1f225894cd603bb98e007342ced57b854ae03623"
      },
      %{
        path: "accrue_admin/test/accrue_admin/dev/component_registry_test.exs",
        reason:
          "The 2026-12-03 Admin detail and collection refactor updated the registry regression to support entries with a single class while preserving the variant-class assertion; the frozen digest remains unchanged and this records the later verified source state.",
        sha256: "5ad1616fb25267ee3dfcc409540b895b4ccf5461f45fd1f13d22a2eb954337f7",
        source_commit: "658101e9726dff04626f928d9688394c07c05adb"
      }
    ]
    @frozen_compatibility_ids ["braintree_pruned", "dunning_active", "populated"]

    # Phase 253 compiled composition keys (`<story path>||<variation>`) the corrected gap rows cite;
    # subscription_manifest_test asserts every key exists in the compiled Phase 253 manifest.
    @phase253_page_keys Enum.map(
                          ~w(active awaiting_step_up dispatching incomplete_evidence result_confirmed result_failed result_pending result_unconfirmed review_cancel_now scheduled_cancellation),
                          &"/pages/subscription||#{&1}"
                        )
    @phase253_journey_page_keys Enum.map(
                                  ~w(awaiting_step_up dispatching result_confirmed result_failed result_pending review_cancel_now),
                                  &"/pages/subscription||#{&1}"
                                )
    @phase253_collection_keys Enum.map(
                                ~w(filtered_empty incomplete_projection loading multiple_rows new_host_empty one_row page_boundary partial_cursor_error queue_empty unavailable),
                                &"/groups/subscriptions_collection||#{&1}"
                              )
    @sbk06_journey_test "accrue_admin/test/accrue_admin/live/subscription_journey_test.exs"
    @frozen_registry %{family_count: 30, entry_count: 42, specimen_count: 75}
    @frozen_entry_count 6
    @duplicate_fact_fields [
      :actor,
      :job,
      :input_source,
      :production_renderer,
      :proof_lane,
      :composition_tier
    ]
    @curation_dispositions ["retire", "merge", "retain", "reclassify"]
    @curation_reason_classes ["stale", "impossible", "duplicate"]
    @curation_reachability_states ["reachable", "historic_supported", "unreachable"]
    @curation_survivor_kinds ["manifest_entry", "story"]
    @curation_guide_path "accrue_admin/storybook/subscription-curation.json"
    @phase254_budget_path "accrue_admin/storybook/phase254-budget.json"

    @doc "Discovers retained subscription variations from the compiled PhoenixStorybook backend."
    @spec entries() :: [map()]
    def entries do
      selected = Enum.filter(Storybook.leaves(), &(&1.path == @subscription_story_path))

      case selected do
        [%StoryEntry{path: path}] ->
          case Storybook.load_story(String.trim_leading(path, "/")) do
            {:ok, story} ->
              entries_for([{path, story}], @storybook_root)

            reason ->
              raise ArgumentError, "subscription story could not be loaded: #{inspect(reason)}"
          end

        [] ->
          raise ArgumentError,
                "compiled PhoenixStorybook tree is missing #{@subscription_story_path}"

        _ ->
          raise ArgumentError,
                "compiled PhoenixStorybook tree contains duplicate #{@subscription_story_path} leaves"
      end
    end

    @doc "Builds stable entries from compiled story modules; useful for validating fixture trees."
    @spec entries_for([{String.t(), module()}], String.t()) :: [map()]
    def entries_for(stories, root_path) when is_list(stories) and is_binary(root_path) do
      entries =
        stories
        |> Enum.flat_map(fn
          {path, story} when is_binary(path) and is_atom(story) ->
            validate_story_path!(path)
            validate_story_module!(story)

            story
            |> apply(:variations, [])
            |> flatten_variations!(path)
            |> Enum.map(fn {group_id, variation} ->
              entry!(path, group_id, variation, root_path)
            end)

          other ->
            raise ArgumentError, "invalid compiled subscription story source: #{inspect(other)}"
        end)

      if entries == [] do
        raise ArgumentError, "compiled subscription story tree contains zero variations"
      end

      duplicate =
        entries
        |> Enum.group_by(& &1.key)
        |> Enum.find(fn {_key, same_key} -> length(same_key) > 1 end)

      if duplicate do
        {key, _entries} = duplicate
        raise ArgumentError, "duplicate subscription story path/group/variation key: #{key}"
      end

      Enum.sort_by(entries, &{&1.story_path, &1.group_id || "", &1.variation_id})
    end

    def entries_for(_stories, _root_path),
      do: raise(ArgumentError, "subscription stories and Storybook root must be provided")

    @doc "Hashes the real source files consumed by this generated manifest."
    @spec source_digests() :: %{String.t() => String.t()}
    def source_digests do
      root = repository_root()

      @source_paths
      |> Enum.sort()
      |> Map.new(fn relative_path ->
        path = Path.join(root, relative_path)

        unless File.regular?(path) do
          raise ArgumentError, "manifest source file is missing: #{relative_path}"
        end

        digest = :crypto.hash(:sha256, File.read!(path)) |> Base.encode16(case: :lower)
        {relative_path, digest}
      end)
    end

    @doc "Writes the deterministic generated manifest to the requested path."
    @spec write!(Path.t()) :: :ok
    def write!(path) when is_binary(path) do
      contents = %{
        schema_version: 1,
        source_digests: source_digests(),
        entries: entries()
      }

      json = Jason.encode!(contents, pretty: true) <> "\n"
      path |> Path.dirname() |> File.mkdir_p!()
      File.write!(path, json)
    end

    @doc "Rejects a generated manifest whose source digests, declarations, or direct routes drifted."
    @spec verify!(Path.t()) :: :ok
    def verify!(path) when is_binary(path) do
      manifest = path |> File.read!() |> Jason.decode!()

      unless manifest["schema_version"] == 1 do
        raise ArgumentError, "subscription manifest has an unsupported schema version"
      end

      unless manifest["source_digests"] == source_digests() do
        raise ArgumentError, "subscription manifest source digest is stale"
      end

      # D-09: checked against the digests recorded in the file under test, before entry equality.
      validate_depends_on!(manifest["entries"], manifest["source_digests"])

      current_entries = entries() |> Jason.encode!() |> Jason.decode!()

      unless manifest["entries"] == current_entries do
        raise ArgumentError, "subscription manifest entries or direct routes are stale"
      end

      unless Enum.all?(manifest["entries"], &route_matches?(&1, Map.get(&1, "url"))) do
        raise ArgumentError, "subscription manifest contains an invalid direct route"
      end

      :ok
    end

    @doc """
    Requires every entry to carry a non-empty, sorted, duplicate-free depends_on list whose paths
    are all keys of the given source digests. Accepts atom-keyed (compiled) and string-keyed (JSON)
    entries.
    """
    @spec validate_depends_on!([map()], map()) :: :ok
    def validate_depends_on!(entries, digests) when is_list(entries) and is_map(digests) do
      Enum.each(entries, fn entry ->
        label = Map.get(entry, :key) || Map.get(entry, "key")
        depends_on = Map.get(entry, :depends_on) || Map.get(entry, "depends_on")

        unless is_list(depends_on) and depends_on != [] do
          raise ArgumentError, "subscription manifest entry #{label} has no depends_on"
        end

        unless depends_on == depends_on |> Enum.uniq() |> Enum.sort() do
          raise ArgumentError,
                "subscription manifest entry #{label} depends_on must be sorted and unique"
        end

        case Enum.reject(depends_on, &Map.has_key?(digests, &1)) do
          [] ->
            :ok

          outside ->
            raise ArgumentError,
                  "subscription manifest entry #{label} depends_on path outside source_digests: #{Enum.join(outside, ", ")}"
        end
      end)

      :ok
    end

    @doc "The frozen curation baseline: pinned literal data, never recomputed from the current tree."
    @spec frozen_baseline() :: map()
    def frozen_baseline do
      subjects =
        for {source, story_path, ids} <- @frozen_subject_groups, id <- ids do
          %{story_path: story_path, variation_id: id, source_path: source}
        end
        |> Enum.sort_by(&{&1.story_path, &1.variation_id})

      %{
        source_commit: @frozen_source_commit,
        entries: @frozen_entry_count,
        compatibility_ids: @frozen_compatibility_ids,
        registry: @frozen_registry,
        manifest_sha256: @frozen_manifest_sha256,
        kitchen_test_digests: @frozen_kitchen_test_digests,
        subject_sources: @frozen_subject_sources,
        subjects: subjects,
        subjects_sha256: @frozen_subjects_sha256
      }
    end

    @doc """
    Digest over the sorted subjects as a list-of-lists JSON form, so it cannot depend on map key order
    (BEAM map key order is not alphabetical) and matches the Node verifier byte for byte.
    """
    @spec subjects_digest([map()]) :: String.t()
    def subjects_digest(subjects) when is_list(subjects) do
      subjects
      |> Enum.map(&[&1.story_path, &1.variation_id, &1.source_path])
      |> Jason.encode!()
      |> then(&:crypto.hash(:sha256, &1))
      |> Base.encode16(case: :lower)
    end

    @doc "Builds the fact and expected blocks that decide whether two entries are an exact duplicate."
    @spec duplicate_evidence(map(), map()) :: map()
    def duplicate_evidence(subject_entry, survivor_entry)
        when is_map(subject_entry) and is_map(survivor_entry) do
      %{subject: duplicate_blocks(subject_entry), survivor: duplicate_blocks(survivor_entry)}
    end

    defp duplicate_blocks(entry) do
      %{fact: Map.take(entry, @duplicate_fact_fields), expected: Map.fetch!(entry, :expected)}
    end

    @doc "Returns the compiled curation ledger: frozen baseline, current counts, records, and amendments."
    @spec curation_ledger() :: map()
    def curation_ledger do
      caller_rows = caller_map()

      %{
        schema_version: 1,
        frozen_baseline: frozen_baseline(),
        current: Map.put(current_counts(), :kitchen_test_updates, @kitchen_test_updates),
        records: curation_records(),
        amendments: curation_amendments(),
        source_digests: source_digests(),
        caller_map: caller_rows,
        gap_map_digest: gap_map_digest(caller_rows),
        briefs: adopter_briefs_for(caller_rows),
        next_job: next_job_input(caller_rows)
      }
    end

    @doc "Returns the five synthetic adopter profiles linked to current caller-map gaps."
    @spec adopter_briefs() :: [map()]
    def adopter_briefs do
      adopter_briefs_for(caller_map())
    end

    @doc "Computes a deterministic cost from caller-map rows and the frozen Phase 254 budget."
    @spec maintenance_cost([map()], map()) :: map()
    def maintenance_cost(rows, budget) when is_list(rows) and is_map(budget) do
      frozen = Map.get(budget, "frozen")

      unless is_map(frozen) do
        raise ArgumentError, "maintenance cost requires a non-null frozen budget"
      end

      composition = Map.get(frozen, "composition_cell")
      per_cell_p90_s = if is_map(composition), do: Map.get(composition, "per_cell_p90_s")
      budget_value = Map.get(frozen, "value")

      unless is_number(per_cell_p90_s) and is_number(budget_value) and budget_value > 0 do
        raise ArgumentError,
              "maintenance cost requires numeric frozen.composition_cell.per_cell_p90_s and positive frozen.value"
      end

      uncovered_facts =
        rows
        |> Enum.filter(&(&1.state in ["uncovered", "gated"]))
        |> Enum.flat_map(fn row ->
          Enum.map(row.uncovered_states, &{row.surface, row.job, &1})
        end)
        |> Enum.uniq()

      new_facts_fixtures = length(uncovered_facts)
      browser_cells = new_facts_fixtures * 4
      browser_cost_s = Float.round(browser_cells * per_cell_p90_s, 3)
      budget_share = Float.round(browser_cost_s / budget_value, 6)

      mounted_fixtures =
        rows
        |> Enum.filter(fn row ->
          row.tier in ["job", "page"] and row.state in ["uncovered", "gated"] and
            is_binary(row.route_path)
        end)
        |> Enum.map(&{&1.surface, &1.job})
        |> Enum.uniq()
        |> length()

      level = maintenance_level(new_facts_fixtures, browser_cells, mounted_fixtures, budget_share)

      %{
        new_facts_fixtures: new_facts_fixtures,
        browser_cells: browser_cells,
        browser_cost_s: browser_cost_s,
        budget_share: budget_share,
        mounted_fixtures: mounted_fixtures,
        level: level
      }
    end

    def maintenance_cost(_rows, _budget),
      do: raise(ArgumentError, "maintenance cost requires caller-map rows and a budget object")

    @doc "Ranks existing uncovered UI jobs after hard trigger filters, without using story counts."
    @spec next_job_candidates([map()], map()) :: [map()]
    def next_job_candidates(rows, budget) when is_list(rows) and is_map(budget) do
      candidates =
        Enum.map(candidate_definitions(), fn definition ->
          selected_rows = rows_for_jobs(rows, definition.jobs)

          if selected_rows == [] do
            raise ArgumentError, "next-job candidate has no caller-map rows: #{definition.id}"
          end

          gated_rows = Enum.filter(selected_rows, &(&1.state == "gated"))
          uncovered_rows = Enum.filter(selected_rows, &(&1.state == "uncovered"))
          gated? = gated_rows != []
          entry_trigger_met? = not gated? and uncovered_rows != []
          reasons = gated_rows |> Enum.map(& &1.entry_trigger) |> Enum.uniq() |> Enum.sort()
          maintenance = maintenance_cost(selected_rows, budget)
          cost_penalty = maintenance_cost_penalty(maintenance.level)

          weighted_value =
            definition.safety_weight * definition.safety +
              definition.frequency_weight * definition.frequency

          net_value = weighted_value - cost_penalty
          eligible? = entry_trigger_met? and not gated?

          uncovered_states =
            uncovered_rows
            |> Enum.flat_map(fn row ->
              Enum.map(row.uncovered_states, &{row.surface, row.job, &1})
            end)
            |> Enum.uniq()

          %{
            id: definition.id,
            label: definition.label,
            horizon_order: definition.horizon_order,
            jobs: definition.jobs,
            uncovered_states:
              selected_rows |> Enum.flat_map(& &1.uncovered_states) |> Enum.uniq() |> Enum.sort(),
            uncovered_state_count: length(uncovered_states),
            review_triggers:
              selected_rows |> Enum.map(& &1.review_trigger) |> Enum.uniq() |> Enum.sort(),
            filters: %{
              entry_trigger_met: entry_trigger_met?,
              gated: gated?,
              reasons: reasons
            },
            rank: if(eligible?, do: candidate_rank(net_value), else: "filtered"),
            score: %{
              safety: definition.safety,
              safety_weight: definition.safety_weight,
              frequency: definition.frequency,
              frequency_weight: definition.frequency_weight,
              weighted_value: weighted_value,
              cost_penalty: cost_penalty,
              net_value: net_value
            },
            maintenance_cost: maintenance,
            shared_owner_reuse: 0,
            tie_break: %{
              shared_owner_reuse: 0,
              rolling_horizon_order: definition.horizon_order
            }
          }
        end)

      owner_frequency =
        candidates
        |> Enum.flat_map(fn candidate ->
          selected_rows = rows_for_jobs(rows, candidate.jobs)
          selected_rows |> Enum.map(& &1.owner) |> Enum.uniq()
        end)
        |> Enum.frequencies()

      candidates =
        Enum.map(candidates, fn candidate ->
          selected_owners =
            rows
            |> rows_for_jobs(candidate.jobs)
            |> Enum.map(& &1.owner)
            |> Enum.uniq()

          reuse = Enum.count(selected_owners, &(Map.get(owner_frequency, &1, 0) > 1))

          candidate
          |> Map.put(:shared_owner_reuse, reuse)
          |> Map.put(:tie_break, %{
            shared_owner_reuse: reuse,
            rolling_horizon_order: candidate.horizon_order
          })
        end)

      rank_order = %{"high" => 0, "medium" => 1, "low" => 2, "filtered" => 3}

      Enum.sort_by(candidates, fn candidate ->
        {Map.fetch!(rank_order, candidate.rank), -candidate.shared_owner_reuse,
         candidate.horizon_order}
      end)
    end

    def next_job_candidates(_rows, _budget),
      do: raise(ArgumentError, "next-job candidates require caller-map rows and a budget object")

    defp next_job_input(rows) do
      candidates = next_job_candidates(rows, phase254_budget())
      recommendation = Enum.find(candidates, &(&1.rank != "filtered"))

      unless recommendation do
        raise ArgumentError, "next-job candidate set has no eligible recommendation input"
      end

      %{
        candidates: candidates,
        recommendation: recommendation.id,
        status: "recommendation-input"
      }
    end

    defp maintenance_cost_penalty("low"), do: 0
    defp maintenance_cost_penalty("medium"), do: 2
    defp maintenance_cost_penalty("high"), do: 4

    defp candidate_rank(net_value) when net_value >= 7, do: "high"
    defp candidate_rank(net_value) when net_value >= 4, do: "medium"
    defp candidate_rank(_net_value), do: "low"

    defp maintenance_level(facts, cells, mounted, share)
         when facts <= 2 and cells <= 8 and mounted <= 2 and share <= 0.02,
         do: "low"

    defp maintenance_level(facts, cells, mounted, share)
         when facts <= 6 and cells <= 24 and mounted <= 4 and share <= 0.05,
         do: "medium"

    defp maintenance_level(_facts, _cells, _mounted, _share), do: "high"

    defp adopter_briefs_for(rows) do
      budget =
        repository_root()
        |> Path.join(@phase254_budget_path)
        |> File.read!()
        |> Jason.decode!()

      Enum.map(adopter_brief_definitions(), fn definition ->
        selected_rows = rows_for_jobs(rows, definition.jobs)

        uncovered_states =
          selected_rows |> Enum.flat_map(& &1.uncovered_states) |> Enum.uniq() |> Enum.sort()

        review_triggers =
          selected_rows |> Enum.map(& &1.review_trigger) |> Enum.uniq() |> Enum.sort()

        definition
        |> Map.put(:synthetic, true)
        |> Map.put(:uncovered_states, uncovered_states)
        |> Map.put(:review_triggers, review_triggers)
        |> Map.put(:maintenance_cost, maintenance_cost(selected_rows, budget))
      end)
    end

    defp rows_for_jobs(rows, jobs) do
      wanted = MapSet.new(jobs, &{&1.surface, &1.job})
      Enum.filter(rows, &MapSet.member?(wanted, {&1.surface, &1.job}))
    end

    defp gap_map_digest(rows) do
      rows
      |> ordered_json()
      |> Jason.encode!()
      |> then(&:crypto.hash(:sha256, &1))
      |> Base.encode16(case: :lower)
    end

    defp adopter_brief_definitions do
      [
        %{
          id: "launch",
          product: "new Cadence team workspace",
          hosting_billing_shape: "Hosted B2B; organization-owned billable",
          volume_and_script_mix:
            "Zero customers/subscriptions initially; one first workspace; short English labels",
          failure_profile_and_people_jobs:
            "Founder/operator checks whether anything needs attention; customer owner starts supported billing setup",
          jobs: [
            %{surface: "admin", job: "dashboard list"},
            %{surface: "admin", job: "customers list"},
            %{surface: "admin", job: "subscription worklist"}
          ],
          equivalence_classes: ["first-run-empty-vs-filtered-empty"],
          limits: "No fabricated invoices or invented onboarding capability",
          implemented: false
        },
        %{
          id: "team",
          product: "Cadence collaboration service",
          hosting_billing_shape:
            "Hosted multi-tenant B2B; organization billable, individual human actors",
          volume_and_script_mix:
            "100-account representative demo scale; 1/25/26 result boundaries; plausible long company names and accented names",
          failure_profile_and_people_jobs:
            "Support finds one customer, inspects subscription, reviews cancel-renewal consequence; organization manager manages only its own billing",
          jobs: [
            %{surface: "admin", job: "subscription worklist"},
            %{surface: "admin", job: "inspect subscription detail and review an action"},
            %{surface: "admin", job: "review and confirm subscription actions"}
          ],
          equivalence_classes: ["organization-owner-vs-human-actor"],
          limits: "Reuse current host and catalog",
          implemented: true
        },
        %{
          id: "learner",
          product: "personal language-study subscription",
          hosting_billing_shape: "Hosted B2C; user billable",
          volume_and_script_mix:
            "One subscription per selected learner; short/long personal names; Japanese and Arabic names embedded in current English UI; USD and JPY as separate real records",
          failure_profile_and_people_jobs:
            "Customer finds invoices and supported payment-management path; support investigates one failed renewal",
          jobs: [
            %{surface: "portal", job: "invoices list"},
            %{surface: "portal", job: "payment methods list"},
            %{surface: "portal", job: "Portal subscription worklist"},
            %{surface: "portal", job: "Portal subscription detail and plan-change preview"}
          ],
          equivalence_classes: ["personal-owner-zero-decimal-mixed-script-identity"],
          limits:
            "No claim of translated UI, full RTL layout, mobile-store integration, or locale-driven currency conversion",
          implemented: false
        },
        %{
          id: "operations",
          product: "finance/reconciliation SaaS",
          hosting_billing_shape: "Hosted B2B; organization billable",
          volume_and_script_mix:
            "Power-user work queue with many records and a bounded large count; mixed USD/JPY invoice sets, exact long identifiers",
          failure_profile_and_people_jobs:
            "Finance operator clears an invoice queue; engineer follows webhook → event → customer; periodic partial failure or stale observation",
          jobs: [
            %{surface: "admin", job: "invoices list"},
            %{surface: "admin", job: "webhooks list"},
            %{surface: "admin", job: "webhook view"},
            %{surface: "admin", job: "events list"},
            %{surface: "admin", job: "event view"}
          ],
          equivalence_classes: ["currency-qualified-queue-and-evidence-chain"],
          limits:
            "Do not invent accounting, reconciliation, exports, or provider actions not present in the UI",
          implemented: false
        },
        %{
          id: "self_hosted",
          product: "privately deployed team knowledge tool",
          hosting_billing_shape:
            "Single-tenant Phoenix deployment; one organization billable, separately authorized operator",
          volume_and_script_mix:
            "One customer/org, few plans, long deployment/org name; ordinary English plus Unicode user identity",
          failure_profile_and_people_jobs:
            "Maintainer investigates missing/stale webhook evidence or browser disconnect; billing manager views local evidence",
          jobs: [
            %{surface: "admin", job: "webhooks list"},
            %{surface: "admin", job: "webhook view"},
            %{surface: "portal", job: "Portal subscription worklist"}
          ],
          equivalence_classes: ["configured-single-tenant-host-reconnect-boundary"],
          limits:
            "Self-hosting is a host deployment profile; it does not imply offline money movement, new licensing, or a new billing rail",
          implemented: false,
          profile_kind: "synthetic deployment profile",
          seeds: [],
          stories: []
        }
      ]
    end

    defp candidate_definitions do
      [
        %{
          id: "admin_customer_investigation",
          label: "Admin customer investigation",
          horizon_order: 1,
          safety: 3,
          safety_weight: 2,
          frequency: 3,
          frequency_weight: 1,
          jobs: [
            %{surface: "admin", job: "customers list"},
            %{surface: "admin", job: "customer view"}
          ]
        },
        %{
          id: "admin_invoice_payment",
          label: "Admin invoice and payment jobs",
          horizon_order: 2,
          safety: 3,
          safety_weight: 2,
          frequency: 2,
          frequency_weight: 1,
          jobs: [
            %{surface: "admin", job: "invoices list"},
            %{surface: "admin", job: "invoice view"},
            %{surface: "admin", job: "charges list"},
            %{surface: "admin", job: "charge view"}
          ]
        },
        %{
          id: "admin_recovery",
          label: "Admin recovery investigation",
          horizon_order: 3,
          safety: 3,
          safety_weight: 2,
          frequency: 2,
          frequency_weight: 1,
          jobs: [
            %{surface: "admin", job: "recovery list"},
            %{surface: "admin", job: "campaign view"},
            %{surface: "admin", job: "inspect past-due subscription recovery"}
          ]
        },
        %{
          id: "admin_webhook_investigation",
          label: "Admin webhook and event investigation",
          horizon_order: 4,
          safety: 3,
          safety_weight: 2,
          frequency: 2,
          frequency_weight: 1,
          jobs: [
            %{surface: "admin", job: "webhooks list"},
            %{surface: "admin", job: "webhook view"},
            %{surface: "admin", job: "events list"},
            %{surface: "admin", job: "event view"}
          ]
        },
        %{
          id: "admin_catalog_connect",
          label: "Admin catalog and Connect investigation",
          horizon_order: 5,
          safety: 2,
          safety_weight: 2,
          frequency: 1,
          frequency_weight: 1,
          jobs: [
            %{surface: "admin", job: "coupons list"},
            %{surface: "admin", job: "coupon view"},
            %{surface: "admin", job: "promotion codes list"},
            %{surface: "admin", job: "promotion code view"},
            %{surface: "admin", job: "connect accounts list"},
            %{surface: "admin", job: "connect account view"}
          ]
        },
        %{
          id: "portal_subscription_completion",
          label: "Finish subscriptions in Portal",
          horizon_order: 6,
          safety: 3,
          safety_weight: 2,
          frequency: 3,
          frequency_weight: 1,
          jobs: [
            %{surface: "portal", job: "Portal subscription worklist"},
            %{surface: "portal", job: "Portal subscription detail and plan-change preview"},
            %{surface: "portal", job: "Portal cancellation and plan-change journey"}
          ]
        }
      ]
    end

    @doc "Counts observed in the current tree, checked against the frozen baseline by the verifier."
    @spec current_counts() :: map()
    def current_counts do
      current_entries = entries()
      registry = ComponentRegistry.entries()

      %{
        entries: length(current_entries),
        compatibility_ids:
          current_entries
          |> Enum.map(& &1.variation_id)
          |> Enum.filter(&(&1 in @frozen_compatibility_ids))
          |> Enum.sort(),
        registry: %{
          family_count: registry |> Enum.map(& &1.family) |> Enum.uniq() |> length(),
          entry_count: length(registry),
          specimen_count:
            registry |> Enum.map(&length(Map.get(&1, :specimens) || [])) |> Enum.sum()
        },
        kitchen_test_digests: kitchen_test_digests()
      }
    end

    defp kitchen_test_digests do
      root = repository_root()

      @frozen_kitchen_test_digests
      |> Map.keys()
      |> Map.new(fn relative_path ->
        path = Path.join(root, relative_path)

        unless File.regular?(path) do
          raise ArgumentError, "kitchen test file is missing: #{relative_path}"
        end

        {relative_path, :crypto.hash(:sha256, File.read!(path)) |> Base.encode16(case: :lower)}
      end)
    end

    @doc "Amendments to earlier decisions recorded with the owner acknowledgement."
    @spec curation_amendments() :: [map()]
    def curation_amendments do
      [
        %{
          id: "AMD-254-01",
          decisions: ["D-06", "D-14", "D-39", "D-40"],
          original:
            "D-06/D-14 pin the full-mode browser counts as the literals 15 Phase 252 cells (12 canonical, 3 compatibility) and 151 Phase 253 cells.",
          amended:
            "15 stays alive as the frozen_baseline fixture positive control; the live Phase 252 count is derived from the ledger (frozen baseline minus retired). After the D-40 retirement of subscription_detail||populated full mode is 14 Phase 252 cells and 151 Phase 253 cells.",
          rationale:
            "D-39 locks that the pinned literals are derived from the ledger as an explicit amendment; keeping 15 as a literal would make the D-40 duplicate retirement impossible without weakening a gate, while deriving the count keeps every skip, retry and flaky rejection and the 12 canonical cells intact.",
          evidence: [
            %{
              path: "scripts/ci/verify_phase252_stories.mjs",
              marker: "function validateRenderResults"
            },
            %{
              path: "scripts/ci/generate_phase252_acceptance.mjs",
              marker: "function validateBrowser"
            },
            %{path: "scripts/ci/phase252_reporters.mjs", marker: "function browserBindings"},
            %{
              path: "scripts/ci/generate_phase252_acceptance.test.mjs",
              marker: "pooled cells and incomplete UI or edge predicates are rejected"
            },
            %{
              path: "accrue_admin/test/accrue_admin/dev/subscription_manifest_test.exs",
              marker: "generated guide preserves Phase 253 compiled routes"
            }
          ],
          record_ids: ["CUR-254-06"],
          owner_ack: %{date: "2026-10-28", status: "owner-accepted at plan time"}
        }
      ]
    end

    @doc "Returns the validated curation records, sorted by id."
    @spec curation_records() :: [map()]
    def curation_records do
      curation_records_for(raw_curation_records())
    end

    @doc "Normalizes and validates curation records against the frozen baseline."
    @spec curation_records_for([map()]) :: [map()]
    def curation_records_for(records) when is_list(records) do
      baseline = frozen_baseline()
      normalized = Enum.map(records, &normalize_curation_record!(&1, baseline))

      duplicate =
        normalized
        |> Enum.group_by(& &1.id)
        |> Enum.find(fn {_id, same} -> length(same) > 1 end)

      if duplicate do
        {id, _same} = duplicate
        raise ArgumentError, "duplicate curation record id: #{id}"
      end

      Enum.sort_by(normalized, & &1.id)
    end

    def curation_records_for(_records),
      do: raise(ArgumentError, "curation records must be a list")

    defp raw_curation_records do
      [
        primitive_retain_record(
          "CUR-254-01",
          "/components/detail",
          %{
            owner: "AccrueAdmin.Components.Detail.summary_list/1",
            evidence: [
              %{
                path: "accrue_admin/lib/accrue_admin/components/detail.ex",
                marker: "def summary_list(assigns) do"
              },
              %{path: "storybook/components/detail.story.exs", marker: "summary_list_story"}
            ]
          },
          "Only Storybook coverage of the Detail.summary_list/1 primitive API (read-only, change/view action and long-label rows). The subscription story renders it only through the whole subscription area.",
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/components/overlay_components_test.exs#renders a semantic summary-list dl with read-only and long value rows",
            protects:
              "Detail.summary_list/1 keeps its semantic description-list rows for read-only and long values"
          }
        ),
        primitive_retain_record(
          "CUR-254-02",
          "/components/overlay",
          %{
            owner: "AccrueAdmin.Components.Overlay.overlay/1",
            evidence: [
              %{
                path: "accrue_admin/lib/accrue_admin/components/overlay.ex",
                marker: "def overlay(assigns) do"
              },
              %{path: "storybook/components/overlay.story.exs", marker: "overlay_story"}
            ]
          },
          "Only Storybook coverage of the Overlay primitive API (desktop and mobile drawer, modal and popover shells, reduced motion). The subscription action drawer exercises one presentation of it.",
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/components/overlay_components_test.exs#renders drawer presentation through the body-level overlay root",
            protects:
              "Overlay renders every presentation through the body-level overlay root with its focus contract"
          }
        ),
        primitive_retain_record(
          "CUR-254-03",
          "/components/page_header",
          %{
            owner: "AccrueAdmin.Components.PageHeader.page_header/1",
            evidence: [
              %{
                path: "accrue_admin/lib/accrue_admin/components/page_header.ex",
                marker: "def page_header(assigns) do"
              },
              %{path: "storybook/components/page_header.story.exs", marker: "page_header_story"}
            ]
          },
          "Only Storybook coverage of the PageHeader slot contract (actions, stat strip, filter toolbar, long content, combined controls) outside the subscription collection page.",
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/components/page_header_test.exs#renders breadcrumbs, required title, semantic markers, and exactly one h1",
            protects:
              "PageHeader keeps its breadcrumb, title, semantic marker and single h1 slot contract"
          }
        ),
        braintree_pruned_record(),
        dunning_active_record(),
        populated_retire_record(),
        provider_pruned_merge_record()
      ]
    end

    # D-40: the compatibility id `populated` was a pure alias. The fact source delegated
    # `fetch!(:populated)` to `fetch!(:active)` and the generated expected block is identical, so
    # the two story variations render the same thing. The blocks below are pinned literals taken
    # from the manifest at the origin commit (never recomputed, the entry no longer exists);
    # verify_phase254_curation.mjs re-derives both blocks and the alias from `git show` at
    # provenance.origin_commit and fails on any difference.
    @populated_origin_commit "4066238de20c0de06000504a65db4d15cd5096d0"
    @active_blocks %{
      fact: %{
        actor: "vendor billing support operator",
        job: "understand subscription state and choose a supported next action",
        input_source: "deterministic Cadence scenario facts",
        production_renderer: "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
        proof_lane: "static render",
        composition_tier: "component"
      },
      expected: %{
        identity: %{
          actor: "vendor billing support operator",
          owner_slug: "cadence-demo",
          customer_id: "3a632d30-37d1-4c08-a5bf-2b14f2862520",
          customer_processor_id: "cus_cadence_active",
          customer_name: "Acme Research",
          subscription_id: "ea26f232-b276-42bb-b862-d5c1b7d9d457",
          subscription_processor_id: "sub_cadence_active"
        },
        facts: %{
          currency: "usd",
          amount_minor: 12_500,
          price_ids: ["pro_monthly_2026"],
          quantities: [12]
        },
        lifecycle: %{
          status: "active",
          cancel_at_period_end: false,
          current_period_start: "2026-10-24T12:00:00Z",
          current_period_end: "2026-11-24T12:00:00Z"
        },
        actions: %{
          owner: "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
          proof: "rendered by production eligibility; no action dispatch claim"
        }
      }
    }

    defp populated_retire_record do
      %{
        id: "CUR-254-06",
        subject: %{
          story_path: @frozen_subscription_story_path,
          variation_id: "populated",
          scenario_id: "populated"
        },
        disposition: "retire",
        reason_class: "duplicate",
        reachability: %{
          state: "historic_supported",
          owner: "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
          evidence: [
            %{
              path: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
              marker: "def subscription_area(assigns) do"
            },
            %{
              path: "accrue_admin/storybook/_support/subscription_manifest.ex",
              marker:
                "@frozen_compatibility_ids [\"braintree_pruned\", \"dunning_active\", \"populated\"]"
            }
          ]
        },
        reason:
          "A pure alias: the fact source delegated fetch!(:populated) to fetch!(:active) and the generated expected block equals the active block, so the variation renders exactly what active renders. The survivors are the subscription_detail active variation and the page-tier active story.",
        reason_evidence: %{kind: "fact_expected_equality"},
        duplicate_evidence: %{subject: @active_blocks, survivor: @active_blocks},
        alias_evidence: %{
          facts_path: "dev_support/ui_scenarios/cadence_subscriptions.exs",
          subject_scenario: "populated",
          survivor_scenario: "active"
        },
        survivor: %{kind: "manifest_entry", key: "#{@subscription_story_path}||active"},
        additional_survivors: [
          %{kind: "story", key: "/pages/subscription", variation_id: "active"}
        ],
        preserved_regressions: [
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/dev/subscription_story_slice_test.exs#the declared active variation renders the production area from real facts without Repo",
            protects:
              "the active subscription_detail variation renders the production area from the same facts the alias used"
          },
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/dev/subscription_story_slice_test.exs#canonical lifecycle variation IDs sit beside preserved compatibility IDs",
            protects:
              "the remaining compatibility ids stay story variations and the retired id stays absent"
          },
          %{
            test_ref:
              "accrue_admin/e2e/subscription-stories-phase252.spec.js#reconciles every declared direct render against the generated manifest",
            protects:
              "every remaining compatibility render case (braintree_pruned, dunning_active) still renders in the browser lane"
          }
        ],
        reference_scan: %{
          # The frozen baseline legitimately names the retired id, and the manifest test asserts it
          # as a positive control. A context pattern keeps unrelated "populated" list-state markers
          # (data-ax-state, test titles) from counting as references to this variation.
          allowed_paths: [
            "accrue_admin/storybook/_support/subscription_manifest.ex",
            "accrue_admin/test/accrue_admin/dev/subscription_manifest_test.exs"
          ],
          contexts: [
            ":populated\\b",
            "\\|\\|populated\\b",
            "variation_id=populated\\b",
            "\\bvariation_id\\b.*[\"']populated[\"']",
            "\\b(scenario_id|route_variation_id)[\"']?\\s*[:=]+\\s*[\"']populated[\"']"
          ]
        },
        kitchen_impact: "none",
        provenance: %{origin_commit: @populated_origin_commit, decided_in: "254-06-02"}
      }
    end

    # D-40: retained and reclassified; the provider-pruned action menu is a provider-boundary
    # negative, not a canonical lifecycle state.
    defp braintree_pruned_record do
      %{
        id: "CUR-254-04",
        subject: %{
          story_path: @frozen_subscription_story_path,
          variation_id: "braintree_pruned",
          scenario_id: "braintree_pruned"
        },
        disposition: "reclassify",
        classification: "provider-boundary negative",
        reason_class: nil,
        reachability: %{
          state: "reachable",
          owner: "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
          evidence: [
            %{
              path: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
              marker: "braintree_processor?(@subscription)"
            },
            %{
              path: "dev_support/ui_scenarios/cadence_subscriptions.exs",
              marker: "def fetch!(:braintree_pruned)"
            }
          ]
        },
        reason:
          "A Braintree-backed subscription prunes unsupported provider actions and shows Braintree guidance instead. The variation is the only subscription_detail story that proves the provider boundary, so it is retained and reclassified as a provider-boundary negative rather than a lifecycle state.",
        reason_evidence: %{kind: "provider_boundary_negative"},
        survivor: %{kind: "manifest_entry", key: "#{@subscription_story_path}||braintree_pruned"},
        preserved_regressions: [
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/components/subscription_area_test.exs#provider-pruned empty action groups are omitted for a valid Braintree subscription",
            protects:
              "a Braintree subscription renders only its supported danger-zone action group and omits empty provider-pruned groups"
          }
        ],
        kitchen_impact: "none",
        provenance: %{origin_commit: @frozen_source_commit, decided_in: "254-04-03"}
      }
    end

    # D-40: the Phase 195 spec promised a default-open recovery drill for this subscription; the
    # compatibility story now renders the production area's Payment recovery section only.
    defp dunning_active_record do
      %{
        id: "CUR-254-05",
        subject: %{
          story_path: @frozen_subscription_story_path,
          variation_id: "dunning_active",
          scenario_id: "dunning_active"
        },
        disposition: "reclassify",
        classification: "recovery-claim drift",
        reason_class: nil,
        reachability: %{
          state: "reachable",
          owner: "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
          evidence: [
            %{
              path:
                ".planning/milestones/v1.54-phases/195-exemplar-b-subscription-detail/195-UI-SPEC.md",
              marker: "dunning-active default-open recovery drill"
            },
            %{
              path: "accrue_admin/test/accrue_admin/components/subscription_area_test.exs",
              marker: "Floki.find(dunning, \"[aria-label='Payment recovery']\") != []"
            }
          ]
        },
        reason:
          "Claim drift: Phase 195 described this variation as a dunning-active default-open recovery drill (recovery drill open), but the story now renders the production subscription area, whose recovery evidence is a Payment recovery section only. The variation is retained for the optional Payment recovery section. The page-tier past-due and recovery state is uncovered and stays gated on retry/campaign-history integrity.",
        reason_evidence: %{kind: "claim_drift"},
        gap: %{
          state: "page-tier past-due and dunning recovery",
          entry_trigger: "retry/campaign-history integrity"
        },
        survivor: %{kind: "manifest_entry", key: "#{@subscription_story_path}||dunning_active"},
        preserved_regressions: [
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/components/subscription_area_test.exs#optional seats and dunning rows follow real item and lifecycle evidence",
            protects:
              "the Payment recovery section appears only for a subscription with a started dunning campaign"
          }
        ],
        kitchen_impact: "none",
        provenance: %{origin_commit: @frozen_source_commit, decided_in: "254-04-03"}
      }
    end

    # D-40: action_menu/provider_pruned is merged into two survivors. Its menu shape duplicates the
    # `danger` variation (one open Danger zone group of danger items); its provider claim was a
    # story-local rule, so the real provider-boundary claim lives in subscription_detail
    # braintree_pruned. The shape blocks are pinned literals taken from the story source at the
    # origin commit; verify_phase254_curation.mjs re-parses both variations there and fails on any
    # difference, and re-parses the surviving `danger` variation in the current tree.
    @provider_pruned_origin_commit "1325da6a6082e48788f6e9df607726dec1469d9f"
    @danger_zone_shape %{
      fact: %{story_state: "open"},
      expected: %{group_shape: [%{label: "Danger zone", item_kinds: ["danger"]}]}
    }

    defp provider_pruned_merge_record do
      %{
        id: "CUR-254-07",
        subject: %{
          story_path: "/components/action_menu",
          variation_id: "provider_pruned",
          scenario_id: nil
        },
        disposition: "merge",
        reason_class: "duplicate",
        reachability: %{
          state: "reachable",
          owner: "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
          evidence: [
            %{
              path: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
              marker: "braintree_processor?(@subscription)"
            },
            %{
              path: "accrue_admin/lib/accrue_admin/components/dropdown_menu.ex",
              marker: "def action_menu(assigns) do"
            }
          ]
        },
        reason:
          "Duplicate menu shape plus a stale story-local provider rule. provider_pruned renders one open Danger zone group of danger items, the same shape the danger variation renders (story state, group label sequence and item kinds; item count and description text are not part of the shape). Its provider claim was a hand-written Stripe-only description on one item that production eligibility never used; the real Braintree pruning is rendered by SubscriptionLive.subscription_area/1 through the braintree_pruned subscription_detail variation and pinned by the provider-pruned regression.",
        reason_evidence: %{kind: "fact_expected_equality"},
        duplicate_evidence: %{subject: @danger_zone_shape, survivor: @danger_zone_shape},
        shape_evidence: %{
          path: "storybook/components/action_menu.story.exs",
          subject: %{variation_id: "provider_pruned", groups: "provider_pruned_groups"},
          survivor: %{variation_id: "danger", groups: "danger_groups"}
        },
        survivor: %{kind: "story", key: "/components/action_menu", variation_id: "danger"},
        additional_survivors: [
          %{kind: "manifest_entry", key: "#{@subscription_story_path}||braintree_pruned"}
        ],
        preserved_regressions: [
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/components/overlay_components_test.exs#renders a non-modal disclosure menu with button menuitems",
            protects:
              "the action menu keeps its Danger zone group last with danger-styled menu items (the shape danger and provider_pruned shared)"
          },
          %{
            test_ref:
              "accrue_admin/test/accrue_admin/components/subscription_area_test.exs#provider-pruned empty action groups are omitted for a valid Braintree subscription",
            protects:
              "a Braintree subscription renders only its supported Danger zone group through the production owner (the real provider claim)"
          }
        ],
        reference_scan: %{
          allowed_paths: [
            "accrue_admin/storybook/_support/subscription_manifest.ex",
            "accrue_admin/test/accrue_admin/dev/subscription_manifest_test.exs"
          ]
        },
        kitchen_impact: "none",
        provenance: %{origin_commit: @provider_pruned_origin_commit, decided_in: "254-06-03"}
      }
    end

    # Record subjects name the frozen baseline path; a live entry for the re-nested subscription
    # detail story resolves to it so the reclassification still attaches to the entry.
    defp frozen_story_path(@subscription_story_path), do: @frozen_subscription_story_path
    defp frozen_story_path(story_path), do: story_path

    defp reclassification_for(story_path, variation_id) do
      frozen_path = frozen_story_path(story_path)

      Enum.find_value(curation_records(), {nil, nil}, fn record ->
        if record.disposition == "reclassify" and record.subject.story_path == frozen_path and
             record.subject.variation_id == variation_id do
          {record.id, record.classification}
        end
      end)
    end

    defp primitive_retain_record(id, story_path, reachability, reason, regression) do
      %{
        id: id,
        subject: %{story_path: story_path, variation_id: nil, scenario_id: nil},
        disposition: "retain",
        reason_class: nil,
        reachability: Map.put(reachability, :state, "reachable"),
        reason: reason,
        reason_evidence: %{kind: "retained_primitive_regression"},
        survivor: %{kind: "story", key: story_path},
        preserved_regressions: [regression],
        kitchen_impact: "none",
        provenance: %{origin_commit: @frozen_source_commit, decided_in: "254-04-01"}
      }
    end

    defp normalize_curation_record!(record, baseline) when is_map(record) do
      for field <- [:id, :disposition, :reason] do
        unless non_empty_string?(Map.get(record, field)) do
          raise ArgumentError, "curation record is missing #{field}"
        end
      end

      unless record.disposition in @curation_dispositions do
        raise ArgumentError,
              "curation record #{record.id} has unsupported disposition: #{inspect(record.disposition)}"
      end

      unless Regex.match?(~r/\ACUR-254-\d{2,}\z/, record.id) do
        raise ArgumentError, "curation record id must look like CUR-254-NN: #{record.id}"
      end

      reason_class = Map.get(record, :reason_class)

      if record.disposition in ["retire", "merge"] and
           reason_class not in @curation_reason_classes do
        raise ArgumentError,
              "curation record #{record.id} (#{record.disposition}) needs a reason class: #{inspect(reason_class)}"
      end

      if reason_class != nil and reason_class not in @curation_reason_classes do
        raise ArgumentError,
              "curation record #{record.id} has unsupported reason class: #{inspect(reason_class)}"
      end

      subject = Map.get(record, :subject, %{})

      unless non_empty_string?(Map.get(subject, :story_path)) do
        raise ArgumentError, "curation record #{record.id} is missing subject.story_path"
      end

      unless Enum.any?(baseline.subjects, fn frozen ->
               frozen.story_path == subject.story_path and
                 (subject.variation_id == nil or frozen.variation_id == subject.variation_id)
             end) do
        raise ArgumentError,
              "curation record #{record.id} subject #{inspect(subject)} is absent from the frozen baseline"
      end

      reachability = Map.get(record, :reachability, %{})

      unless Map.get(reachability, :state) in @curation_reachability_states and
               non_empty_string?(Map.get(reachability, :owner)) and
               Map.get(reachability, :evidence, []) != [] do
        raise ArgumentError,
              "curation record #{record.id} needs reachability state, owner, and evidence"
      end

      unless Map.get(record.survivor, :kind) in @curation_survivor_kinds and
               non_empty_string?(Map.get(record.survivor, :key)) do
        raise ArgumentError, "curation record #{record.id} needs a survivor kind and key"
      end

      for extra <- Map.get(record, :additional_survivors, []) do
        unless Map.get(extra, :kind) in @curation_survivor_kinds and
                 non_empty_string?(Map.get(extra, :key)) do
          raise ArgumentError, "curation record #{record.id} has an invalid additional survivor"
        end
      end

      if record.disposition in ["retire", "merge"] and reason_class == "duplicate" do
        evidence = Map.get(record, :duplicate_evidence)

        unless is_map(evidence) and is_map(Map.get(evidence, :subject)) and
                 Map.get(evidence, :subject) == Map.get(evidence, :survivor) do
          raise ArgumentError,
                "curation record #{record.id} is a duplicate and needs equal subject and survivor evidence blocks"
        end
      end

      unless Map.get(record, :preserved_regressions, []) != [] do
        raise ArgumentError, "curation record #{record.id} needs a preserved regression"
      end

      unless Map.get(record, :kitchen_impact) == "none" do
        raise ArgumentError, "curation record #{record.id} must have kitchen_impact none"
      end

      if record.disposition == "reclassify" and
           not non_empty_string?(Map.get(record, :classification)) do
        raise ArgumentError, "curation record #{record.id} (reclassify) needs a classification"
      end

      record
    end

    defp normalize_curation_record!(_record, _baseline),
      do: raise(ArgumentError, "curation record must be a map")

    @doc "Writes the curation ledger as deterministic JSON through a temp file and an atomic rename."
    @spec write_curation!(Path.t(), keyword()) :: :ok
    def write_curation!(path, opts \\ []) when is_binary(path) do
      writer = Keyword.get(opts, :writer, &File.write!/2)

      json =
        curation_ledger()
        |> ordered_json()
        |> Jason.encode!(pretty: true)
        |> Kernel.<>("\n")

      path |> Path.dirname() |> File.mkdir_p!()
      temp = "#{path}.tmp-#{System.unique_integer([:positive])}"

      try do
        writer.(temp, json)
        File.rename!(temp, path)
        :ok
      after
        File.rm(temp)
      end
    end

    @doc "Rejects a committed curation ledger that differs from the one compiled from current source."
    @spec verify_curation!(Path.t()) :: :ok
    def verify_curation!(path) when is_binary(path) do
      committed = path |> File.read!() |> Jason.decode!()
      current = curation_ledger() |> Jason.encode!() |> Jason.decode!()

      unless committed == current do
        raise ArgumentError,
              "curation ledger is stale; regenerate it with node scripts/ci/verify_phase254_curation.mjs --write"
      end

      :ok
    end

    # BEAM map key order is not alphabetical, so every map is rewritten as an ordered object to keep
    # the generated bytes stable across builds.
    defp ordered_json(%{} = map) when not is_struct(map) do
      map
      |> Enum.map(fn {key, value} -> {to_string(key), ordered_json(value)} end)
      |> Enum.sort_by(&elem(&1, 0))
      |> Jason.OrderedObject.new()
    end

    defp ordered_json(list) when is_list(list), do: Enum.map(list, &ordered_json/1)
    defp ordered_json(other), do: other

    @doc "Checks that a direct URL still names the entry's compiled story and variation route."
    @spec route_matches?(map(), String.t()) :: boolean()
    def route_matches?(entry, url) when is_map(entry) and is_binary(url) do
      expected_url = Map.get(entry, :url, Map.get(entry, "url"))
      variation_id = Map.get(entry, :route_variation_id, Map.get(entry, "route_variation_id"))

      if is_binary(expected_url) and is_binary(variation_id) do
        expected = URI.parse(expected_url)
        actual = URI.parse(url)
        query = URI.decode_query(actual.query || "")

        actual.scheme == expected.scheme and actual.host == expected.host and
          actual.path == expected.path and query["variation_id"] == variation_id
      else
        false
      end
    rescue
      ArgumentError -> false
    end

    def route_matches?(_entry, _url), do: false

    @doc "Seeds one uncovered caller job for each live route in the Admin and Portal routers."
    @spec route_seeded_jobs() :: [map()]
    def route_seeded_jobs do
      root = repository_root()

      [
        {"admin", "accrue_admin/lib/accrue_admin/router.ex"},
        {"portal", "accrue_portal/lib/accrue_portal/router.ex"}
      ]
      |> Enum.flat_map(fn {surface, relative_path} ->
        source = File.read!(Path.join(root, relative_path))
        route_seeded_jobs_from(source, surface, relative_path)
      end)
      |> caller_map_for()
    end

    @doc "Parses a router source string into deterministic uncovered route rows (fixture-friendly)."
    @spec route_seeded_jobs(String.t()) :: [map()]
    def route_seeded_jobs(source) when is_binary(source) do
      surface = if String.contains?(source, "AccruePortal"), do: "portal", else: "admin"

      source_path =
        if surface == "portal",
          do: "accrue_portal/lib/accrue_portal/router.ex",
          else: "router_fixture.ex"

      source
      |> route_seeded_jobs_from(surface, source_path)
      |> caller_map_for()
    end

    defp route_seeded_jobs_from(source, surface, source_path) do
      source
      |> String.split("\n")
      |> Enum.with_index(1)
      |> Enum.reduce({[], []}, fn {line, line_number}, {scopes, rows} ->
        indentation = String.length(line) - String.length(String.trim_leading(line))
        trimmed = String.trim_leading(line)

        cond do
          String.starts_with?(trimmed, "end") ->
            {Enum.reject(scopes, &(&1.indentation >= indentation)), rows}

          String.starts_with?(trimmed, "scope ") and Regex.match?(~r/\bdo\s*$/, trimmed) ->
            captures =
              Regex.run(
                ~r/^scope\s+(?:"([^"]+)"|([^,\s]+))(?:,\s*([A-Z][A-Za-z0-9_.]*))?.*\bdo\s*$/,
                trimmed
              ) || []

            scope = %{
              indentation: indentation,
              path: Enum.at(captures, 1),
              module: Enum.at(captures, 3)
            }

            {[scope | scopes], rows}

          true ->
            case Regex.run(
                   ~r/^\s*live\(\s*"([^"]+)"\s*,\s*([A-Za-z0-9_.]+)\s*,\s*:([A-Za-z0-9_]+)\s*\)/,
                   line
                 ) do
              [_, route, module_alias, action] ->
                active_scopes =
                  scopes
                  |> Enum.filter(&(&1.indentation < indentation))
                  |> Enum.sort_by(& &1.indentation)

                route_path =
                  Enum.reduce(active_scopes, route, fn scope, current ->
                    if is_binary(scope.path) and String.starts_with?(scope.path, "/") do
                      Path.join(
                        String.trim_trailing(scope.path, "/"),
                        String.trim_leading(current, "/")
                      )
                    else
                      current
                    end
                  end)

                module_prefix = active_scopes |> Enum.reverse() |> Enum.find_value(& &1.module)

                module =
                  cond do
                    String.contains?(module_alias, ".") -> module_alias
                    is_binary(module_prefix) -> "#{module_prefix}.#{module_alias}"
                    true -> module_alias
                  end

                job = route_job(module, action)
                evidence = "#{source_path}:#{line_number}: #{String.trim(line)}"

                row = %{
                  label: "#{job} route",
                  owner: "#{module}.#{action}/1",
                  path: source_path,
                  tier: "job",
                  state: "uncovered",
                  evidence: evidence,
                  reason:
                    "This live route has not yet been assessed for curated job and state coverage.",
                  surface: surface,
                  actor: route_actor(surface),
                  job: job,
                  covering_keys: [],
                  uncovered_states: ["unmapped route job"],
                  entry_trigger: "Route exists without a curated coverage assessment.",
                  review_trigger: "A router or LiveView contract changes.",
                  manifest_keys: [],
                  route_path: route_path,
                  route_evidence: evidence,
                  classification: "router-seeded uncovered route"
                }

                {scopes, [row | rows]}

              _ ->
                {scopes, rows}
            end
        end
      end)
      |> elem(1)
      |> Enum.reverse()
      |> case do
        [] ->
          raise ArgumentError, "router source contains no live routes"

        rows ->
          duplicate_route =
            rows
            |> Enum.group_by(& &1.route_path)
            |> Enum.find(fn {_route_path, matching_rows} -> length(matching_rows) > 1 end)

          if duplicate_route do
            {route_path, _matching_rows} = duplicate_route
            raise ArgumentError, "router source maps a live route more than once: #{route_path}"
          end

          rows
      end
    end

    defp route_actor("portal"), do: "Portal customer"
    defp route_actor(_surface), do: "Admin operator"

    defp route_job(module, action) do
      module_name =
        module
        |> String.split(".")
        |> List.last()
        |> String.replace_suffix("Live", "")
        |> Macro.underscore()
        |> String.replace("_", " ")

      action_name = %{"index" => "list", "show" => "view", "new" => "create", "edit" => "edit"}
      "#{module_name} #{Map.get(action_name, action, action)}"
    end

    @doc "Returns stable production call-site rows linked to compiled story declarations and registry contracts."
    @spec caller_map() :: [map()]
    def caller_map do
      root = repository_root()
      entries = entries()
      manifest_keys = Enum.map(entries, & &1.key) |> Enum.sort()

      component_rows =
        [
          {"Detail.summary_card/1", nil, "Detail.summary_card title="},
          {"Detail.summary_list/1", nil, "Detail.summary_list"},
          {"StatusBadge.status_badge/1", "status", "StatusBadge.status_badge"},
          {"IdBadge.id_badge/1", "id-badge", "IdBadge.id_badge"},
          {"DropdownMenu.action_menu/1", nil, "DropdownMenu.action_menu"},
          {"Action band buttons", "button", "class=\"ax-button ax-button-primary\""}
        ]
        |> Enum.map(fn {label, family, marker} ->
          extra =
            if family do
              variants = ComponentRegistry.variants_for(family)

              unless variants != [] do
                raise ArgumentError,
                      "subscription caller has no component registry family: #{family}"
              end

              %{registry_family: family, registry_variants: Enum.map(variants, & &1.variant)}
            else
              %{}
            end

          caller_row!(
            root,
            label,
            "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
            "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
            marker,
            "component",
            "reachable",
            manifest_keys: manifest_keys,
            story_path: @subscription_story_path,
            extra: extra
          )
        end)

      story_rows =
        Enum.map(entries, fn entry ->
          compatibility? =
            entry.variation_id in @frozen_compatibility_ids

          caller_row!(
            root,
            "#{entry.variation_id} story variation",
            "AccrueAdmin.Storybook.Groups.SubscriptionDetail.variations/0",
            "storybook/groups/subscription_detail.story.exs",
            ":#{entry.variation_id},",
            "component",
            "reachable",
            manifest_keys: [entry.key],
            story_path: entry.story_path,
            manifest_urls: [entry.url],
            contract: entry.scenario_id,
            classification:
              if(compatibility?,
                do: "source-supported compatibility declaration",
                else: "selected subscription state"
              )
          )
        end)

      group_contract =
        ComponentRegistry.group_contract_by_slug("detail-header-metadata-actions") ||
          raise ArgumentError,
                "subscription detail group contract is missing from ComponentRegistry"

      group_row =
        caller_row!(
          root,
          group_contract.name,
          "AccrueAdmin.Dev.ComponentRegistry.group_contracts/0",
          "accrue_admin/lib/accrue_admin/dev/component_registry.ex",
          group_contract.proof_id,
          "group",
          "uncovered",
          reason:
            "The selected subscription story reaches the shared area and action band, but does not render the full registered detail-header group contract.",
          contract: group_contract.slug,
          registry_proof_id: group_contract.proof_id,
          registry_components: group_contract.primary_components
        )

      area_row =
        caller_row!(
          root,
          "Subscription summary, facts, and eligible actions",
          "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
          "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
          "def subscription_area(assigns) do",
          "area",
          "reachable",
          manifest_keys: manifest_keys,
          story_path: @subscription_story_path
        )

      section_row =
        caller_row!(
          root,
          "Subscription actions section",
          "AccrueAdmin.Live.SubscriptionLive.subscription_area/1",
          "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
          ~s(actions_label="Subscription actions"),
          "section",
          "reachable",
          manifest_keys: manifest_keys,
          story_path: @subscription_story_path
        )

      admin_rows = [
        caller_row!(
          root,
          "Admin subscription detail page",
          "AccrueAdmin.Live.SubscriptionLive.render/1",
          "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
          "<.subscription_area",
          "page",
          "reachable",
          reason:
            "The legacy detail Storybook route renders subscription_area/1 only. It does not prove the whole-page shell, breadcrumb, related resources, drill sections, or full-page route; the whole page is covered by the Phase 253 page stories listed here (presentation only).",
          surface: "admin",
          actor: "support operator",
          job: "inspect subscription detail and review an action",
          manifest_keys: @phase253_page_keys,
          story_path: "/pages/subscription",
          uncovered_states: [],
          route_path: "/subscriptions/:id",
          route_evidence:
            source_evidence!(
              root,
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/subscriptions/:id\", AccrueAdmin.Live.SubscriptionLive"
            )
        ),
        caller_row!(
          root,
          "Admin subscription list",
          "AccrueAdmin.Live.SubscriptionsLive.render/1",
          "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
          "def render(assigns) do",
          "job",
          "reachable",
          reason:
            "Covered by the Phase 253 collection stories listed here (presentation only: the actual toolbar, result, table and pagination composition for each declared state); mounted list behavior is proven by the mounted tests.",
          surface: "admin",
          actor: "support operator",
          job: "subscription worklist",
          manifest_keys: @phase253_collection_keys,
          story_path: "/groups/subscriptions_collection",
          uncovered_states: [],
          route_path: "/subscriptions",
          route_evidence:
            source_evidence!(
              root,
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/subscriptions\", AccrueAdmin.Live.SubscriptionsLive"
            )
        ),
        caller_row!(
          root,
          "Admin mounted subscription action journey",
          "AccrueAdmin.Live.SubscriptionLive.handle_event/3",
          "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
          "def handle_event(\"open_action_drawer\"",
          "job",
          "reachable",
          reason:
            "Covered by SBK-06: the mounted journey test accrue_admin/test/accrue_admin/live/subscription_journey_test.exs follows list, detail, action review, step-up, result and context-preserving return, and the Phase 253 page stories listed here show the review and result states as presentation only. Static stories alone still do not exercise mount authorization, step-up, preview, confirmation, provider results, or persistence.",
          surface: "admin",
          actor: "support operator",
          job: "review and confirm subscription actions",
          manifest_keys: @phase253_journey_page_keys,
          story_path: "/pages/subscription",
          extra: %{covering_requirement: "SBK-06", covering_test: @sbk06_journey_test},
          route_path: "/subscriptions/:id",
          route_evidence:
            source_evidence!(
              root,
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/subscriptions/:id\", AccrueAdmin.Live.SubscriptionLive"
            )
        )
      ]

      portal_rows = [
        caller_row!(
          root,
          "Portal subscription list",
          "AccruePortal.Live.SubscriptionsLive.render/1",
          "accrue_portal/lib/accrue_portal/live/subscriptions_live.ex",
          "def render(assigns) do",
          "job",
          "gated",
          reason:
            "The customer-facing subscription list and its cancellation controls have no selected Portal Storybook composition.",
          surface: "portal",
          actor: "billing customer",
          job: "Portal subscription worklist",
          uncovered_states: ["subscription list", "cancellation controls"],
          entry_trigger: "contract verification plus dev/test harness",
          review_trigger: "Portal subscription contract or dev/test harness becomes available.",
          route_path: "/subscriptions",
          route_evidence:
            source_evidence!(
              root,
              "accrue_portal/lib/accrue_portal/router.ex",
              "live(\"/subscriptions\", AccruePortal.Live.SubscriptionsLive"
            )
        ),
        caller_row!(
          root,
          "Portal subscription detail page",
          "AccruePortal.Live.SubscriptionLive.render/1",
          "accrue_portal/lib/accrue_portal/live/subscription_live.ex",
          "def render(assigns) do",
          "job",
          "gated",
          reason:
            "Portal subscription detail, recovery messaging, and plan-change preview have no selected Storybook composition.",
          surface: "portal",
          actor: "billing customer",
          job: "Portal subscription detail and plan-change preview",
          uncovered_states: ["subscription detail", "recovery messaging", "plan-change preview"],
          entry_trigger: "contract verification plus dev/test harness",
          review_trigger: "Portal subscription contract or dev/test harness becomes available.",
          route_path: "/subscriptions/:id",
          route_evidence:
            source_evidence!(
              root,
              "accrue_portal/lib/accrue_portal/router.ex",
              "live(\"/subscriptions/:id\", AccruePortal.Live.SubscriptionLive"
            )
        ),
        caller_row!(
          root,
          "Portal mounted cancellation and plan-change journey",
          "AccruePortal.Live.SubscriptionLive.handle_event/3",
          "accrue_portal/lib/accrue_portal/live/subscription_live.ex",
          "\"confirm_plan_change\"",
          "job",
          "gated",
          reason:
            "Static stories do not exercise Portal authorization, plan-change preview/commit, cancellation, provider results, or persisted effects.",
          surface: "portal",
          actor: "billing customer",
          job: "Portal cancellation and plan-change journey",
          uncovered_states: [
            "authorization",
            "plan-change preview",
            "cancellation",
            "persisted result"
          ],
          entry_trigger: "contract verification plus dev/test harness",
          review_trigger: "Portal subscription contract or dev/test harness becomes available.",
          route_path: "/subscriptions/:id",
          route_evidence:
            source_evidence!(
              root,
              "accrue_portal/lib/accrue_portal/router.ex",
              "live(\"/subscriptions/:id\", AccruePortal.Live.SubscriptionLive"
            )
        ),
        caller_row!(
          root,
          "Mounted authority, provider completion, and persistence",
          "AccrueAdmin.Storybook.Groups.SubscriptionDetail.subscription_detail_story/1",
          "storybook/groups/subscription_detail.story.exs",
          "Every variation is a static render",
          "proof-lane",
          "not_applicable",
          reason:
            "These effects are not observable in the static render proof lane; the story delegates presentation and does not execute mounted or provider workflows.",
          story_path: @subscription_story_path
        )
      ]

      lifecycle_gap_rows = [
        caller_row!(
          root,
          "Admin subscription page trialing and canceled states",
          "AccrueAdmin.Live.SubscriptionLive.render/1",
          "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
          "<.subscription_area",
          "page",
          "uncovered",
          reason:
            "The selected page stories do not include the trialing or canceled subscription states.",
          surface: "admin",
          actor: "support operator",
          job: "inspect subscription lifecycle states",
          uncovered_states: ["trialing", "canceled"],
          entry_trigger: "A supported trialing or canceled state is selected for page coverage.",
          review_trigger: "Subscription lifecycle rendering changes.",
          route_path: "/subscriptions/:id",
          route_evidence:
            source_evidence!(
              root,
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/subscriptions/:id\", AccrueAdmin.Live.SubscriptionLive"
            )
        ),
        caller_row!(
          root,
          "Admin subscription page past-due recovery state",
          "AccrueAdmin.Live.SubscriptionLive.render/1",
          "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
          "<.subscription_area",
          "page",
          "gated",
          reason:
            "Past-due recovery remains gated until retry and campaign-history integrity are available.",
          surface: "admin",
          actor: "support operator",
          job: "inspect past-due subscription recovery",
          uncovered_states: ["past_due"],
          entry_trigger: "retry/campaign-history integrity",
          review_trigger: "Retry and campaign-history integrity is verified.",
          route_path: "/subscriptions/:id",
          route_evidence:
            source_evidence!(
              root,
              "accrue_admin/lib/accrue_admin/router.ex",
              "live(\"/subscriptions/:id\", AccrueAdmin.Live.SubscriptionLive"
            )
        )
      ]

      curated_route_keys =
        (admin_rows ++ portal_rows ++ lifecycle_gap_rows)
        |> Enum.map(&{Map.get(&1, :surface), Map.get(&1, :route_path)})
        |> Enum.reject(fn {_surface, route_path} -> is_nil(route_path) end)
        |> MapSet.new()

      seeded_route_rows =
        route_seeded_jobs()
        |> Enum.reject(&MapSet.member?(curated_route_keys, {&1.surface, &1.route_path}))

      ([group_row, area_row, section_row] ++
         component_rows ++
         story_rows ++
         admin_rows ++
         portal_rows ++
         lifecycle_gap_rows ++
         seeded_route_rows)
      |> caller_map_for()
    end

    @doc "Normalizes and validates caller coverage rows, refusing empty or duplicate identities."
    @spec caller_map_for([map()]) :: [map()]
    def caller_map_for(rows) when is_list(rows) do
      if rows == [] do
        raise ArgumentError, "production caller source contains zero rows"
      end

      normalized = Enum.map(rows, &normalize_caller_row!/1)

      duplicate =
        normalized
        |> Enum.group_by(& &1.key)
        |> Enum.find(fn {_key, matching_rows} -> length(matching_rows) > 1 end)

      if duplicate do
        {key, _matching_rows} = duplicate
        raise ArgumentError, "duplicate production caller identity: #{key}"
      end

      Enum.sort_by(normalized, &{&1.owner, &1.path, &1.tier, &1.state, &1.label, &1.key})
    end

    def caller_map_for(_rows),
      do: raise(ArgumentError, "production caller source must be a non-empty list")

    @doc "Writes a deterministic guide from the current production caller map."
    @spec write_coverage_guide!(Path.t()) :: :ok
    def write_coverage_guide!(path) when is_binary(path) do
      contents = coverage_guide()
      path |> Path.dirname() |> File.mkdir_p!()
      File.write!(path, contents)
    end

    @doc "Renders the deterministic current caller and composition guide."
    @spec coverage_guide() :: String.t()
    def coverage_guide do
      rows = caller_map()

      sections = [
        {"Reachable", "reachable"},
        {"Uncovered", ["uncovered", "gated"]},
        {"Not applicable", "not_applicable"}
      ]

      state_tables =
        Enum.map(sections, fn {title, state} ->
          state_rows =
            Enum.filter(rows, fn row ->
              if is_list(state), do: row.state in state, else: row.state == state
            end)

          [
            "## #{title}",
            "",
            "| Surface | Actor | Job | State | Tier | Caller | Production owner | Covering keys | Uncovered states | Entry trigger | Review trigger | Source evidence | Route / story links | Contract or reason |",
            "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |",
            Enum.map(state_rows, &guide_row/1),
            ""
          ]
        end)

      compatibility =
        rows
        |> Enum.filter(&(&1.classification == "source-supported compatibility declaration"))
        |> Enum.map(&"`#{&1.label}` (`#{&1.contract}`)")
        |> Enum.join(", ")

      digests =
        source_digests()
        |> Map.merge(phase253_guide_source_digests())
        |> Enum.sort()
        |> Enum.map(fn {source, digest} -> "- `#{source}` — `#{digest}`" end)

      [
        "# Production caller and composition coverage",
        "",
        "Generated from compiled subscription Storybook declarations, production source call sites, current router routes, and ComponentRegistry contracts. `Reachable` means the named source is linked to a selected static-render manifest entry; browser DOM verification is supplied separately by Phase 252-06.",
        "",
        "The composition trace is component → group → area → section → page. The current story calls the same `SubscriptionLive.subscription_area/1` owner used by the Admin detail page, and includes its action band. The legacy detail Storybook route `/dev/storybook/groups/subscription_detail` does not prove a whole page.",
        "",
        "Selected story IDs are discovered from the compiled tree. Source-supported compatibility declarations retained with their scenario contracts: #{compatibility}.",
        "",
        "Phase 253's compiled composition supplement below documents the Admin whole-page and collection stories. Mounted route and action-journey behavior is verified separately. Portal subscription list/detail and mounted cancellation/plan-change jobs remain visible below for later coverage planning; this guide does not implement those jobs.",
        "",
        state_tables,
        adopter_brief_section(),
        next_job_candidate_section(),
        phase253_composition_section(),
        curation_section(),
        "## Source digests",
        "",
        digests,
        ""
      ]
      |> List.flatten()
      |> Enum.join("\n")
    end

    defp adopter_brief_section do
      rows = adopter_briefs()

      brief_rows =
        Enum.map(rows, fn brief ->
          cost = brief.maintenance_cost
          jobs = Enum.map_join(brief.jobs, "<br>", &"`#{&1.surface}: #{&1.job}`")
          classes = Enum.map_join(brief.equivalence_classes, "<br>", &"`#{&1}`")
          uncovered = Enum.map_join(brief.uncovered_states, "<br>", &"`#{&1}`")
          triggers = Enum.map_join(brief.review_triggers, "<br>", &guide_cell/1)
          implementation = if brief.implemented, do: "implemented", else: "synthetic target"

          profile_note =
            if brief.id == "self_hosted",
              do: "#{brief.profile_kind}; no seeds or stories",
              else: "#{implementation}"

          cost_summary =
            "#{cost.level}: #{cost.new_facts_fixtures} facts/fixtures, #{cost.browser_cells} browser cells, #{cost.browser_cost_s}s (#{Float.round(cost.budget_share * 100, 2)}% of frozen budget), #{cost.mounted_fixtures} mounted fixtures"

          profile =
            [
              brief.hosting_billing_shape,
              brief.volume_and_script_mix,
              brief.failure_profile_and_people_jobs
            ]
            |> Enum.map_join("<br>", &guide_cell/1)

          "| `#{brief.id}` | #{guide_cell(brief.product)} | #{guide_cell(profile_note)} | #{profile} | #{jobs} | #{uncovered} | #{triggers} | #{classes} | #{guide_cell(cost_summary)} | #{guide_cell(brief.limits)} |"
        end)

      [
        "## Synthetic adopter briefs",
        "",
        "These five profiles are synthetic design assumptions, not adopter research or usage evidence. Jobs, uncovered states, and review triggers link to the caller map above. Cost counts distinct uncovered `{surface, job, state}` facts/fixtures; each adds four composition browser cells (two widths × two themes), priced at the frozen composition-cell p90 of #{budget_composition_cell_p90()}s against the frozen #{budget_value()}s CIQ-04 budget. Levels are low at ≤2 facts, ≤8 cells, ≤2 mounted fixtures, and ≤2% of budget; medium at ≤6 facts, ≤24 cells, ≤4 mounted fixtures, and ≤5%; all larger estimates are high.",
        "",
        "| Profile | Fictional product | Status | Synthetic profile: hosting/billing, volume/script mix, people/failure profile | Caller-map jobs | Caller-map uncovered states | Review triggers | Distinct equivalence classes | Maintenance cost | Limits copied from the profile table |",
        "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |",
        brief_rows,
        ""
      ]
    end

    defp budget_composition_cell_p90 do
      budget = phase254_budget()
      budget["frozen"]["composition_cell"]["per_cell_p90_s"]
    end

    defp budget_value do
      phase254_budget()["frozen"]["value"]
    end

    defp phase254_budget do
      repository_root()
      |> Path.join(@phase254_budget_path)
      |> File.read!()
      |> Jason.decode!()
    end

    defp next_job_candidate_section do
      ledger = curation_ledger()
      next_job = ledger.next_job

      candidate_rows =
        Enum.map(next_job.candidates, fn candidate ->
          jobs = Enum.map_join(candidate.jobs, "<br>", &"`#{&1.surface}: #{&1.job}`")
          states = Enum.map_join(candidate.uncovered_states, "<br>", &"`#{&1}`")

          filter =
            if candidate.filters.gated,
              do: "filtered: #{Enum.map_join(candidate.filters.reasons, "; ", &guide_cell/1)}",
              else:
                if(candidate.filters.entry_trigger_met,
                  do: "eligible",
                  else: "entry trigger unmet"
                )

          score =
            "2×#{candidate.score.safety} safety + #{candidate.score.frequency} frequency − #{candidate.score.cost_penalty} cost = #{candidate.score.net_value}"

          cost = candidate.maintenance_cost

          maintenance =
            "#{cost.level}: #{cost.new_facts_fixtures} facts/fixtures, #{cost.browser_cells} cells, #{cost.browser_cost_s}s, #{cost.mounted_fixtures} mounted"

          tie_break =
            "#{candidate.tie_break.shared_owner_reuse} shared-owner reuse; horizon #{candidate.horizon_order}"

          "| #{candidate.horizon_order} | `#{candidate.id}` | #{guide_cell(candidate.label)} | #{jobs} | #{states} | #{guide_cell(filter)} | #{candidate.rank} | #{guide_cell(score)} | #{guide_cell(maintenance)} | #{candidate.shared_owner_reuse} | #{guide_cell(tie_break)} |"
        end)

      [
        "## Next-job candidates",
        "",
        "The recommendation is an input for a later choice, not a milestone or implementation commitment. Hard filters run before ranking: an existing uncovered caller-map job is required; any candidate containing a gated row is filtered. Recovery stays gated until retry/campaign-history integrity; Portal subscription work stays gated until contract verification plus a dev/test harness.",
        "",
        "Scoring is a qualitative curation assumption, not adopter research or usage evidence. Safety uses a 1–3 ordinal score at weight 2; frequency uses a 1–3 ordinal score at weight 1. Net value = weighted value − maintenance penalty (low 0, medium 2, high 4); high is ≥7, medium ≥4, otherwise low. The shared-owner reuse count breaks ties before the rolling-horizon order. Story counts do not enter the score.",
        "",
        "Status: `#{next_job.status}`. Recommendation input: `#{next_job.recommendation}`.",
        "",
        "| Horizon | Candidate | Existing UI job | Caller-map jobs | Uncovered states | Hard filter | Rank | Ordinal score | Maintenance cost | Shared-owner reuse | Tie-break |",
        "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |",
        candidate_rows,
        ""
      ]
    end

    defp phase253_composition_section do
      collection_entries = SubscriptionCompositionsManifest.collection_variation_entries()
      page_entries = SubscriptionCompositionsManifest.page_entries()

      collection_rows =
        Enum.map(collection_entries, fn entry ->
          "| `#{guide_cell(entry.variation_id)}` | `#{guide_cell(entry.scenario_id)}` | #{guide_route(entry.direct_path)} | #{guide_route(entry.iframe_path)} | `#{guide_cell(entry.production_renderer)}` | `#{guide_cell(entry.fact_source)}` | `#{guide_cell(entry.proof_lane)}` |"
        end)

      page_rows =
        Enum.map(page_entries, fn entry ->
          "| `#{guide_cell(entry.variation_id)}` | `#{guide_cell(entry.expected.scenario)}` | `#{guide_cell(entry.presentation_snapshot)}` | #{guide_route(entry.direct_path)} | `#{guide_cell(entry.production_renderer)}` | `#{guide_cell(entry.fact_source)}` | `#{guide_cell(entry.proof_lane)}` |"
        end)

      [
        "## Phase 253 compiled composition supplement",
        "",
        "This additive section is generated from `SubscriptionCompositionsManifest.collection_variation_entries/0` and `page_entries/0`. Phase 252's six canonical component entries and coverage assertions remain unchanged.",
        "",
        "Review the direct routes and their compiled renderers below. The collection also lists its iframe route because the browser evidence visits that compiled route.",
        "",
        "### Collection compositions",
        "",
        "| Variation | Scenario | Direct route | Story iframe route | Production renderer | Source facts | Proof lane |",
        "| --- | --- | --- | --- | --- | --- | --- |",
        collection_rows,
        "",
        "### Whole subscription pages",
        "",
        "| Variation | Scenario | Snapshot | Direct route | Production renderer | Source facts | Proof lane |",
        "| --- | --- | --- | --- | --- | --- | --- |",
        page_rows,
        "",
        "Presentation-only evidence covers settled appearance; it does not establish mounted authority, persistence, dispatch, or provider completion. Use the mounted route and action-journey tests for those claims. The collection preview is backed by validated development/test facts; it does not claim provider price lookup or a persisted action.",
        ""
      ]
    end

    defp curation_section do
      baseline = frozen_baseline()

      record_rows =
        Enum.map(curation_records(), fn record ->
          subject =
            case record.subject.variation_id do
              nil -> "`#{guide_cell(record.subject.story_path)}` (story)"
              id -> "`#{guide_cell(record.subject.story_path)}||#{guide_cell(id)}`"
            end

          regressions =
            record.preserved_regressions
            |> Enum.map(&"`#{guide_cell(&1.test_ref)}`")
            |> Enum.join("<br>")

          survivors =
            [record.survivor | Map.get(record, :additional_survivors, [])]
            |> Enum.map(fn survivor ->
              key =
                case Map.get(survivor, :variation_id) do
                  nil -> survivor.key
                  id -> "#{survivor.key}||#{id}"
                end

              "`#{guide_cell(key)}`"
            end)
            |> Enum.join("<br>")

          "| #{record.id} | #{subject} | #{record.disposition} | #{guide_cell(Map.get(record, :reason_class) || Map.get(record, :classification))} | #{record.reachability.state} (#{guide_cell(record.reachability.owner)}) | #{survivors} | #{regressions} | #{guide_cell(record.reason)} |"
        end)

      amendment_rows =
        Enum.map(curation_amendments(), fn amendment ->
          "- **#{amendment.id}** (#{Enum.join(amendment.decisions, ", ")}): #{amendment.amended} Owner acknowledgement: #{amendment.owner_ack.status}, #{amendment.owner_ack.date}."
        end)

      [
        "## Curation ledger",
        "",
        "Generated from `SubscriptionManifest.curation_ledger/0` into `#{@curation_guide_path}` and verified by `scripts/ci/verify_phase254_curation.mjs`. A story is retired or merged only with mechanical evidence (fact and expected-block equality, a replacing owner, or a failing fixture invariant), a surviving subject that still renders, and a preserved regression that runs in a required lane. Grep absence and screenshot similarity are never evidence.",
        "",
        "Frozen baseline at `#{baseline.source_commit}`: #{baseline.entries} canonical and compatibility entries (compatibility ids #{Enum.map_join(baseline.compatibility_ids, ", ", &"`#{&1}`")}), #{length(baseline.subjects)} enumerated subjects, #{baseline.registry.family_count} registry families, #{baseline.registry.entry_count} registry entries and #{baseline.registry.specimen_count} specimens. The kitchen at `/dev/components` is untouched (`kitchen_impact: none`).",
        "",
        "| Record | Subject | Disposition | Reason class or classification | Reachability | Survivor | Preserved regressions | Reason |",
        "| --- | --- | --- | --- | --- | --- | --- | --- |",
        record_rows,
        "",
        "### Amendments",
        "",
        amendment_rows,
        ""
      ]
    end

    defp phase253_guide_source_digests do
      root = repository_root()

      @phase253_guide_source_paths
      |> Enum.sort()
      |> Map.new(fn relative_path ->
        path = Path.join(root, relative_path)

        unless File.regular?(path) do
          raise ArgumentError, "Phase 253 coverage guide source file is missing: #{relative_path}"
        end

        digest = :crypto.hash(:sha256, File.read!(path)) |> Base.encode16(case: :lower)
        {relative_path, digest}
      end)
    end

    defp guide_route(route), do: "[`#{guide_cell(route)}`](#{route})"

    defp flatten_variations!(variations, path) when is_list(variations) do
      flattened =
        Enum.flat_map(variations, fn
          %Variation{id: id} = variation ->
            validate_id!(id, "variation", path)
            [{nil, variation}]

          %VariationGroup{id: group_id, variations: grouped} ->
            validate_id!(group_id, "variation group", path)

            if not is_list(grouped) or grouped == [] do
              raise ArgumentError, "variation group #{group_id} in #{path} contains no variations"
            end

            Enum.map(grouped, fn
              %Variation{id: id} = variation ->
                validate_id!(id, "grouped variation", path)
                {group_id, variation}

              other ->
                raise ArgumentError,
                      "variation group #{group_id} in #{path} contains a non-Variation: #{inspect(other)}"
            end)

          other ->
            raise ArgumentError,
                  "subscription story #{path} contains an unsupported declaration: #{inspect(other)}"
        end)

      if flattened == [] do
        raise ArgumentError, "subscription story #{path} contains zero variations"
      end

      flattened
    end

    defp flatten_variations!(_variations, path),
      do: raise(ArgumentError, "subscription story #{path} variations must be a list")

    defp entry!(path, group_id, %Variation{id: variation_id, attributes: attributes}, root_path) do
      validate_id!(variation_id, "variation", path)
      if group_id, do: validate_id!(group_id, "variation group", path)

      unless is_map(attributes) do
        raise ArgumentError,
              "subscription variation #{inspect(variation_id)} in #{path} is missing attribution"
      end

      scenario = Map.get(attributes, :scenario)

      unless is_atom(scenario) and not is_nil(scenario) do
        raise ArgumentError,
              "subscription variation #{inspect(variation_id)} in #{path} is missing a scenario ID"
      end

      metadata = SubscriptionScenarios.attributes(scenario)

      unless attributes == metadata do
        raise ArgumentError,
              "subscription variation #{inspect(variation_id)} in #{path} has missing or unknown attribution"
      end

      facts = SubscriptionScenarios.validate!(attributes)
      route_variation_id = group_id || variation_id
      key = key(path, group_id, variation_id)

      {curation_record, curation_classification} =
        reclassification_for(path, to_string(variation_id))

      %{
        key: key,
        story_path: path,
        group_id: if(group_id, do: to_string(group_id)),
        variation_id: to_string(variation_id),
        route_variation_id: to_string(route_variation_id),
        url:
          NavigationHelpers.path_to_story(root_path, path, %{variation_id: route_variation_id}),
        actor: Map.fetch!(metadata, :actor),
        job: Map.fetch!(metadata, :job),
        input_source: Map.fetch!(metadata, :input_source),
        production_renderer: Map.fetch!(metadata, :production_renderer),
        composition_tier: "component",
        proof_lane: Map.fetch!(metadata, :proof_lane),
        depends_on: @detail_depends_on,
        scenario_id: Atom.to_string(scenario),
        curation_record: curation_record,
        curation_classification: curation_classification,
        expected: expected_facts(facts, metadata)
      }
    end

    defp expected_facts(facts, metadata) do
      %{
        identity: %{
          actor: metadata.actor,
          owner_slug: facts.owner.slug,
          customer_id: facts.customer.id,
          customer_processor_id: facts.customer.processor_id,
          customer_name: facts.customer.name,
          subscription_id: facts.subscription.id,
          subscription_processor_id: facts.subscription.processor_id
        },
        lifecycle: %{
          status: Atom.to_string(facts.subscription.status),
          cancel_at_period_end: facts.subscription.cancel_at_period_end,
          current_period_start: datetime(facts.subscription.current_period_start),
          current_period_end: datetime(facts.subscription.current_period_end)
        },
        facts: %{
          amount_minor: facts.billing.amount_minor,
          currency: Atom.to_string(facts.billing.currency),
          price_ids: Enum.map(facts.subscription.items, & &1.price_id),
          quantities: Enum.map(facts.subscription.items, & &1.quantity)
        },
        actions: %{
          owner: metadata.production_renderer,
          proof: "rendered by production eligibility; no action dispatch claim"
        }
      }
    end

    defp datetime(nil), do: nil
    defp datetime(%DateTime{} = value), do: DateTime.to_iso8601(value)

    defp key(path, group_id, variation_id) do
      Enum.join([path, group_id || "", variation_id], "|")
    end

    defp validate_id!(id, kind, path) do
      if is_atom(id) and not is_nil(id) and Atom.to_string(id) != "" do
        id
      else
        raise ArgumentError,
              "#{kind} ID must be a non-empty atom in #{path}, got: #{inspect(id)}"
      end
    end

    defp validate_story_path!(path) do
      if not String.starts_with?(path, "/") or path == "/" do
        raise ArgumentError,
              "subscription story path must be an absolute Storybook path, got: #{inspect(path)}"
      end
    end

    defp validate_story_module!(story) do
      unless Code.ensure_loaded?(story) and function_exported?(story, :variations, 0) do
        raise ArgumentError,
              "compiled subscription story does not export variations/0: #{inspect(story)}"
      end
    end

    defp repository_root do
      Path.expand("../../../", __DIR__)
    end

    defp caller_row!(root, label, owner, path, marker, tier, state, opts) do
      evidence = source_evidence!(root, path, marker)
      options = Map.new(opts)

      route_evidence = Map.get(options, :route_evidence)

      row = %{
        label: label,
        owner: owner,
        path: path,
        tier: tier,
        state: state,
        surface:
          Map.get(
            options,
            :surface,
            if(String.starts_with?(path, "accrue_portal/"), do: "portal", else: "admin")
          ),
        actor:
          Map.get(
            options,
            :actor,
            route_actor(
              if(String.starts_with?(path, "accrue_portal/"), do: "portal", else: "admin")
            )
          ),
        job: Map.get(options, :job, label),
        evidence: evidence,
        reason: Map.get(options, :reason),
        contract: Map.get(options, :contract),
        registry_proof_id: Map.get(options, :registry_proof_id),
        registry_components: Map.get(options, :registry_components),
        story_path: Map.get(options, :story_path),
        manifest_keys: Map.get(options, :manifest_keys, []),
        manifest_urls: Map.get(options, :manifest_urls, []),
        route_path: Map.get(options, :route_path),
        route_evidence: route_evidence,
        covering_keys: Map.get(options, :covering_keys, Map.get(options, :manifest_keys, [])),
        uncovered_states:
          Map.get(
            options,
            :uncovered_states,
            if(state in ["uncovered", "gated"], do: [label], else: [])
          ),
        entry_trigger:
          Map.get(
            options,
            :entry_trigger,
            if(state == "gated",
              do: "Coverage is gated pending its entry condition.",
              else: "Select the mapped route or Storybook case."
            )
          ),
        review_trigger:
          Map.get(
            options,
            :review_trigger,
            "The route, production owner, or coverage contract changes."
          ),
        classification: Map.get(options, :classification)
      }

      Map.merge(row, Map.get(options, :extra, %{}))
    end

    defp source_evidence!(root, relative_path, marker) do
      source_path = Path.join(root, relative_path)

      unless File.regular?(source_path) do
        raise ArgumentError, "production caller source is missing: #{relative_path}"
      end

      source_path
      |> File.read!()
      |> String.split("\n")
      |> Enum.with_index(1)
      |> Enum.find_value(fn {line, line_number} ->
        if String.contains?(line, marker) do
          "#{relative_path}:#{line_number}: #{String.trim(line)}"
        end
      end)
      |> case do
        nil ->
          raise ArgumentError,
                "production caller evidence is missing from #{relative_path}: #{marker}"

        evidence ->
          evidence
      end
    end

    defp normalize_caller_row!(row) when is_map(row) do
      fields = [
        :label,
        :owner,
        :path,
        :tier,
        :state,
        :evidence,
        :surface,
        :actor,
        :job,
        :entry_trigger,
        :review_trigger
      ]

      Enum.each(fields, fn field ->
        value = Map.get(row, field)

        unless is_binary(value) and String.trim(value) != "" do
          raise ArgumentError, "production caller row is missing #{field}"
        end
      end)

      unless row.state in ["reachable", "uncovered", "not_applicable", "gated"] do
        raise ArgumentError, "production caller row has unsupported state: #{inspect(row.state)}"
      end

      if row.state != "reachable" and not non_empty_string?(Map.get(row, :reason)) do
        raise ArgumentError, "#{row.state} production caller row is missing a reason"
      end

      manifest_keys = Map.get(row, :manifest_keys, [])

      unless is_list(manifest_keys) and Enum.all?(manifest_keys, &non_empty_string?/1) do
        raise ArgumentError, "production caller row has invalid manifest keys"
      end

      covering_keys = Map.get(row, :covering_keys, manifest_keys)
      uncovered_states = Map.get(row, :uncovered_states, [])

      unless is_list(covering_keys) and Enum.all?(covering_keys, &non_empty_string?/1) do
        raise ArgumentError, "production caller row has invalid covering keys"
      end

      unless is_list(uncovered_states) and Enum.all?(uncovered_states, &non_empty_string?/1) do
        raise ArgumentError, "production caller row has invalid uncovered states"
      end

      identity = [row.owner, row.path, row.tier, row.state, row.label]
      key = Enum.map_join(identity, "|", &URI.encode/1)

      row
      |> Map.put(:key, key)
      |> Map.put(:manifest_keys, Enum.sort(Enum.uniq(manifest_keys)))
      |> Map.put(:covering_keys, Enum.sort(Enum.uniq(covering_keys)))
      |> Map.put(:uncovered_states, Enum.sort(Enum.uniq(uncovered_states)))
    end

    defp normalize_caller_row!(_row),
      do: raise(ArgumentError, "production caller row must be a map")

    defp non_empty_string?(value), do: is_binary(value) and String.trim(value) != ""

    defp guide_row(row) do
      links =
        (Map.get(row, :manifest_urls, []) ++
           Enum.map(Map.get(row, :manifest_keys, []), &"manifest key `#{&1}`") ++
           List.wrap(Map.get(row, :route_path)))
        |> Enum.reject(&is_nil/1)
        |> Enum.join("<br>")

      source_evidence =
        [Map.get(row, :evidence), Map.get(row, :route_evidence)]
        |> Enum.reject(&is_nil/1)
        |> Enum.join("<br>")

      contract_or_reason =
        Map.get(row, :reason) || Map.get(row, :contract) || Map.get(row, :classification) || "—"

      covering_keys = Enum.join(row.covering_keys, "<br>")
      uncovered_states = Enum.join(row.uncovered_states, "<br>")

      "| #{guide_cell(row.surface)} | #{guide_cell(row.actor)} | #{guide_cell(row.job)} | #{guide_cell(row.state)} | #{guide_cell(row.tier)} | #{guide_cell(row.label)} | #{guide_cell(row.owner)} | #{guide_cell(covering_keys)} | #{guide_cell(uncovered_states)} | #{guide_cell(row.entry_trigger)} | #{guide_cell(row.review_trigger)} | `#{guide_cell(source_evidence)}` | #{guide_cell(links)} | #{guide_cell(contract_or_reason)} |"
    end

    defp guide_cell(nil), do: "—"
    defp guide_cell(value), do: value |> to_string() |> String.replace("|", "\\|")
  end
end
