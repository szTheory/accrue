Code.require_file(Path.expand("../../../../dev_support/phase252_tap_formatter.ex", __DIR__))

if System.get_env("PHASE252_TAP_REPORT") == "1" do
  ExUnit.start(formatters: [Accrue.Test.Phase252TapFormatter])
else
  ExUnit.start()
end

{:ok, _localize_apps} = Application.ensure_all_started(:localize)

defmodule AccrueAdmin.SubscriptionCompositionManifestFixture.Duplicate do
  alias PhoenixStorybook.Stories.Variation

  def variations do
    [
      %Variation{id: :one_row, attributes: %{scenario: :launch}},
      %Variation{id: :one_row, attributes: %{scenario: :launch}}
    ]
  end
end

defmodule AccrueAdmin.SubscriptionCompositionManifestFixture.Missing do
  alias PhoenixStorybook.Stories.Variation

  def variations, do: [%Variation{id: :other, attributes: %{scenario: :launch}}]
end

defmodule AccrueAdmin.SubscriptionPageManifestFixture.Duplicate do
  alias AccrueAdmin.Storybook.SubscriptionPageScenarios
  alias PhoenixStorybook.Stories.Variation

  def variations do
    attributes = SubscriptionPageScenarios.attributes(:active, :canonical)
    variation = %Variation{id: :active, attributes: attributes}
    [variation, variation]
  end

  def render(assigns), do: assigns
  def navigation, do: [{:active, "Active"}]
end

defmodule AccrueAdmin.SubscriptionPageManifestFixture.Missing do
  alias AccrueAdmin.Storybook.SubscriptionPageScenarios
  alias PhoenixStorybook.Stories.Variation

  def variations do
    [
      %Variation{
        id: :active,
        attributes: SubscriptionPageScenarios.attributes(:active, :canonical)
      }
    ]
  end

  def render(assigns), do: assigns
  def navigation, do: [{:active, "Active"}]
end

defmodule AccrueAdmin.SubscriptionPageManifestFixture.Malformed do
  alias PhoenixStorybook.Stories.Variation

  def variations, do: [%Variation{id: :active, attributes: %{scenario: :active}}]
  def render(assigns), do: assigns
  def navigation, do: [{:active, "Active"}]
end

defmodule AccrueAdmin.SubscriptionPageManifestFixture.Empty do
  def variations, do: []
  def render(assigns), do: assigns
  def navigation, do: []
end

defmodule AccrueAdmin.SubscriptionCompositionsManifestBootTest do
  use ExUnit.Case, async: false

  test "compiled collection composition manifest is available" do
    assert Code.ensure_loaded?(AccrueAdmin.Storybook.SubscriptionCompositionsManifest),
           "the compiled collection composition manifest is unavailable"
  end
end

if Code.ensure_loaded?(AccrueAdmin.Storybook.SubscriptionCompositionsManifest) do
  defmodule AccrueAdmin.SubscriptionCompositionsManifestTest do
    use ExUnit.Case, async: false

    alias AccrueAdmin.Dev.Storybook
    alias AccrueAdmin.Storybook.SubscriptionCompositionsManifest, as: Manifest
    alias PhoenixStorybook.{NavigationHelpers, StoryEntry}

    @storybook_root "/dev/storybook"
    @story_path "/groups/subscriptions_collection"
    @page_story_path "/pages/subscription"
    @manifest_path Path.expand("../../../tmp/phase253/manifest.json", __DIR__)

    test "compiled one_row identity resolves to the mounted collection story and current transport" do
      assert Process.whereis(AccrueAdmin.TestRepo) == nil

      assert [%StoryEntry{path: @story_path}] =
               Enum.filter(Storybook.leaves(), &(&1.path == @story_path))

      assert [entry] = Manifest.entries()
      assert entry.story_path == @story_path
      assert entry.group_id == nil
      assert entry.variation_id == "one_row"
      assert entry.route_variation_id == "one_row"

      assert entry.url ==
               NavigationHelpers.path_to_story(
                 @storybook_root,
                 "groups/subscriptions_collection",
                 %{
                   variation_id: "one_row"
                 }
               )

      assert entry.direct_path == "/billing" <> entry.url
      assert entry.transport_kind == "live_component"

      assert entry.production_renderer ==
               "AccrueAdmin.Live.SubscriptionsLive.subscriptions_collection/1"

      assert entry.query_module == "AccrueAdmin.Storybook.SubscriptionCollectionQuery"
      assert entry.fact_source == "CadenceSubscriptionFacts.fetch!(:launch)"
      assert entry.proof_lane == "presentation-only"
      assert entry.expected.subscription_id == "c134aee0-b71a-44f5-a030-f6146577dba5"
      assert entry.expected.processor_id == "sub_1R7tL8qK4mN2pV6xC9hD"
      assert entry.expected.customer_name == "Northstar Research"
      assert entry.expected.status == "active"
      assert entry.expected.plan_price_id == "price_1R5vK8mT6nP2xQ4cL9hB"
      assert entry.expected.amount_state == "unavailable"
      assert Manifest.route_matches?(entry, entry.url)

      wrong_route =
        NavigationHelpers.path_to_story(@storybook_root, "groups/subscriptions_collection", %{
          variation_id: "not_declared"
        })

      refute Manifest.route_matches?(entry, wrong_route)
    end

    test "compiled collection inventory exposes every direct variation for responsive evidence" do
      assert function_exported?(Manifest, :collection_variation_entries, 0),
             "responsive evidence must discover all collection states from the compiled Storybook tree"

      entries = Manifest.collection_variation_entries()

      assert Enum.map(entries, & &1.variation_id) == [
               "filtered_empty",
               "incomplete_projection",
               "loading",
               "multiple_rows",
               "new_host_empty",
               "one_row",
               "page_boundary",
               "partial_cursor_error",
               "queue_empty",
               "unavailable"
             ]

      assert Enum.all?(entries, fn entry ->
               entry.story_path == @story_path and entry.group_id == nil and
                 entry.variation_id == entry.collection_state and
                 entry.scenario_id == "launch" and entry.transport_kind == "live_component" and
                 entry.production_renderer ==
                   "AccrueAdmin.Live.SubscriptionsLive.subscriptions_collection/1" and
                 entry.proof_lane == "presentation-only" and
                 entry.direct_path ==
                   "/billing/dev/storybook/groups/subscriptions_collection?variation_id=#{entry.variation_id}" and
                 entry.iframe_path ==
                   "/billing/dev/storybook/iframe/groups/subscriptions_collection?variation_id=#{entry.variation_id}"
             end)
    end

    test "compiled whole-page story declares every direct production-rendered variation" do
      assert Process.whereis(AccrueAdmin.TestRepo) == nil

      assert [%StoryEntry{path: @page_story_path}] =
               Enum.filter(Storybook.leaves(), &(&1.path == @page_story_path))

      entries = Manifest.page_entries()

      assert Enum.map(entries, & &1.variation_id) == [
               "active",
               "awaiting_step_up",
               "dispatching",
               "incomplete_evidence",
               "result_confirmed",
               "result_failed",
               "result_pending",
               "result_unconfirmed",
               "review_cancel_now",
               "scheduled_cancellation"
             ]

      assert Enum.all?(entries, fn entry ->
               entry.story_path == @page_story_path and entry.group_id == nil and
                 entry.transport_kind == "page_story" and
                 entry.route_parameter == "tab" and
                 entry.production_renderer ==
                   "AccrueAdmin.Live.SubscriptionLive.subscription_page/1" and
                 entry.proof_lane == "presentation-only" and
                 entry.direct_path ==
                   "/billing/dev/storybook/pages/subscription?tab=#{entry.variation_id}"
             end)

      active = Enum.find(entries, &(&1.variation_id == "active"))
      assert active.fact_source == "CadenceSubscriptionFacts.fetch!(:active)"
      assert active.expected.amount_state == "unavailable"
      assert Manifest.route_matches?(active, active.url)

      wrong_route =
        NavigationHelpers.path_to_story(@storybook_root, "pages/subscription", %{
          tab: "not_declared"
        })

      refute Manifest.route_matches?(active, wrong_route)

      legacy_variation_route =
        NavigationHelpers.path_to_story(@storybook_root, "pages/subscription", %{
          variation_id: "active"
        })

      refute Manifest.route_matches?(active, legacy_variation_route)
    end

    test "manifest write verifies current source digests and keeps task 1 transport provenance" do
      :ok = Manifest.write!(@manifest_path)
      assert :ok = Manifest.verify!(@manifest_path)

      manifest = @manifest_path |> File.read!() |> Jason.decode!()
      assert manifest["human_judgment"] == false
      assert length(manifest["collection_variations"]) == 10
      assert manifest["transport"]["transport_kind"] == "live_component"
      assert length(manifest["page_entries"]) == 10
      assert Enum.any?(manifest["page_entries"], &(&1["variation_id"] == "result_pending"))

      assert Enum.all?(manifest["collection_variations"], fn entry ->
               is_map(entry["expected"]) and
                 Enum.sort(Map.keys(entry["expected"])) ==
                   ~w(amount_state customer_email customer_name owner_slug plan_price_id plan_quantity processor_id status subscription_id) and
                 entry["expected"]["subscription_id"] == "c134aee0-b71a-44f5-a030-f6146577dba5" and
                 entry["expected"]["amount_state"] == "unavailable"
             end)

      assert Map.has_key?(
               manifest["source_digests"],
               "accrue_admin/lib/accrue_admin/queries/subscriptions.ex"
             )

      assert Map.has_key?(
               manifest["source_digests"],
               "accrue_admin/storybook/_support/subscription_page_scenarios.ex"
             )

      assert Map.has_key?(manifest["source_digests"], "storybook/pages/subscription.story.exs")

      assert Map.has_key?(
               manifest["source_digests"],
               "accrue_admin/lib/accrue_admin/live/subscription_live.ex"
             )

      assert manifest["transport"]["direct_path"] ==
               "/billing" <>
                 NavigationHelpers.path_to_story(
                   "#{@storybook_root}/iframe",
                   "groups/subscriptions_collection",
                   %{variation_id: "one_row"}
                 )

      [{source_path, _digest} | _] = Enum.sort(manifest["source_digests"])

      stale_digests =
        Map.put(manifest["source_digests"], source_path, String.duplicate("0", 64))

      File.write!(
        @manifest_path,
        Jason.encode!(Map.put(manifest, "source_digests", stale_digests))
      )

      assert_raise ArgumentError, ~r/source digest/i, fn ->
        Manifest.verify!(@manifest_path)
      end

      :ok = Manifest.write!(@manifest_path)
      assert :ok = Manifest.verify!(@manifest_path)
    end

    @page_only_sources [
      "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
      "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
      "storybook/pages/subscription.story.exs"
    ]
    @collection_only_sources [
      "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
      "accrue_admin/storybook/_support/subscription_collection.ex",
      "storybook/groups/subscriptions_collection.story.exs"
    ]
    @shared_sources [
      "accrue_admin/lib/accrue_admin/dev/storybook.ex",
      "accrue_admin/lib/accrue_admin/queries/subscriptions.ex",
      "accrue_admin/lib/accrue_admin/router.ex",
      "accrue_admin/storybook/_support/subscription_compositions_manifest.ex",
      "dev_support/ui_scenarios/cadence_subscriptions.exs"
    ]

    test "every entry has a sorted non-empty depends_on subset of source_digests, split by tier" do
      digests = Manifest.source_digests()
      collection = Manifest.entries() ++ Manifest.collection_variation_entries()
      pages = Manifest.page_entries()
      assert length(collection) == 11 and length(pages) == 10

      for entry <- collection ++ pages do
        assert is_list(entry.depends_on) and entry.depends_on != [],
               "#{entry.story_path} #{entry.variation_id}"

        assert entry.depends_on == Enum.sort(Enum.uniq(entry.depends_on))
        assert Enum.all?(entry.depends_on, &Map.has_key?(digests, &1))
        for shared <- @shared_sources, do: assert(shared in entry.depends_on, shared)
      end

      for entry <- collection do
        for only <- @collection_only_sources, do: assert(only in entry.depends_on, only)
        for page_only <- @page_only_sources, do: refute(page_only in entry.depends_on, page_only)
      end

      for entry <- pages do
        for only <- @page_only_sources, do: assert(only in entry.depends_on, only)

        for collection_only <- @collection_only_sources,
            do: refute(collection_only in entry.depends_on, collection_only)
      end

      assert Manifest.validate_depends_on!(collection ++ pages, digests) == :ok
    end

    test "a depends_on path outside source_digests fails the validator and verify!/1" do
      digests = Manifest.source_digests()
      [first | rest] = Manifest.page_entries()
      outside = %{first | depends_on: Enum.sort(["accrue/lib/accrue.ex" | first.depends_on])}

      assert_raise ArgumentError, ~r/depends_on.*outside source_digests/i, fn ->
        Manifest.validate_depends_on!([outside | rest], digests)
      end

      assert_raise ArgumentError, ~r/depends_on/i, fn ->
        Manifest.validate_depends_on!([%{first | depends_on: []} | rest], digests)
      end

      :ok = Manifest.write!(@manifest_path)
      manifest = @manifest_path |> File.read!() |> Jason.decode!()

      for section <- ["entries", "collection_variations", "page_entries"] do
        [entry | remaining] = manifest[section]

        tampered =
          Map.put(entry, "depends_on", Enum.sort(["accrue/lib/accrue.ex" | entry["depends_on"]]))

        File.write!(
          @manifest_path,
          Jason.encode!(Map.put(manifest, section, [tampered | remaining]))
        )

        assert_raise ArgumentError, ~r/depends_on.*outside source_digests/i, fn ->
          Manifest.verify!(@manifest_path)
        end
      end

      :ok = Manifest.write!(@manifest_path)
      assert :ok = Manifest.verify!(@manifest_path)
    end

    test "duplicate identity, missing one_row, and empty declarations fail closed" do
      assert_raise ArgumentError, ~r/duplicate collection path\/group\/variation identity/i, fn ->
        Manifest.entries_for(
          [{@story_path, AccrueAdmin.SubscriptionCompositionManifestFixture.Duplicate}],
          @storybook_root
        )
      end

      assert_raise ArgumentError, ~r/missing the unique one_row/i, fn ->
        Manifest.entries_for(
          [{@story_path, AccrueAdmin.SubscriptionCompositionManifestFixture.Missing}],
          @storybook_root
        )
      end

      assert_raise ArgumentError, ~r/zero variations/i, fn ->
        Manifest.entries_for([], @storybook_root)
      end
    end

    test "whole-page manifest rejects malformed, missing, duplicate, and omitted variations" do
      assert_raise ArgumentError, ~r/duplicate whole-page path\/variation identity/i, fn ->
        Manifest.page_entries_for(
          [{@page_story_path, AccrueAdmin.SubscriptionPageManifestFixture.Duplicate}],
          @storybook_root
        )
      end

      assert_raise ArgumentError, ~r/variation set is incomplete/i, fn ->
        Manifest.page_entries_for(
          [{@page_story_path, AccrueAdmin.SubscriptionPageManifestFixture.Missing}],
          @storybook_root
        )
      end

      assert_raise ArgumentError, ~r/malformed or incomplete attribution/i, fn ->
        Manifest.page_entries_for(
          [{@page_story_path, AccrueAdmin.SubscriptionPageManifestFixture.Malformed}],
          @storybook_root
        )
      end

      assert_raise ArgumentError, ~r/zero variations/i, fn ->
        Manifest.page_entries_for(
          [{@page_story_path, AccrueAdmin.SubscriptionPageManifestFixture.Empty}],
          @storybook_root
        )
      end

      assert_raise ArgumentError, ~r/missing \/pages\/subscription/i, fn ->
        Manifest.page_entries_for([], @storybook_root)
      end
    end
  end
end
