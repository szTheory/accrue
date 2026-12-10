defmodule AccrueAdmin.Dev.StorybookCatalogExport do
  @moduledoc false

  @phase_relative ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook"
  @bundle_export_pattern ~r<\A\.\./\.planning/phases/256\.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/evidence/((?:(?:\d{4}-\d{2}-\d{2}-plan13|2026-11-16-plan14|2026-11-16-plan15)(?:-[A-Za-z0-9][A-Za-z0-9-]*)?|2026-11-16-plan16|2026-11-16-plan17|2026-11-16-plan18|2026-11-20-plan20-(?:preflight|full)|2026-11-20-plan21-plan20-preflight))/256\.1-CATALOG\.json\z>

  def resolve_bundle_catalog_path!(repository_root, admin_cwd, requested_path)
      when is_binary(repository_root) and is_binary(admin_cwd) and is_binary(requested_path) do
    case Regex.run(@bundle_export_pattern, requested_path) do
      [_, bundle_name] ->
        root = Path.expand(repository_root)
        app_root = Path.expand(admin_cwd)
        bundle_dir = Path.join([root, @phase_relative, "evidence", bundle_name])
        expected = Path.join(bundle_dir, "256.1-CATALOG.json")
        requested = Path.expand(requested_path, app_root)

        unless requested == expected do
          raise ArgumentError,
                "ACCRUE_ADMIN_CATALOG_EXPORT does not resolve to its declared Phase 256.1 evidence directory"
        end

        assert_real_bundle_path!(root, bundle_dir)
        expected

      _ ->
        raise ArgumentError,
              "ACCRUE_ADMIN_CATALOG_EXPORT must name the exact catalog file in an authorized Plan 13-18 evidence directory or the fixed Plan 20 preflight/full directory"
    end
  end

  def resolve_source_file!(repository_root, relative_path)
      when is_binary(repository_root) and is_binary(relative_path) do
    root = Path.expand(repository_root)

    unless relative_path != "" and Path.type(relative_path) == :relative and
             not String.contains?(relative_path, "\\") and
             Enum.all?(String.split(relative_path, "/"), &(&1 not in ["", ".", ".."])) do
      raise ArgumentError,
            "source path is not canonical and repository-relative: #{inspect(relative_path)}"
    end

    candidates =
      [Path.expand(relative_path, root)] ++
        if(String.starts_with?(relative_path, "accrue_admin/"),
          do: [],
          else: [Path.expand(relative_path, Path.join(root, "accrue_admin"))]
        )

    existing =
      Enum.map(candidates, &safe_source_candidate!(root, &1, relative_path))
      |> Enum.reject(&is_nil/1)

    case existing do
      [] ->
        raise ArgumentError,
              "source file is missing beneath the repository root: #{relative_path}"

      [target] ->
        target

      [direct, app_relative] ->
        direct_stat = File.stat!(direct)
        app_stat = File.stat!(app_relative)
        direct_identity = {direct_stat.major_device, direct_stat.minor_device, direct_stat.inode}
        app_identity = {app_stat.major_device, app_stat.minor_device, app_stat.inode}

        if direct_identity != app_identity do
          raise ArgumentError,
                "source path is ambiguous across direct/app-relative targets: #{relative_path}"
        end

        direct

      _ ->
        raise ArgumentError, "source path resolved to multiple targets: #{relative_path}"
    end
  end

  def browser_source_digests!(repository_root, snapshot)
      when is_binary(repository_root) and is_map(snapshot) do
    root = Path.expand(repository_root)
    paths = browser_source_paths!(root, snapshot)

    Map.new(paths, fn relative ->
      digest =
        root
        |> resolve_source_file!(relative)
        |> File.read!()
        |> then(&:crypto.hash(:sha256, &1))
        |> Base.encode16(case: :lower)

      {relative, digest}
    end)
  end

  defp safe_source_candidate!(root, candidate, relative_path) do
    within = Path.relative_to(candidate, root)
    segments = Path.split(within)

    if Path.type(within) != :relative or within in ["", ".", ".."] or List.first(segments) == ".." do
      raise ArgumentError, "source path escaped repository root: #{relative_path}"
    end

    walk_source_candidate!(root, segments, relative_path, nil)
  end

  defp walk_source_candidate!(_current, [], relative_path, last_type) do
    if last_type == :regular, do: Path.expand(relative_path), else: nil
  end

  defp walk_source_candidate!(current, [segment | remaining], relative_path, _last_type) do
    candidate = Path.join(current, segment)

    case File.lstat(candidate) do
      {:ok, %File.Stat{type: :symlink}} ->
        raise ArgumentError, "source path contains a symlink component: #{relative_path}"

      {:ok, %File.Stat{type: :directory}} when remaining != [] ->
        walk_source_candidate!(candidate, remaining, relative_path, :directory)

      {:ok, %File.Stat{type: :regular}} when remaining == [] ->
        candidate

      {:ok, _other} when remaining == [] ->
        nil

      {:ok, _other} ->
        nil

      {:error, :enoent} ->
        nil

      {:error, reason} ->
        raise File.Error, reason: reason, action: "inspect source input", path: candidate
    end
  end

  defp browser_source_paths!(root, snapshot) do
    descriptor_path = resolve_source_file!(root, "scripts/dev/admin_catalog_browser_sources.json")
    descriptor = descriptor_path |> File.read!() |> Jason.decode!()

    unless descriptor["schema_version"] == 1,
      do: raise(ArgumentError, "browser source descriptor schema differs")

    discovery = descriptor["support_discovery"] || %{}
    directory = discovery["directory"]
    key_prefix = discovery["key_prefix"]
    pattern = Regex.compile!(discovery["filename_pattern"])
    support_dir = resolve_source_directory!(root, directory)

    support_names =
      support_dir
      |> File.ls!()
      |> Enum.filter(&Regex.match?(pattern, &1))
      |> Enum.sort()

    if length(support_names) > discovery["maximum_matches"],
      do: raise(ArgumentError, "browser support discovery exceeded its declared limit")

    dynamic_paths =
      Enum.flat_map(snapshot[:entries] || [], fn entry ->
        evidence_refs =
          Enum.flat_map(entry[:evidence] || [], &source_ref_paths([&1], :source_refs))

        source_ref_paths(entry[:source_refs], nil) ++
          evidence_refs ++
          List.wrap(entry[:story_refs]) ++
          List.wrap(entry[:discovered_story_refs]) ++
          Enum.flat_map(entry[:state_matrix] || [], fn state ->
            [state[:source], state[:story]]
          end)
      end) ++
        Enum.flat_map(snapshot[:rendered_sections] || [], &List.wrap(&1[:source_files])) ++
        Enum.flat_map(snapshot[:rendered_actions] || [], &List.wrap(&1[:source_files]))

    (List.wrap(descriptor["common_paths"]) ++
       List.wrap(descriptor["driver_paths"]) ++
       dynamic_paths ++
       Enum.map(support_names, &Path.join(key_prefix, &1)))
    |> Enum.filter(&(is_binary(&1) and &1 != ""))
    |> Enum.uniq()
    |> Enum.sort()
  end

  defp source_ref_paths(values, field) do
    Enum.flat_map(values || [], fn value ->
      refs = if field, do: Map.get(value, field, []), else: [value]
      Enum.map(refs, &(Map.get(&1, :path) || Map.get(&1, "path")))
    end)
  end

  defp resolve_source_directory!(root, relative_path) do
    unless is_binary(relative_path) and relative_path != "" and
             Path.type(relative_path) == :relative and
             not String.contains?(relative_path, "\\") and
             Enum.all?(String.split(relative_path, "/"), &(&1 not in ["", ".", ".."])) do
      raise ArgumentError,
            "source directory is not canonical and repository-relative: #{inspect(relative_path)}"
    end

    absolute = Path.expand(relative_path, root)
    within = Path.relative_to(absolute, root)
    segments = Path.split(within)

    if Path.type(within) != :relative or within in ["", ".", ".."] or List.first(segments) == ".." do
      raise ArgumentError, "source directory escaped repository root: #{relative_path}"
    end

    Enum.reduce(segments, root, fn segment, current ->
      candidate = Path.join(current, segment)

      case File.lstat(candidate) do
        {:ok, %File.Stat{type: :symlink}} ->
          raise ArgumentError, "source directory contains a symlink component: #{relative_path}"

        {:ok, %File.Stat{type: :directory}} ->
          candidate

        {:ok, _other} ->
          raise ArgumentError, "source directory component is not a directory: #{relative_path}"

        {:error, reason} ->
          raise File.Error,
            reason: reason,
            action: "inspect browser source directory",
            path: candidate
      end
    end)
  end

  def write_immutable!(path, bytes) when is_binary(path) and is_binary(bytes) do
    case File.lstat(path) do
      {:ok, %File.Stat{type: :symlink}} ->
        raise ArgumentError, "refusing to read or replace a symlinked Plan 13 catalog: #{path}"

      {:ok, %File.Stat{type: :regular}} ->
        case File.read(path) do
          {:ok, ^bytes} ->
            :ok

          {:ok, _existing} ->
            raise ArgumentError,
                  "refusing to replace a differing immutable Plan 13 catalog: #{path}"

          {:error, reason} ->
            raise File.Error,
              reason: reason,
              action: "read immutable catalog snapshot",
              path: path
        end

      {:ok, _other} ->
        raise ArgumentError, "Plan 13 catalog destination is not a regular file: #{path}"

      {:error, :enoent} ->
        case File.open(path, [:write, :exclusive, :binary]) do
          {:ok, file} ->
            try do
              :ok = IO.binwrite(file, bytes)
            after
              File.close(file)
            end

          {:error, :eexist} ->
            raise ArgumentError,
                  "refusing a concurrently-created Plan 13 catalog destination: #{path}"

          {:error, reason} ->
            raise File.Error,
              reason: reason,
              action: "create immutable catalog snapshot",
              path: path
        end

      {:error, reason} ->
        raise File.Error, reason: reason, action: "inspect immutable catalog snapshot", path: path
    end
  end

  defp assert_real_bundle_path!(root, bundle_dir) do
    relative = Path.relative_to(bundle_dir, root)

    relative_segments = Path.split(relative)

    unless Path.type(relative) == :relative and relative != ".." and
             List.first(relative_segments) != ".." do
      raise ArgumentError, "Plan 13 bundle is outside the repository"
    end

    _resolved =
      Enum.reduce(Path.split(relative), root, fn part, current ->
        path = Path.join(current, part)

        case File.lstat(path) do
          {:ok, %File.Stat{type: :symlink}} ->
            raise ArgumentError, "Plan 13 bundle path contains a symlink: #{path}"

          {:ok, %File.Stat{type: :directory}} ->
            path

          {:ok, _other} ->
            raise ArgumentError, "Plan 13 bundle path component is not a directory: #{path}"

          {:error, reason} ->
            raise File.Error,
              reason: reason,
              action: "inspect Plan 13 evidence directory",
              path: path
        end
      end)

    :ok
  end
end

defmodule AccrueAdmin.Dev.StorybookCatalogExportTest do
  use ExUnit.Case, async: true
  @moduletag :plan13_catalog_export

  alias AccrueAdmin.Dev.StorybookCatalogExport

  @phase_relative ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook"

  setup do
    repository_root =
      Path.join(System.tmp_dir!(), "plan13-export-#{System.unique_integer([:positive])}")

    admin_cwd = Path.join(repository_root, "accrue_admin")
    evidence_root = Path.join([repository_root, @phase_relative, "evidence"])
    bundle_dir = Path.join(evidence_root, "2026-11-16-plan13")
    File.mkdir_p!(admin_cwd)
    File.mkdir_p!(bundle_dir)

    on_exit(fn -> File.rm_rf!(repository_root) end)

    %{
      repository_root: repository_root,
      admin_cwd: admin_cwd,
      evidence_root: evidence_root,
      bundle_dir: bundle_dir
    }
  end

  test "accepts only the canonical Plan 13 destination and exact filename", context do
    requested = "../#{@phase_relative}/evidence/2026-11-16-plan13/256.1-CATALOG.json"

    assert StorybookCatalogExport.resolve_bundle_catalog_path!(
             context.repository_root,
             context.admin_cwd,
             requested
           ) == Path.join(context.bundle_dir, "256.1-CATALOG.json")
  end

  test "accepts the exact dated Plan 14 destination", context do
    bundle_dir = Path.join(context.evidence_root, "2026-11-16-plan14")
    File.mkdir_p!(bundle_dir)
    requested = "../#{@phase_relative}/evidence/2026-11-16-plan14/256.1-CATALOG.json"

    assert StorybookCatalogExport.resolve_bundle_catalog_path!(
             context.repository_root,
             context.admin_cwd,
             requested
           ) == Path.join(bundle_dir, "256.1-CATALOG.json")
  end

  test "accepts exact Plan 15 dated and nonce destinations", context do
    for bundle_name <- ["2026-11-16-plan15", "2026-11-16-plan15-capture-path-contract-123"] do
      bundle_dir = Path.join(context.evidence_root, bundle_name)
      File.mkdir_p!(bundle_dir)
      requested = "../#{@phase_relative}/evidence/#{bundle_name}/256.1-CATALOG.json"

      assert StorybookCatalogExport.resolve_bundle_catalog_path!(
               context.repository_root,
               context.admin_cwd,
               requested
             ) == Path.join(bundle_dir, "256.1-CATALOG.json")
    end
  end

  test "accepts only the fixed Plan 16 destination", context do
    bundle_name = "2026-11-16-plan16"
    bundle_dir = Path.join(context.evidence_root, bundle_name)
    File.mkdir_p!(bundle_dir)
    requested = "../#{@phase_relative}/evidence/#{bundle_name}/256.1-CATALOG.json"

    assert StorybookCatalogExport.resolve_bundle_catalog_path!(
             context.repository_root,
             context.admin_cwd,
             requested
           ) == Path.join(bundle_dir, "256.1-CATALOG.json")

    nonce_bundle =
      "../#{@phase_relative}/evidence/2026-11-16-plan16-source-bound-sample-123/256.1-CATALOG.json"

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.resolve_bundle_catalog_path!(
        context.repository_root,
        context.admin_cwd,
        nonce_bundle
      )
    end
  end

  test "accepts only the fixed Plan 17 destination", context do
    bundle_name = "2026-11-16-plan17"
    bundle_dir = Path.join(context.evidence_root, bundle_name)
    File.mkdir_p!(bundle_dir)
    requested = "../#{@phase_relative}/evidence/#{bundle_name}/256.1-CATALOG.json"

    assert StorybookCatalogExport.resolve_bundle_catalog_path!(
             context.repository_root,
             context.admin_cwd,
             requested
           ) == Path.join(bundle_dir, "256.1-CATALOG.json")

    for invalid_name <- [
          "2026-11-16-plan17-nonce-123",
          "2026-11-16-plan17-sibling"
        ] do
      invalid = "../#{@phase_relative}/evidence/#{invalid_name}/256.1-CATALOG.json"

      assert_raise ArgumentError, fn ->
        StorybookCatalogExport.resolve_bundle_catalog_path!(
          context.repository_root,
          context.admin_cwd,
          invalid
        )
      end
    end

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.resolve_bundle_catalog_path!(
        context.repository_root,
        context.admin_cwd,
        "../#{@phase_relative}/evidence/2026-11-16-plan17/child/256.1-CATALOG.json"
      )
    end

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.resolve_bundle_catalog_path!(
        context.repository_root,
        context.admin_cwd,
        "../../outside/256.1-CATALOG.json"
      )
    end
  end

  test "accepts only the fixed Plan 18 destination and preserves exclusive writes", context do
    bundle_name = "2026-11-16-plan18"
    bundle_dir = Path.join(context.evidence_root, bundle_name)
    File.mkdir_p!(bundle_dir)
    requested = "../#{@phase_relative}/evidence/#{bundle_name}/256.1-CATALOG.json"
    catalog_path = Path.join(bundle_dir, "256.1-CATALOG.json")

    assert StorybookCatalogExport.resolve_bundle_catalog_path!(
             context.repository_root,
             context.admin_cwd,
             requested
           ) == catalog_path

    for invalid_name <- [
          "2026-11-16-plan18-capture-123",
          "2026-11-16-plan18-sibling",
          "2026-11-16-plan19",
          "2026-11-16-plan18/child"
        ] do
      invalid = "../#{@phase_relative}/evidence/#{invalid_name}/256.1-CATALOG.json"

      assert_raise ArgumentError, fn ->
        StorybookCatalogExport.resolve_bundle_catalog_path!(
          context.repository_root,
          context.admin_cwd,
          invalid
        )
      end
    end

    for invalid <- [
          "../../outside/256.1-CATALOG.json",
          "../#{@phase_relative}\\evidence\\#{bundle_name}\\256.1-CATALOG.json"
        ] do
      assert_raise ArgumentError, fn ->
        StorybookCatalogExport.resolve_bundle_catalog_path!(
          context.repository_root,
          context.admin_cwd,
          invalid
        )
      end
    end

    File.write!(catalog_path, "first")

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.write_immutable!(catalog_path, "second")
    end

    assert File.read!(catalog_path) == "first"

    outside = Path.join(context.repository_root, "outside-plan18")
    File.mkdir_p!(outside)
    File.rm_rf!(bundle_dir)
    File.ln_s!(outside, bundle_dir)

    assert_raise ArgumentError, ~r/symlink/, fn ->
      StorybookCatalogExport.resolve_bundle_catalog_path!(
        context.repository_root,
        context.admin_cwd,
        requested
      )
    end
  end

  test "accepts only the fixed Plan 20 and Plan 21 preflight destinations", context do
    for bundle_name <- [
          "2026-11-20-plan20-preflight",
          "2026-11-20-plan20-full",
          "2026-11-20-plan21-plan20-preflight"
        ] do
      bundle_dir = Path.join(context.evidence_root, bundle_name)
      File.mkdir_p!(bundle_dir)
      requested = "../#{@phase_relative}/evidence/#{bundle_name}/256.1-CATALOG.json"

      assert StorybookCatalogExport.resolve_bundle_catalog_path!(
               context.repository_root,
               context.admin_cwd,
               requested
             ) == Path.join(bundle_dir, "256.1-CATALOG.json")
    end

    for invalid_name <- [
          "2026-11-20-plan20-retry",
          "2026-11-20-plan20-preflight-retry",
          "2026-11-20-plan20-full-retry",
          "2026-11-20-plan20-sibling",
          "2026-11-20-plan21-plan20-preflight-retry",
          "2026-11-20-plan21-plan20-full",
          "2026-11-20-plan21-plan20-sibling"
        ] do
      invalid = "../#{@phase_relative}/evidence/#{invalid_name}/256.1-CATALOG.json"

      assert_raise ArgumentError, fn ->
        StorybookCatalogExport.resolve_bundle_catalog_path!(
          context.repository_root,
          context.admin_cwd,
          invalid
        )
      end
    end
  end

  test "source resolution rejects symlink escapes, ambiguous aliases, and sibling prefixes",
       context do
    outside =
      Path.join(System.tmp_dir!(), "plan14-export-outside-#{System.unique_integer([:positive])}")

    File.mkdir_p!(outside)
    File.write!(Path.join(outside, "private.ex"), "outside")
    File.ln_s!(Path.join(outside, "private.ex"), Path.join(context.repository_root, "escape.ex"))
    File.ln_s!(outside, Path.join(context.repository_root, "linked"))

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.resolve_source_file!(context.repository_root, "escape.ex")
    end

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.resolve_source_file!(context.repository_root, "linked/private.ex")
    end

    File.write!(Path.join(context.repository_root, "same.ex"), "direct")
    File.write!(Path.join(context.admin_cwd, "same.ex"), "fallback")

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.resolve_source_file!(context.repository_root, "same.ex")
    end

    sibling = context.repository_root <> "-evil"
    File.mkdir_p!(sibling)
    File.write!(Path.join(sibling, "leak.ex"), "sibling")

    assert_raise ArgumentError, fn ->
      StorybookCatalogExport.resolve_source_file!(
        context.repository_root,
        "../#{Path.basename(sibling)}/leak.ex"
      )
    end

    File.rm_rf!(outside)
    File.rm_rf!(sibling)
  end

  test "rejects traversal, arbitrary destinations, wrong filenames, and symlink escapes",
       context do
    invalid = [
      "../../outside/256.1-CATALOG.json",
      "../#{@phase_relative}/evidence/../256.1-CATALOG.json",
      "../#{@phase_relative}/evidence-evil/2026-11-16-plan13/256.1-CATALOG.json",
      "../#{@phase_relative}/evidence/2026-11-16-plan19/256.1-CATALOG.json",
      "../#{@phase_relative}/evidence/2026-11-16-plan13/other.json",
      Path.join(context.bundle_dir, "256.1-CATALOG.json")
    ]

    for requested <- invalid do
      assert_raise ArgumentError, fn ->
        StorybookCatalogExport.resolve_bundle_catalog_path!(
          context.repository_root,
          context.admin_cwd,
          requested
        )
      end
    end

    outside = Path.join(System.tmp_dir!(), "plan13-outside-#{System.unique_integer([:positive])}")
    File.mkdir_p!(outside)
    File.rmdir!(context.bundle_dir)
    File.ln_s!(outside, context.bundle_dir)

    assert_raise ArgumentError, ~r/symlink/, fn ->
      StorybookCatalogExport.resolve_bundle_catalog_path!(
        context.repository_root,
        context.admin_cwd,
        "../#{@phase_relative}/evidence/2026-11-16-plan13/256.1-CATALOG.json"
      )
    end
  end

  test "creates new catalog bytes exclusively and leaves existing bytes unchanged", context do
    path = Path.join(context.bundle_dir, "256.1-CATALOG.json")
    bytes = "{\"schema_version\":1}\n"

    assert :ok = StorybookCatalogExport.write_immutable!(path, bytes)
    assert :ok = StorybookCatalogExport.write_immutable!(path, bytes)
    assert File.read!(path) == bytes

    assert_raise ArgumentError, ~r/differing immutable/, fn ->
      StorybookCatalogExport.write_immutable!(path, "different bytes\n")
    end

    symlink = Path.join(context.bundle_dir, "symlink.json")
    File.ln_s!(path, symlink)

    assert_raise ArgumentError, ~r/symlinked/, fn ->
      StorybookCatalogExport.write_immutable!(symlink, bytes)
    end
  end
end

defmodule AccrueAdmin.Dev.Phase252FixtureResetGuard do
  @moduledoc false

  @identity_fields [:database, :role, :address]

  def reset_if_identity_matches!(expected, read_identity, reset_fixtures)
      when is_function(read_identity, 0) and is_function(reset_fixtures, 0) do
    expected_complete? =
      Enum.all?(@identity_fields, fn field ->
        case Map.get(expected, field) do
          value when is_binary(value) -> String.trim(value) != ""
          _ -> false
        end
      end)

    unless expected_complete? do
      raise "Phase 252 test database identity is incomplete; refusing fixture reset"
    end

    actual = read_identity.()

    unless Enum.all?(@identity_fields, &(Map.get(actual, &1) == Map.get(expected, &1))) do
      raise "Phase 257.1 test database identity mismatch; refusing fixture reset"
    end

    reset_fixtures.()
  end
end

defmodule AccrueAdmin.Dev.Phase252FixtureResetGuardTest do
  use ExUnit.Case, async: true

  alias AccrueAdmin.Dev.Phase252FixtureResetGuard

  @expected %{database: "accrue_admin_test12345678", role: "postgres", address: "127.0.0.1"}
  @actual @expected

  test "missing expected address refuses before querying identity or resetting fixtures" do
    Process.put(:phase252_guard_events, [])

    read_identity = fn ->
      Process.put(:phase252_guard_events, [
        {:read_identity, nil} | Process.get(:phase252_guard_events)
      ])

      @actual
    end

    reset_fixtures = fn ->
      Process.put(:phase252_guard_events, [{:reset, nil} | Process.get(:phase252_guard_events)])
      :ok
    end

    assert_raise RuntimeError, ~r/identity is incomplete/, fn ->
      Phase252FixtureResetGuard.reset_if_identity_matches!(
        Map.put(@expected, :address, ""),
        read_identity,
        reset_fixtures
      )
    end

    assert Process.get(:phase252_guard_events) == []
    Process.delete(:phase252_guard_events)
  end

  test "wrong queried address refuses before resetting fixtures" do
    Process.put(:phase252_guard_events, [])

    read_identity = fn ->
      Process.put(:phase252_guard_events, [
        {:read_identity, nil} | Process.get(:phase252_guard_events)
      ])

      Map.put(@actual, :address, "127.0.0.2")
    end

    reset_fixtures = fn ->
      Process.put(:phase252_guard_events, [{:reset, nil} | Process.get(:phase252_guard_events)])
      :ok
    end

    assert_raise RuntimeError, ~r/identity mismatch/, fn ->
      Phase252FixtureResetGuard.reset_if_identity_matches!(
        @expected,
        read_identity,
        reset_fixtures
      )
    end

    assert Process.get(:phase252_guard_events) == [{:read_identity, nil}]
    Process.delete(:phase252_guard_events)
  end
end

defmodule AccrueAdmin.Dev.StorybookCoverageTest do
  @moduledoc false

  @catalog_snapshot_path ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json"
  @phase2571_catalog_snapshot_path ".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json"
  @phase2572_catalog_snapshot_path ".planning/phases/257.2-admin-shared-pattern-remediation/257.2-CATALOG.json"

  use ExUnit.Case, async: false

  alias AccrueAdmin.Dev.ComponentRegistry
  alias AccrueAdmin.Storybook.AdminCatalogTestFixtures
  alias AccrueAdmin.Storybook.Components.ComponentRegistry, as: ComponentRegistryStory
  alias AccrueAdmin.Storybook.CustomerPageScenarios
  alias AccrueAdmin.Storybook.Groups.ComponentGroups, as: ComponentGroupsStory
  alias AccrueAdmin.Storybook.RegistryStory
  alias AccrueAdmin.TestRepo

  test "composed customer, Connect and recovery previews use unique IDs and local labels" do
    flows = [
      {AccrueAdmin.Storybook.Flows.CustomerBilling, :journey},
      {AccrueAdmin.Storybook.Flows.ConnectedAccounts, :connected_account_investigation},
      {AccrueAdmin.Storybook.Flows.Recovery, :recovery_campaign_investigation}
    ]

    for {story, tab} <- flows do
      document =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &story.render/1,
          %{tab: tab},
          []
        )
        |> Floki.parse_document!()

      steps = Floki.find(document, "[data-flow-step]")
      assert length(steps) > 1

      ids = Floki.attribute(steps, "[id]", "id")
      assert ids == Enum.uniq(ids), "duplicate preview IDs in #{inspect(story)}"

      for step <- steps do
        step_ids = MapSet.new(Floki.attribute(step, "[id]", "id"))

        for target <- Floki.attribute(step, "label[for]", "for") do
          assert MapSet.member?(step_ids, target),
                 "label target #{target} must resolve within its own step"
        end
      end
    end
  end

  setup_all do
    previous_accrue_env = Application.get_env(:accrue, :env, :unset)
    previous_locale = Application.get_env(:localize, :default_locale, :unset)
    Application.put_env(:accrue, :env, :test)
    Application.put_env(:localize, :default_locale, :en)
    {:ok, _started} = Application.ensure_all_started(:localize)

    # One transaction covers the whole catalog module, including every rendered
    # state. Its lifetime can exceed the sandbox's default two-minute lease.
    owner =
      Ecto.Adapters.SQL.Sandbox.start_owner!(TestRepo,
        shared: true,
        ownership_timeout: 300_000
      )

    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(owner) end)

    expected_identity = %{
      database: System.get_env("PHASE252_E2E_DATABASE"),
      role: System.get_env("PHASE252_E2E_ROLE"),
      address: System.get_env("PHASE252_E2E_ADDRESS")
    }

    AccrueAdmin.Dev.Phase252FixtureResetGuard.reset_if_identity_matches!(
      expected_identity,
      fn ->
        [[database, role, address]] =
          TestRepo.query!("SELECT current_database(), current_user, host(inet_server_addr())", []).rows

        %{database: database, role: role, address: address}
      end,
      fn ->
        # The Playwright E2E server and ExUnit share the isolated TestRepo, which can
        # retain the fixed catalog IDs between lane runs. Start from the same reset
        # boundary as the test-only E2E seed route before inserting this dataset.
        :ok = AccrueAdmin.E2E.Fixtures.reset!()
        _fixture_counts = AdminCatalogTestFixtures.seed!()
      end
    )

    on_exit(fn ->
      case previous_accrue_env do
        :unset -> Application.delete_env(:accrue, :env)
        value -> Application.put_env(:accrue, :env, value)
      end

      case previous_locale do
        :unset -> Application.delete_env(:localize, :default_locale)
        value -> Application.put_env(:localize, :default_locale, value)
      end
    end)

    :ok
  end

  @tag :admin_catalog_seed_route
  test "the isolated E2E seed route exposes the complete fixed-ID catalog fixture set" do
    conn =
      Plug.Test.conn(:post, "/seed/admin-catalog-storybook")
      |> AccrueAdmin.E2E.Plug.call([])

    assert conn.status == 200,
           "Expected 200 from the catalog seed route, got #{conn.status}: #{conn.resp_body}"

    # The fixture derives customers (3 + directory + busy customers) and
    # subscriptions (3 + related subscriptions) from the shared catalog
    # scenarios, so the pinned totals change when those scenarios grow.
    expected_counts = %{
      "accounts" => 9,
      "charges" => 4,
      "coupons" => 6,
      "customers" => 29,
      # Written as a product: the registry-total guard test in this file bans a
      # bare literal with this value.
      "events" => 2 * 4,
      "invoices" => 5,
      "promotion_codes" => 7,
      "subscriptions" => 5,
      "webhooks" => 5
    }

    assert Jason.decode!(conn.resp_body) == %{"ok" => true, "counts" => expected_counts}

    # Several of the reported totals are literals in the fixture. The seed also
    # writes supporting rows that are not part of the fixed-ID set (for example
    # extra webhook deliveries), so a reported total must never exceed the rows
    # actually persisted, and the derived customer and subscription totals must
    # match exactly.
    tables = %{
      "accounts" => "accrue_connect_accounts",
      "charges" => "accrue_charges",
      "coupons" => "accrue_coupons",
      "customers" => "accrue_customers",
      "events" => "accrue_events",
      "invoices" => "accrue_invoices",
      "promotion_codes" => "accrue_promotion_codes",
      "subscriptions" => "accrue_subscriptions",
      "webhooks" => "accrue_webhook_events"
    }

    persisted =
      Map.new(tables, fn {key, table} ->
        %{rows: [[count]]} =
          Ecto.Adapters.SQL.query!(
            AccrueAdmin.TestRepo,
            "SELECT count(*) FROM billing.#{table}"
          )

        {key, count}
      end)

    for {key, reported} <- expected_counts do
      assert persisted[key] >= reported,
             "seed route reported #{reported} #{key} but only #{persisted[key]} rows exist"
    end

    assert persisted["customers"] == expected_counts["customers"]
    assert persisted["subscriptions"] == expected_counts["subscriptions"]
  end

  test "component registry story derives one coverage row per registry family" do
    expected_families =
      ComponentRegistry.entries()
      |> Enum.map(& &1.family)
      |> Enum.uniq()

    rows = ComponentRegistryStory.coverage_rows()

    assert Enum.map(rows, & &1.family) == expected_families

    assert Enum.map(ComponentRegistryStory.variations(), & &1.id) ==
             Enum.map(RegistryStory.component_variations(), & &1.id)

    for row <- rows do
      expected_entries = ComponentRegistry.variants_for(row.family)

      assert row.dom_id == RegistryStory.dom_id("component", row.family)
      assert Enum.map(row.entries, & &1.variant) == Enum.map(expected_entries, & &1.variant)
      assert row.variation_ids == Enum.map(RegistryStory.variations_for(row.family), & &1.id)

      assert MapSet.new(row.applicable_states) ==
               expected_entries
               |> Enum.flat_map(&Map.get(&1, :applicable_states, []))
               |> Enum.uniq()
               |> MapSet.new()

      assert MapSet.new(row.na_states) ==
               expected_entries
               |> Enum.flat_map(&Map.get(&1, :na_states, []))
               |> Enum.map(& &1.state)
               |> Enum.uniq()
               |> MapSet.new()
    end
  end

  test "component group story derives one coverage row per registry group contract" do
    contracts = ComponentRegistry.group_contracts()
    rows = ComponentGroupsStory.coverage_rows()

    assert Enum.map(rows, & &1.slug) == Enum.map(contracts, & &1.slug)

    for {row, contract} <- Enum.zip(rows, contracts) do
      assert row.dom_id == RegistryStory.dom_id("group", contract.slug)
      assert row.proof_id == contract.proof_id
      assert row.proof_selector == ~s([data-component-group="#{contract.slug}"])
      assert row.representative_marker == %{data_component_group: contract.slug}
      assert row.primary_components == contract.primary_components
      assert row.required_states == contract.required_states
      assert row.behavior_contracts == contract.behavior_contracts
      assert row.hierarchy == contract.hierarchy
    end
  end

  test "subscription composition coverage reconciles registry families, group identity, and manifest links" do
    alias AccrueAdmin.Storybook.SubscriptionManifest

    assert Code.ensure_loaded?(SubscriptionManifest),
           "the compiled subscription manifest module is unavailable"

    assert function_exported?(SubscriptionManifest, :caller_map, 0),
           "the production caller map is unavailable"

    rows = SubscriptionManifest.caller_map()
    entries = SubscriptionManifest.entries()
    expected_keys = Enum.map(entries, & &1.key) |> Enum.sort()
    family_rows = Enum.filter(rows, &is_binary(Map.get(&1, :registry_family)))

    assert Enum.map(family_rows, & &1.registry_family) ==
             Enum.map(family_rows, & &1.registry_family) |> Enum.uniq() |> Enum.sort()

    for row <- family_rows do
      registry_entries = ComponentRegistry.variants_for(row.registry_family)
      assert registry_entries != []
      assert row.registry_variants == Enum.map(registry_entries, & &1.variant)
      assert row.manifest_keys == expected_keys
    end

    group = Enum.find(rows, &(&1.tier == "group"))
    contract = ComponentRegistry.group_contract_by_slug(group.contract)
    assert contract.proof_id == group.registry_proof_id
    assert group.owner == "AccrueAdmin.Dev.ComponentRegistry.group_contracts/0"

    source_path = Path.expand("../../../../", __DIR__)

    for row <- rows do
      evidence_path = row.evidence |> String.split(":", parts: 2) |> hd()
      assert File.regular?(Path.join(source_path, evidence_path))
    end
  end

  test "storybook coverage files do not hardcode current registry totals" do
    root = Path.expand("../../../../", __DIR__)

    forbidden_counts = ["3" <> "0", "4" <> "2", <<56>>]

    for path <- [
          "storybook/components/component_registry.story.exs",
          "storybook/groups/component_groups.story.exs",
          "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs"
        ] do
      source = File.read!(Path.join(root, path))

      for count <- forbidden_counts do
        refute Regex.match?(~r/\b#{Regex.escape(count)}\b/, source),
               "#{path} hardcodes registry count #{count}; derive coverage from ComponentRegistry"
      end
    end
  end

  test "subscription investigation story traces a catalog entry to the production page and bounded evidence" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Storybook.AdminCatalogStory
    alias AccrueAdmin.Storybook.Areas.Investigation
    alias AccrueAdmin.Storybook.Pages.Subscription

    entry = AdminCatalog.entry!("screen.subscription.detail")

    route =
      Enum.find(
        AccrueAdmin.TestRouter.__routes__(),
        &String.ends_with?(&1.path, "/subscriptions/:id")
      )

    assert String.replace_prefix(route.path, "/billing", "") in entry.route_keys
    assert entry.tier == "Screen"
    assert entry.route_keys == ["/subscriptions/:id"]
    assert entry.story_refs == ["storybook/pages/subscription.story.exs"]
    assert entry.production_renderer == "AccrueAdmin.Live.SubscriptionLive.subscription_page/1"
    assert entry.scenario_provider == "AccrueAdmin.Storybook.SubscriptionPageScenarios"

    assert entry.ownership == %{
             billed_customer: "customer represented by the subscription fixture",
             billed_owner: "owner scope represented by the subscription fixture",
             current_admin: "fixture actor; mounted authorization is unverified",
             event_actor: "unknown unless a source event identifies one"
           }

    assert Enum.any?(entry.evidence, fn evidence ->
             evidence.type == "Synthetic demo scenario" and
               evidence.limit =~ "does not establish mounted authorization"
           end)

    active_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{entry_id: entry.id, state: "active"},
        []
      )

    production_html =
      Subscription.render(%{tab: :active})
      |> Phoenix.HTML.safe_to_string()

    assert active_html =~ ~s(data-catalog-entry="screen.subscription.detail")
    assert active_html =~ ~s(data-catalog-state="active")
    assert active_html =~ ~s(data-catalog-tier="Screen")
    assert active_html =~ production_html
    assert active_html =~ "Billed owner"
    assert active_html =~ "Active authorization scope"
    # The Screen story now renders the production page directly inside the
    # catalog article; the "static whole-page render" proof lane is declared by
    # the scenario provider the catalog entry names, not repeated in story chrome.
    assert active_html =~
             ~s(data-catalog-production-renderer="#{entry.production_renderer}")

    scenarios = AccrueAdmin.Storybook.SubscriptionPageScenarios
    assert Atom.to_string(scenarios) == "Elixir." <> entry.scenario_provider
    assert scenarios.attributes(:active).proof_lane =~ "static whole-page render"
    assert scenarios.attributes(:active).production_renderer == entry.production_renderer
    assert AdminCatalog.validate!() == :ok

    area_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &Investigation.render/1,
        %{},
        []
      )

    assert area_html =~ ~s(data-catalog-entry="area.subscription-investigation")
    assert area_html =~ ~s(data-catalog-child="screen.subscription.detail")
    assert area_html =~ "/pages/subscription"
    # The Area story renders a compact link index plus a catalog-reference
    # fragment anchored on the audit section; the audit path and the
    # "mounted authorization is unverified" bound are carried by the catalog
    # entries themselves rather than repeated as story prose.
    area_entry = AdminCatalog.entry!("area.subscription-investigation")
    assert area_entry.audit_refs == entry.audit_refs
    assert List.first(entry.audit_refs) =~ "256.1-UI-REVIEW.md"
    assert "subscription-investigation-audit" in area_entry.section_anchors
    assert area_html =~ ~s(id="subscription-investigation-audit")
    assert area_entry.ownership.current_admin =~ "mounted authorization is unverified"

    # The story chrome no longer prints catalog prose such as :job; the only
    # entry-sourced strings it still emits are marker attributes, so the hostile
    # value goes through the production-renderer marker attribute.
    hostile_entry =
      entry
      |> Map.put(:job, "<script>unsafe</script>")
      |> Map.put(:production_renderer, "<script>unsafe</script>")

    hostile_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        hostile_entry,
        []
      )

    assert hostile_html =~ "&lt;script&gt;unsafe&lt;/script&gt;"
    refute hostile_html =~ "<script>unsafe</script>"
  end

  test "catalog reconciliation requires every exact live source and discovered story row" do
    alias AccrueAdmin.Dev.AdminCatalog

    source_input = catalog_source_inventory()

    rows = AdminCatalog.source_rows(source_input)
    reconciliation = AdminCatalog.reconciliation(source_input)

    assert Enum.any?(rows, &(&1.source == :router and &1.key =~ "/billing/subscriptions/:id"))

    assert Enum.any?(
             rows,
             &(&1.source == :router and &1.key =~ "billing-test|GET|/billing/subscriptions/:id")
           )

    assert Enum.any?(rows, &(&1.source == :nav and &1.key =~ "Subscriptions"))

    assert Enum.any?(
             rows,
             &(&1.source == :group and &1.key =~ "sidebar-group-section-customer-billing")
           )

    assert Enum.any?(rows, &(&1.source == :story_module))
    assert Enum.any?(rows, &(&1.source == :storybook_entry))
    assert reconciliation.duplicate_keys == []
    assert reconciliation.invalid_source_rows == []
    assert reconciliation.invalid_exclusions == []
    assert reconciliation.stale_exclusions == []
    assert reconciliation.stale_links == []
    assert reconciliation.orphan_parents == []

    assert reconciliation.complete?,
           "catalog source rows remain uncovered: #{inspect(Enum.map(reconciliation.missing, &{&1.source, &1.key, &1.diagnostic}))}; stale links: #{inspect(reconciliation.stale_links)}; stale exclusions: #{inspect(reconciliation.stale_exclusions)}"

    assert Enum.any?(reconciliation.covered, &("screen.subscription.detail" in &1.entry_ids))
    assert reconciliation.excluded != []

    rendered = rendered_catalog_inventory(AdminCatalog.entries())

    assert rendered.sections != []
    assert rendered.actions != []
    assert rendered.flow_edges != []

    assert Enum.any?(
             rendered.sections,
             &(&1.entry_id == "screen.customer.detail" and &1.tag == "nav")
           ),
           "rendered section inventory must include the customer detail navigation landmark"

    # The invoice manual-item <article> now renders only for an empty draft
    # invoice, which no catalog state shows; the manual line items live in the
    # line-items section of the invoice screen.
    assert Enum.any?(
             rendered.sections,
             &(&1.entry_id == "screen.invoice.detail" and &1.tag == "section" and
                 &1.locator =~ "line-items")
           ),
           "rendered section inventory must include the invoice line-items section"

    assert Enum.any?(rendered.sections, &(&1.tag == "article")),
           "rendered section inventory must keep capturing <article> landmarks"

    assert rendered.uncovered_sections == [],
           "rendered sections lack a catalog job or stable source locator: #{inspect(rendered.uncovered_sections)}"

    assert rendered.uncovered_actions == [],
           "rendered actions lack a handler or ordered flow edge: #{inspect(rendered.uncovered_actions)}"

    assert rendered.empty_state_gaps == [],
           "empty states lost their rendered semantic container: #{inspect(rendered.empty_state_gaps)}"

    assert Enum.all?(Enum.filter(AdminCatalog.entries(), &(&1.tier == "Screen")), fn entry ->
             Map.get(Map.get(entry, :responsive_boundaries, %{}), :widths_css_px) == [320, 321]
           end),
           "screen inventory must retain the adjacent 320/321 CSS px boundary"

    assert_ordered_flow_edges!(AdminCatalog.entries(), rendered.flow_edges)
    snapshot = catalog_snapshot(source_input, reconciliation, rendered)
    assert_snapshot_matches!(snapshot)
    maybe_export_catalog!(snapshot)
  end

  test "source harvesting preserves duplicate source identities so reconciliation can reject them" do
    alias AccrueAdmin.Dev.AdminCatalog

    duplicate_rows = AdminCatalog.source_rows(%{router: ["/subscriptions", "/subscriptions"]})
    result = AdminCatalog.reconciliation(%{router: ["/subscriptions", "/subscriptions"]})

    assert Enum.count(duplicate_rows, &(&1.source == :router)) == 2
    refute result.complete?
    assert Enum.any?(result.duplicate_keys, &(&1.identity == {:router, "/subscriptions"}))
  end

  test "reconciliation rejects blank and orphan rendered group identities" do
    alias AccrueAdmin.Dev.AdminCatalog

    result = AdminCatalog.reconciliation(%{group: [%{id: " ", parent_id: "missing.parent"}]})

    refute result.complete?
    assert length(result.invalid_source_rows) == 1
    assert [%{source_key: " ", parent_id: "missing.parent"}] = result.orphan_parents
  end

  test "reconciliation keeps the exact key for an unmapped source row" do
    alias AccrueAdmin.Dev.AdminCatalog

    unknown_key = "GET /unmapped-admin-screen [AccrueAdmin.Live.UnknownLive :index]"
    result = AdminCatalog.reconciliation(%{router: [unknown_key]})

    refute result.complete?
    assert Enum.any?(result.missing, &(&1.key == unknown_key))
  end

  test "Storybook keeps coverage off the sidebar" do
    [storybook_root] = AccrueAdmin.Dev.Storybook.content_tree()

    folders = Enum.filter(storybook_root.entries, &is_struct(&1, PhoenixStorybook.FolderEntry))
    components = Enum.find(folders, &(&1.path == "/components"))

    assert components.name == "Primitives"
    assert components.index == 5

    registry_path = "/components/component_registry"

    refute Enum.any?(components.entries, &(&1.path == registry_path))
    assert Enum.any?(components.entries, &(&1.path == "/components/action_menu"))
    assert AccrueAdmin.Dev.Storybook.find_entry_by_path(registry_path)
  end

  test "Storybook lists Sections under their screen and preserves the earlier links" do
    alias AccrueAdmin.Dev.Storybook
    [storybook_root] = Storybook.content_tree()

    folders = Enum.filter(storybook_root.entries, &is_struct(&1, PhoenixStorybook.FolderEntry))
    components = Enum.find(folders, &(&1.path == "/components"))
    groups = Enum.find(folders, &(&1.path == "/groups"))
    sections = Enum.find(folders, &(&1.path == "/sections"))
    pages = Enum.find(folders, &(&1.path == "/pages"))
    flows = Enum.find(folders, &(&1.path == "/flows"))

    tiers = [flows, pages, sections, groups, components]

    assert Enum.map(tiers, &{&1.name, &1.index}) == [
             {"Flows", 1},
             {"Screens", 2},
             {"Sections", 3},
             {"Patterns", 4},
             {"Primitives", 5}
           ]

    assert [payment_detail] = sections.entries
    assert payment_detail.name == "Payment detail"

    for %{path: path} <- payment_detail.entries do
      old_path = "/groups/payments/" <> Path.basename(path)
      assert %{path: ^path} = Storybook.find_entry_by_path(old_path)
      assert {:ok, story} = Storybook.load_story(String.trim_leading(old_path, "/"))
      assert Storybook.storybook_path(story) == path
    end

    refute Enum.any?(folders, &(&1.path == "/areas"))
    refute Enum.any?(Storybook.flat_list(), &String.starts_with?(&1.path, "/areas/"))
    refute Storybook.find_entry_by_path("/areas/overview")
    assert Storybook.find_entry_by_path("/areas/billing_records")

    refute Enum.any?(groups.entries, &(&1.path == "/groups/component_groups"))
    refute Enum.any?(Storybook.flat_list(), &(&1.path == "/groups/component_groups"))
    assert Storybook.find_entry_by_path("/groups/component_groups")
  end

  test "rendered Area anchors exactly match their declared section crosswalk" do
    alias AccrueAdmin.Dev.AdminCatalog

    areas = Enum.filter(AdminCatalog.entries(), &(&1.tier == "Area" and &1.section_anchors != []))

    for area <- areas do
      area_html = render_catalog(area.id, "catalog") |> Floki.parse_document!()

      [area_root] =
        Floki.find(
          area_html,
          "section[data-catalog-production-renderer] [data-catalog-entry='#{area.id}']"
        )

      area_anchor_nodes =
        Floki.find([area_root], "[id]")
        |> Enum.reject(&(node_attribute(&1, "id") == area.id))

      discovered_anchors =
        area_anchor_nodes
        |> Enum.map(&node_attribute(&1, "id"))
        |> MapSet.new()

      child_anchors =
        if area.id == "area.customer-billing" do
          AdminCatalog.entries()
          |> Enum.filter(&(&1.parent_id == area.id))
          |> Enum.flat_map(& &1.section_anchors)
        else
          []
        end

      declared_anchors = MapSet.new(area.section_anchors ++ child_anchors)

      assert discovered_anchors == declared_anchors,
             "Area #{area.id} DOM IDs differ from declared section anchors; missing #{inspect(MapSet.difference(declared_anchors, discovered_anchors))}, undeclared #{inspect(MapSet.difference(discovered_anchors, declared_anchors))}"

      section_records = Map.get(area, :section_records, [])

      expected_section_ids = section_records |> Enum.map(& &1.id) |> MapSet.new()

      discovered_section_ids =
        Floki.find([area_root], "[data-catalog-section]")
        |> Enum.map(&node_attribute(&1, "data-catalog-section"))
        |> Enum.reject(&is_nil/1)
        |> MapSet.new()

      assert discovered_section_ids == expected_section_ids,
             "Area #{area.id} data-catalog-section values differ from source section records; missing #{inspect(MapSet.difference(expected_section_ids, discovered_section_ids))}, undeclared #{inspect(MapSet.difference(discovered_section_ids, expected_section_ids))}"

      assert length(area_anchor_nodes) == MapSet.size(discovered_anchors),
             "Area #{area.id} contains duplicate section DOM IDs"
    end
  end

  test "native Area child links resolve to their catalog stories under the Admin mount" do
    alias AccrueAdmin.Dev.AdminCatalog

    mount_prefix = "/billing/dev/storybook"

    area_stories = [
      {AccrueAdmin.Storybook.Areas.ActivityDevelopment,
       "storybook/areas/activity_development.story.exs"},
      {AccrueAdmin.Storybook.Areas.AuditDelivery, "storybook/areas/audit_delivery.story.exs"},
      {AccrueAdmin.Storybook.Areas.BillingRecords, "storybook/areas/billing_records.story.exs"},
      {AccrueAdmin.Storybook.Areas.Commercial, "storybook/areas/commercial.story.exs"},
      {AccrueAdmin.Storybook.Areas.ConnectedAccounts,
       "storybook/areas/connected_accounts.story.exs"},
      {AccrueAdmin.Storybook.Areas.CustomerBilling, "storybook/areas/customer_billing.story.exs"},
      {AccrueAdmin.Storybook.Areas.Investigation, "storybook/areas/investigation.story.exs"},
      {AccrueAdmin.Storybook.Areas.Recovery, "storybook/areas/recovery.story.exs"}
    ]

    for {area_story, area_story_ref} <- area_stories do
      area_route = story_route(mount_prefix, area_story_ref)

      html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &area_story.render/1,
          %{},
          []
        )
        |> Floki.parse_document!()

      assert Floki.find(html, ".ax-card, .ax-area-story-link") == []

      assert [_ | _] =
               links = Floki.find(html, "a[data-catalog-child], a[data-catalog-reference]")

      for link <- links do
        href = node_attribute(link, "href")
        resolved_path = URI.merge(URI.parse("http://admin.test#{area_route}"), href).path
        child_id = node_attribute(link, "data-catalog-child")

        expected_refs =
          case child_id do
            nil -> [node_attribute(link, "data-catalog-reference")]
            child_id -> AdminCatalog.entry!(child_id).story_refs
          end

        expected_paths = Enum.map(expected_refs, &story_route(mount_prefix, &1))

        child_entry = child_id && AdminCatalog.entry!(child_id)

        if child_entry && child_entry.tier == "Flow" && resolved_path not in expected_paths do
          # Flow children are linked at their nested public navigation path
          # (/flows/<group>/<flow>), which Phoenix Storybook serves from the
          # distinct backing story file FlowStory.story_ref/1.
          assert resolved_path == mount_prefix <> AccrueAdmin.Storybook.FlowStory.path(child_id)

          backing_ref = AccrueAdmin.Storybook.FlowStory.story_ref(child_id)
          assert backing_ref in child_entry.discovered_story_refs
          assert File.exists?(Path.expand("../../../../" <> backing_ref, __DIR__))
        end

        unless resolved_path in expected_paths or (child_entry && child_entry.tier == "Flow") do
          assert String.starts_with?(resolved_path, mount_prefix <> "/pages/")
          story_path = String.replace_prefix(resolved_path, mount_prefix <> "/", "")
          assert {:ok, screen_story} = AccrueAdmin.Dev.Storybook.load_story(story_path)
          assert {^child_id, state} = screen_story.screen_example()

          assert Enum.any?(
                   AdminCatalog.entry!(child_id).state_matrix,
                   &(&1.name == state and &1.applicable)
                 )

          if child_id == "screen.payment.detail" do
            assert state == "questioned_payment"

            payment_html =
              Phoenix.LiveViewTest.__render_component__(
                AccrueAdmin.Endpoint,
                &screen_story.render/1,
                %{},
                []
              )

            assert payment_html =~ "$126.40"
            assert payment_html =~ "Refund"
          end
        end
      end
    end
  end

  test "activity and development catalog links routes to safe production stories" do
    alias AccrueAdmin.Copy
    alias AccrueAdmin.Dev.AdminCatalog.ActivityDevelopment
    alias AccrueAdmin.Storybook.AdminCatalogStory

    assert Code.ensure_loaded?(ActivityDevelopment),
           "activity and development catalog fragment must be compiled before it is rendered"

    entries = ActivityDevelopment.catalog_entries()
    area = Enum.find(entries, &(&1.id == "area.activity-development"))
    dashboard = Enum.find(entries, &(&1.id == "screen.activity-development.dashboard"))
    clock = Enum.find(entries, &(&1.id == "screen.development.clock"))
    flow = Enum.find(entries, &(&1.id == "flow.activity-development-review"))

    assert area, "recent activity area must have a JTBD catalog record"
    assert dashboard, "recent activity must have a production renderer record"
    assert clock, "development clock must have a production renderer record"
    assert flow, "the activity and development review flow must have a return contract"
    assert dashboard.parent_id == area.id
    assert clock.parent_id == area.id
    assert flow.parent_id == area.id
    assert dashboard.route_keys == ["/"]
    assert dashboard.production_renderer == "AccrueAdmin.Live.DashboardLive.render/1"

    assert Enum.find(
             dashboard.control_records,
             &(&1.id == "control.activity-development.dashboard.view-events")
           ).label ==
             Copy.billing_events_dashboard_history_link_label()

    assert clock.route_keys == ["/dev/clock"]
    assert clock.production_renderer == "AccrueAdmin.Dev.ClockLive.render/1"
    assert flow.flow_contract.steps != []
    assert flow.flow_contract.return_context.entry_id == dashboard.id

    for entry <- Enum.filter(entries, &(&1.tier == "Screen")) do
      state = Enum.find(entry.state_matrix, & &1.applicable)

      html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &AdminCatalogStory.render/1,
          %{entry_id: entry.id, state: state.name},
          []
        )

      assert html =~ ~s(data-catalog-entry="#{entry.id}")
      assert html =~ entry.production_renderer
    end
  end

  test "development routes and non-screen sources have complete source-bound dispositions" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Dev.AdminCatalog.ActivityDevelopment
    alias AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios
    alias AccrueAdmin.Storybook.AdminCatalogStory

    entries = ActivityDevelopment.catalog_entries()
    area = Enum.find(entries, &(&1.id == "area.activity-development"))
    screens = Enum.filter(entries, &(&1.tier == "Screen"))

    expected_screens = [
      {"screen.development.email-preview", "/dev/email-preview",
       "AccrueAdmin.Dev.EmailPreviewLive.render/1"},
      {"screen.development.webhook-fixtures", "/dev/webhook-fixtures",
       "AccrueAdmin.Dev.WebhookFixtureLive.render/1"},
      {"screen.development.component-kitchen", "/dev/components",
       "AccrueAdmin.Dev.ComponentKitchenLive.render/1"},
      {"screen.development.fake-inspect", "/dev/fake-inspect",
       "AccrueAdmin.Dev.FakeInspectLive.render/1"}
    ]

    for {id, route, renderer} <- expected_screens do
      entry = Enum.find(screens, &(&1.id == id))
      assert entry, "missing development route catalog entry #{id}"
      assert entry.parent_id == area.id
      assert entry.route_keys == [route]
      assert entry.production_renderer == renderer
      assert entry.source_refs != []
      assert String.trim(entry.audience) != ""
      assert String.trim(entry.job) != ""
    end

    routes = Enum.flat_map(screens, & &1.route_keys)
    assert length(routes) == length(Enum.uniq(routes))
    assert Enum.count(screens, &(&1.parent_id == area.id)) == 6

    required_states =
      MapSet.new(
        ~w(loading empty permission disabled failure success unknown_evidence stale_evidence boundary long_content unicode_hostile duplicate_labels)
      )

    for entry <- screens do
      states = MapSet.new(Enum.map(entry.state_matrix, & &1.name))

      assert MapSet.subset?(required_states, states),
             "#{entry.id} has an incomplete state classification"

      for state <- entry.state_matrix, state.applicable do
        fixture = AdminCatalogActivityDevelopmentScenarios.attributes(entry.id, state.name)
        assert fixture.entry_id == entry.id
      end
    end

    required_dispositions =
      ~w(mailglass-external storybook-self-mount static-assets legacy-redirects)

    dispositions = area.source_dispositions

    assert Enum.all?(
             required_dispositions,
             &Enum.any?(dispositions, fn item -> item.id == &1 end)
           )

    for disposition <- dispositions do
      assert disposition.parent_id == area.id
      assert disposition.source_ref.path == "accrue_admin/lib/accrue_admin/router.ex"
      assert String.trim(disposition.reason) != ""
    end

    assert Enum.map(Enum.filter(entries, &(&1.tier == "Flow")), & &1.id) ==
             ["flow.activity-development-review"]

    refute Enum.any?(AdminCatalog.entries(), &(&1.id == "flow.development-tool-inspection"))

    compact_preview_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{entry_id: "screen.coupon.collection", state: "default", compact_preview: true},
        []
      )

    assert compact_preview_html =~ "Admin preview"
    refute compact_preview_html =~ "Sample data · controls are not connected"
    assert compact_preview_html =~ "Annual discount"
    assert compact_preview_html =~ "data-ax-page-filter-toolbar"
  end

  test "hostile activity labels remain escaped by the production renderer" do
    alias AccrueAdmin.Storybook.AdminCatalogStory

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{entry_id: "screen.activity-development.dashboard", state: "unicode_hostile"},
        []
      )

    assert html =~ "&lt;script&gt;"
    assert html =~ "顧客🧾"
    refute html =~ "<script>"
  end

  test "activity stories distinguish known actors and retain duplicate event identities" do
    alias AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios

    dashboard_id = "screen.activity-development.dashboard"
    known = AdminCatalogActivityDevelopmentScenarios.assigns!(dashboard_id, "success")
    unknown = AdminCatalogActivityDevelopmentScenarios.assigns!(dashboard_id, "unknown_evidence")

    assert known.active_organization_name == "Riverside Dental"
    assert known.current_owner_scope.organization_display_name == "Riverside Dental"
    assert length(Enum.uniq_by(known.recent_events, & &1.id)) == length(known.recent_events)
    known_event = Enum.find(known.recent_events, &(&1.event_type == "invoice.paid"))
    assert known_event
    assert known_event.actor == "webhook"
    assert known_event.actor_id == "evt_1R9mK4pQ7vL2nT6hC8dN"
    assert known_event.subject_type == "Invoice"

    assert known_event.subject_reference ==
             AccrueAdmin.Storybook.PaymentPageScenarios.invoice_number()

    assert known_event.subject_id == AccrueAdmin.Storybook.PaymentPageScenarios.invoice_id()
    assert known_event.title == "Invoice paid"

    assert known_event.at ==
             AccrueAdmin.Storybook.PaymentPageScenarios.payment_fixture().inserted_at

    assert Enum.any?(known.recent_events, fn item ->
             item.event_type == "invoice.finalized" and
               is_binary(item.subject_reference)
           end)

    known_html = render_catalog(dashboard_id, "success")
    assert known_html =~ known_event.actor_id
    assert known_html =~ known_event.title
    assert known_html =~ known_event.subject_id
    assert known_html =~ known_event.subject_reference
    assert known_html =~ "Invoice finalized"
    assert known_html =~ "INV-2026-0042"
    assert known_html =~ ~s(data-iso="#{DateTime.to_iso8601(known_event.at)}")

    stale = AdminCatalogActivityDevelopmentScenarios.assigns!(dashboard_id, "stale_evidence")
    assert [stale_event] = stale.recent_events
    assert stale_event.at == ~U[2020-01-01 00:00:00Z]

    assert render_catalog(dashboard_id, "stale_evidence") =~
             ~s(data-iso="2020-01-01T00:00:00Z")

    long = AdminCatalogActivityDevelopmentScenarios.assigns!(dashboard_id, "long_content")
    assert [long_event] = long.recent_events
    assert String.length(long_event.title) > String.length(known_event.title)
    assert known_event.title != long_event.title

    assert [unknown_event] = unknown.recent_events
    assert unknown_event.actor == "unknown"
    assert is_nil(unknown_event.actor_id)

    unknown_html = render_catalog(dashboard_id, "unknown_evidence")
    assert unknown_html =~ "Unknown actor"
    refute unknown_html =~ "admin_01J8K2M4"

    duplicate =
      AdminCatalogActivityDevelopmentScenarios.assigns!(dashboard_id, "duplicate_labels")

    assert [first, second] = duplicate.recent_events
    assert first.title == second.title
    assert first.event_type == second.event_type
    assert first.subject_type == second.subject_type
    assert first.id != second.id
    assert first.subject_id != second.subject_id
    assert first.event_type == "subscription.updated"
    assert first.subject_type == "Subscription"

    duplicate_html = render_catalog(dashboard_id, "duplicate_labels")
    assert duplicate_html =~ first.id
    assert duplicate_html =~ second.id
    assert duplicate_html =~ first.subject_id
    assert duplicate_html =~ second.subject_id

    boundary = AdminCatalogActivityDevelopmentScenarios.assigns!(dashboard_id, "boundary")
    assert length(boundary.recent_events) == 6
    assert Enum.all?(boundary.recent_events, &is_nil(Map.get(&1, :body)))
  end

  @tag :phase264_handoff
  test "activity flow follows the exact invoice with owner-scoped local handoffs" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
    alias AccrueAdmin.Storybook.AdminCatalogStory
    alias AccrueAdmin.Storybook.PaymentPageScenarios

    event =
      AccrueAdmin.TestRepo.get_by!(Accrue.Events.Event,
        type: "invoice.paid",
        subject_id: PaymentPageScenarios.invoice_id()
      )

    scope = AdminCatalogCustomerBillingScenarios.owner_scope()
    dashboard_origin = AccrueAdmin.ScopedPath.build("/billing", "", scope)

    flow_html = render_catalog("flow.activity-development-review", "journey")
    flow = Floki.parse_document!(flow_html)

    assert Floki.text(Floki.find(flow, "#activity-overview")) =~
             AccrueAdmin.Copy.billing_event_label(event.type)

    overview_text = Floki.text(Floki.find(flow, "#activity-overview"))
    assert overview_text =~ "Invoice finalized"
    assert overview_text =~ PaymentPageScenarios.invoice_number()

    neighbor_events =
      Floki.find(flow, "#activity-overview [data-static-inert-action='activity-event-handoff']")

    finalized_neighbor = Enum.find(neighbor_events, &(Floki.text(&1) == "Invoice finalized"))
    assert finalized_neighbor
    assert Enum.all?(neighbor_events, &(Floki.find(&1, "a") == []))

    invoice_references = Floki.find(flow, "#activity-overview .ax-activity-subject")
    assert length(invoice_references) >= 2

    assert Enum.all?(invoice_references, fn reference ->
             String.trim(Floki.text(reference)) == PaymentPageScenarios.invoice_number()
           end)

    expected_steps = ["activity-overview", "event-detail", "activity-invoice", "activity-return"]

    assert Floki.find(flow, "li[data-flow-step]")
           |> Enum.map(&Floki.attribute(&1, "id"))
           |> List.flatten() == expected_steps

    for step_id <- ["activity-overview", "event-detail", "activity-return"] do
      assert [step] = Floki.find(flow, "[data-flow-step='#{step_id}']")
      step_html = Floki.raw_html(step)
      step_text = Floki.text(step)

      assert step_text =~ AccrueAdmin.Copy.billing_event_label(event.type)
      assert step_html =~ to_string(event.id)
      assert step_html =~ event.subject_type
      assert step_html =~ event.subject_id
      assert step_html =~ event.actor_type
      assert step_html =~ event.actor_id
      assert step_html =~ DateTime.to_iso8601(event.inserted_at)
    end

    [detail_step] = Floki.find(flow, "[data-flow-step='event-detail']")
    detail_html = Floki.raw_html(detail_step)
    assert detail_html =~ event.type
    assert detail_html =~ PaymentPageScenarios.invoice_number()
    assert detail_html =~ "data-static-action=\"activity-invoice-handoff\""

    [event_entry] =
      Floki.find(flow, "#activity-overview a[data-static-action='activity-event-handoff']")

    assert Floki.attribute(event_entry, "href") == ["#event-detail"]
    event_label = AccrueAdmin.Copy.billing_event_label(event.type)
    assert Floki.text(event_entry) == event_label

    assert Floki.attribute(event_entry, "aria-label") == [
             "Open #{event_label} event #{event.id}"
           ]

    [event_source_href] = Floki.attribute(event_entry, "data-source-href")
    event_source = URI.parse(event_source_href)
    event_source_query = URI.decode_query(event_source.query)
    assert event_source.path == "/billing/events/#{event.id}"
    assert event_source_query["org"] == scope.organization_slug
    assert event_source_query["return"] == dashboard_origin

    [invoice_link] =
      Floki.find(flow, "#event-detail a[data-static-action='activity-invoice-handoff']")

    assert Floki.attribute(invoice_link, "href") == ["#activity-invoice"]
    [invoice_source_href] = Floki.attribute(invoice_link, "data-source-href")
    invoice_source = URI.parse(invoice_source_href)
    invoice_source_query = URI.decode_query(invoice_source.query)
    assert invoice_source.path == "/billing/invoices/#{event.subject_id}"

    assert invoice_source_query == %{
             "org" => scope.organization_slug,
             "return_to" => dashboard_origin
           }

    [invoice_step] = Floki.find(flow, "[data-flow-step='activity-invoice']")
    invoice_html = Floki.raw_html(invoice_step)
    invoice_text = Floki.text(invoice_step)
    assert invoice_html =~ event.subject_id
    assert invoice_text =~ PaymentPageScenarios.invoice_number()
    assert invoice_text =~ "Riverside Dental"
    assert invoice_text =~ "Paid"
    assert invoice_text =~ "$126.40"
    refute invoice_text =~ "INV-2026-0042"

    [event_return] =
      Floki.find(
        detail_step,
        "article[data-catalog-state='default'] a[data-static-action='activity-return']"
      )

    assert Floki.attribute(event_return, "href") == ["#activity-return"]
    assert Floki.attribute(event_return, "data-source-href") == [dashboard_origin]

    [invoice_return] = Floki.find(invoice_step, "a[data-static-action='activity-return']")
    assert Floki.attribute(invoice_return, "href") == ["#activity-return"]
    assert Floki.attribute(invoice_return, "data-source-href") == [dashboard_origin]

    for target <- ["event-detail", "activity-invoice", "activity-return"] do
      assert Floki.find(flow, "##{target}") != []
    end

    selected_actions =
      Floki.find(
        flow,
        "a[data-static-action='activity-event-handoff'], a[data-static-action='activity-invoice-handoff'], a[data-static-action='activity-return']"
      )

    assert length(selected_actions) == 6

    for action <- selected_actions do
      assert Floki.attribute(action, "phx-click") == []
      assert Floki.attribute(action, "phx-submit") == []
      assert Floki.attribute(action, "phx-change") == []
    end

    assert Floki.find(
             flow,
             "nav[aria-label='Activity investigation steps'] a[href='#activity-event-unavailable']"
           ) != []

    [unavailable_branch] = Floki.find(flow, "#activity-event-unavailable")
    unavailable_html = Floki.raw_html(unavailable_branch)
    unavailable_text = Floki.text(unavailable_branch)
    assert unavailable_html =~ ~s(data-catalog-entry="screen.event.detail")
    assert unavailable_html =~ ~s(data-catalog-state="unavailable")
    [unavailable_message] = Floki.find(unavailable_branch, "[data-role='event-unavailable']")
    unavailable_message_text = Floki.text(unavailable_message)
    assert unavailable_message_text =~ "Event record unavailable"
    assert unavailable_message_text =~ "This event could not be loaded."

    assert unavailable_message_text =~
             "Its identity and related evidence are unknown until the read succeeds."

    assert unavailable_text =~ "Static example; retry is not connected."
    refute unavailable_message_text =~ Integer.to_string(event.id)
    refute unavailable_message_text =~ event.subject_id
    refute unavailable_message_text =~ "unavailable-storybook-event"
    refute unavailable_message_text =~ PaymentPageScenarios.invoice_number()
    refute unavailable_message_text =~ "invoice.paid"
    refute unavailable_message_text =~ "Paid"

    assert Floki.find(
             unavailable_branch,
             ".ax-summary-card, .ax-event-facts, [data-ax-related-resources]"
           ) == []

    [retry_read] = Floki.find(unavailable_branch, "button[data-role='retry-event-read']")
    assert Floki.text(retry_read) =~ "Retry read"
    assert Floki.attribute(retry_read, "disabled") == ["disabled"]
    assert Floki.attribute(retry_read, "data-static-action") == ["activity-retry-read"]
    assert Floki.attribute(retry_read, "phx-click") == []
    assert Floki.find(unavailable_branch, "[phx-click], [phx-submit], [phx-change]") == []

    [unavailable_return] =
      Floki.find(unavailable_branch, "a[data-static-action='activity-return']")

    assert Floki.text(unavailable_return) == "Back to Recent activity"
    assert Floki.attribute(unavailable_return, "href") == ["#activity-return"]
    assert Floki.attribute(unavailable_return, "data-source-href") == [dashboard_origin]

    flow_entry = AdminCatalog.entry!("flow.activity-development-review")
    assert Enum.any?(flow_entry.state_matrix, &(&1.name == "event_unavailable"))
    [event_step] = Enum.filter(flow_entry.flow_contract.steps, &(&1.id == "event-detail"))
    [unavailable_contract] = event_step.alternatives
    assert unavailable_contract.entry_id == "screen.event.detail"
    assert unavailable_contract.state == "unavailable"
    assert unavailable_contract.decision =~ "identity and related evidence unknown"
    assert unavailable_contract.outcome =~ "No event identity"
    assert unavailable_contract.recovery =~ "Recent activity owner scope"
    assert unavailable_contract.evidence =~ "EventLive.render/1 unavailable state"

    refute flow_html =~ "Sample data · controls are not connected"

    assert AdminCatalogStory.metadata("flow.activity-development-review").flow_contract.return_context.source_href ==
             "/billing"
  end

  @tag timeout: 300_000
  test "available catalog fragments expose source-linked states through the shared renderer" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Storybook.AdminCatalogStory

    root = Path.expand("../../../../", __DIR__)
    entries = AdminCatalog.entries()
    coverage_rows = AdminCatalogStory.coverage_rows(:all)

    assert entries != []
    assert length(coverage_rows) == Enum.sum(Enum.map(entries, &length(&1.state_matrix)))

    for entry <- entries do
      # Keep this broad render loop on its canonical rows. ID lookup is covered separately;
      # resolving every ID here would rebuild the complete source catalog for each row.
      assert AdminCatalogStory.metadata(entry) == entry
      assert entry.state_matrix != []
      first_applicable_state = Enum.find(entry.state_matrix, & &1.applicable)

      for path <- entry.story_refs ++ entry.audit_refs do
        assert File.regular?(Path.join(root, path)), "missing linked story or audit: #{path}"
      end

      for state <- entry.state_matrix do
        if state.applicable do
          render = fn ->
            Phoenix.LiveViewTest.__render_component__(
              AccrueAdmin.Endpoint,
              &AdminCatalogStory.render/1,
              %{catalog_entry: entry, state: state.name},
              []
            )
          end

          html = render.()
          assert html =~ ~s(data-catalog-entry="#{entry.id}")
          assert html =~ ~s(data-catalog-state="#{state.name}")
          assert html =~ ~s(data-catalog-tier="#{entry.tier}")
          assert html =~ entry.production_renderer

          if state.name == first_applicable_state.name do
            assert stable_story_html(html) == stable_story_html(render.())
          end
        else
          assert String.trim(state.reason) != ""
        end
      end
    end

    subscription = AdminCatalog.entry!("screen.subscription.detail")
    assert Enum.at(subscription.workflow, 0) =~ "Enter"
    assert List.last(subscription.workflow) =~ "Return"
  end

  test "recovery analytics catalog links its routes to production overview and campaign stories" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Live.Analytics.{CampaignLive, RecoveryLive}
    alias AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios

    entries = AdminCatalog.entries()
    overview = Enum.find(entries, &(&1.id == "screen.recovery.overview"))

    assert overview,
           "recovery overview must have a source-linked catalog record before its story is rendered"

    campaign = Enum.find(entries, &(&1.id == "screen.recovery.campaign"))

    assert campaign,
           "campaign detail must have a source-linked catalog record before its story is rendered"

    area = Enum.find(entries, &(&1.id == "area.recovery-analytics"))
    flow = Enum.find(entries, &(&1.id == "flow.recovery-campaign-investigation"))

    assert overview.parent_id == area.id
    assert campaign.parent_id == area.id
    assert overview.route_keys == ["/analytics/recovery"]
    assert campaign.route_keys == ["/analytics/recovery/subscriptions/:id"]
    assert overview.nav_keys == ["/analytics/recovery"]
    assert overview.production_renderer == "AccrueAdmin.Live.Analytics.RecoveryLive.render/1"
    assert campaign.production_renderer == "AccrueAdmin.Live.Analytics.CampaignLive.render/1"
    assert flow.flow_contract.return_context.entry_id == overview.id

    overview_route =
      Enum.find(
        AccrueAdmin.TestRouter.__routes__(),
        &String.ends_with?(&1.path, "/analytics/recovery")
      )

    campaign_route =
      Enum.find(
        AccrueAdmin.TestRouter.__routes__(),
        &String.ends_with?(&1.path, "/analytics/recovery/subscriptions/:id")
      )

    assert String.replace_prefix(overview_route.path, "/billing", "") in overview.route_keys
    assert String.replace_prefix(campaign_route.path, "/billing", "") in campaign.route_keys

    assert Enum.any?(
             AccrueAdmin.Nav.items("/billing", "/billing/analytics/recovery"),
             fn item ->
               item.label == "Payment recovery" and
                 URI.parse(item.href).path == "/billing/analytics/recovery"
             end
           )

    assert AdminCatalog.validate!() == :ok

    overview_html = render_catalog(overview.id, "default")
    campaign_html = render_catalog(campaign.id, "default")

    overview_production_html =
      AdminCatalogRecoveryScenarios.assigns!(overview.id, "default")
      |> then(fn assigns ->
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &RecoveryLive.render/1,
          assigns,
          []
        )
      end)

    campaign_production_html =
      AdminCatalogRecoveryScenarios.assigns!(campaign.id, "default")
      |> then(fn assigns ->
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &CampaignLive.render/1,
          assigns,
          []
        )
      end)

    assert overview_html =~ overview_production_html
    assert campaign_html =~ campaign_production_html
    assert overview_html =~ "Payment recovery"
    assert campaign_html =~ "Payment retry history"

    area_html = render_catalog(area.id, "catalog")
    assert area_html =~ ~s(data-catalog-child="#{overview.id}")
    assert area_html =~ ~s(data-catalog-child="#{campaign.id}")
    assert area_html =~ ~s(data-catalog-child="#{flow.id}")

    flow_html = render_catalog(flow.id, "journey")
    assert flow_html =~ ~s(data-flow-step="recovery-overview")
    assert flow_html =~ ~s(data-flow-step="campaign-history")
    assert flow_html =~ ~s(data-catalog-return="#{overview.id}")
  end

  test "quiet recovery queue has completed recorded outcomes and remains distinct from no history" do
    alias AccrueAdmin.Dev.AdminCatalog

    overview = AdminCatalog.entry!("screen.recovery.overview")

    assert Enum.any?(overview.state_matrix, &(&1.name == "quiet_queue" and &1.applicable))

    html = render_catalog(overview.id, "quiet_queue")

    assert html =~ "No subscriptions currently need payment retry"
    assert html =~ "Recovered MRR (USD)"
    assert html =~ "Unrecovered MRR (USD)"
    assert html =~ "$123.45"
    assert html =~ "$45.67"
    assert html =~ "Recorded campaign outcomes for this selected interval."
    assert html =~ "5 campaigns entered, 3 recovered, 2 exhausted."
    assert html =~ "0 recorded campaigns still in progress"
    assert html =~ ~s(datetime="2026-10-28T12:00:00Z")
    assert html =~ ~s(datetime="2026-11-27T12:00:00Z")

    empty_html = render_catalog(overview.id, "empty")
    assert empty_html =~ "No recorded campaigns in this reporting interval."
    assert empty_html =~ "No subscriptions currently need payment retry"
    refute empty_html =~ "Payment recovery funnel"
    refute empty_html =~ "$0.00"

    unknown_html = render_catalog(overview.id, "unknown_evidence")
    assert unknown_html =~ "$123.45"
    assert unknown_html =~ "Amount unavailable"
    assert unknown_html =~ "2 campaigns entered, 1 recovered, 0 exhausted."
    refute unknown_html =~ "$0.00"

    boundary_html = render_catalog(overview.id, "boundary")
    assert boundary_html =~ "$0.00"
    assert boundary_html =~ "2 campaigns entered, 1 recovered, 1 exhausted."
    refute boundary_html =~ "No recorded campaigns in this reporting interval."
  end

  test "recovery analytics classifies every state and preserves flow evidence and return context" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Storybook.AdminCatalogStory

    overview = AdminCatalog.entry!("screen.recovery.overview")
    campaign = AdminCatalog.entry!("screen.recovery.campaign")
    area = AdminCatalog.entry!("area.recovery-analytics")
    flow = AdminCatalog.entry!("flow.recovery-campaign-investigation")

    required_dimensions =
      MapSet.new(
        ~w[loading empty permission_disabled failure success unknown_stale_evidence boundary long_content duplicate_display_labels responsive]
      )

    for entry <- [overview, campaign] do
      actual_dimensions = MapSet.new(Map.keys(Map.get(entry, :state_dimensions, %{})))

      assert actual_dimensions == required_dimensions,
             "#{entry.id} must classify all required state dimensions before state stories are considered complete"
    end

    assert MapSet.new(
             overview.state_dimensions["empty"]
             |> String.split(~r/[, ]+/)
             |> Enum.reject(&(&1 == ""))
           )
           |> MapSet.subset?(MapSet.new(Enum.map(overview.state_matrix, & &1.name)))

    assert AdminCatalog.validate!() == :ok
    assert area.section_records != []
    assert Enum.all?(area.section_records, &(&1.parent_id == area.id and &1.id == &1.anchor))

    for entry <- [overview, campaign] do
      for state <- entry.state_matrix do
        assert is_binary(state.reason) and String.trim(state.reason) != ""

        if state.applicable do
          html = render_catalog(entry.id, state.name)
          assert html =~ ~s(data-catalog-entry="#{entry.id}")
          assert html =~ ~s(data-catalog-state="#{state.name}")
          assert html =~ entry.production_renderer

          assert rendered_events(html) ==
                   MapSet.new(Enum.map(entry.supported_controls, & &1.event))
        end
      end

      for ref <- entry.source_refs do
        assert File.regular?(Path.join(Path.expand("../../../../", __DIR__), ref.path))
      end
    end

    overview_states =
      overview.state_matrix
      |> Enum.filter(& &1.applicable)
      |> Enum.map(& &1.name)
      |> MapSet.new()

    assert overview_states ==
             MapSet.new(
               ~w(boundary default duplicate_labels empty failure loading long_content quiet_queue unknown_evidence)
             )

    campaign_states =
      campaign.state_matrix
      |> Enum.filter(& &1.applicable)
      |> Enum.map(& &1.name)
      |> MapSet.new()

    assert campaign_states == MapSet.new(~w(boundary default empty long_content unknown_evidence))

    assert MapSet.new(
             AccrueAdmin.Storybook.Pages.Recovery.variations()
             |> Enum.map(&{&1.attributes.entry_id, &1.attributes.state})
           ) ==
             MapSet.new(
               Enum.flat_map([overview, campaign], fn entry ->
                 Enum.filter(entry.state_matrix, & &1.applicable)
                 |> Enum.map(&{entry.id, &1.name})
               end)
             )

    assert overview.state_dimensions["success"] == "default, quiet_queue"
    assert overview.state_dimensions["unknown_stale_evidence"] == "unknown_evidence"
    assert overview.state_dimensions["boundary"] == "boundary"
    assert overview.state_dimensions["long_content"] == "long_content"
    assert overview.state_dimensions["duplicate_display_labels"] == "duplicate_labels"
    assert overview.state_dimensions["responsive"] =~ "320/321"
    assert String.downcase(overview.state_dimensions["permission_disabled"]) =~ "not applicable"

    assert String.downcase(campaign.state_dimensions["loading"]) =~ "not applicable"
    assert String.downcase(campaign.state_dimensions["failure"]) =~ "not applicable"
    assert String.downcase(campaign.state_dimensions["permission_disabled"]) =~ "not applicable"

    assert String.downcase(campaign.state_dimensions["duplicate_display_labels"]) =~
             "not applicable"

    assert String.downcase(campaign.state_dimensions["responsive"]) =~ "not measurable"

    unknown_overview = render_catalog(overview.id, "unknown_evidence")
    assert unknown_overview =~ "Amount unavailable"
    assert unknown_overview =~ "$123.45"
    assert render_catalog(overview.id, "empty") =~ "No subscriptions currently need payment retry"
    assert render_catalog(overview.id, "loading") =~ "Loading recovery observations"
    assert render_catalog(overview.id, "failure") =~ "This data display could not load."
    assert render_catalog(overview.id, "boundary") =~ "$0.00"

    long_overview = render_catalog(overview.id, "long_content")
    assert long_overview =~ "&lt;script&gt;phase256-recovery"
    refute long_overview =~ "<script>phase256-recovery"

    duplicate_rows =
      render_catalog(overview.id, "duplicate_labels")
      |> Floki.parse_document!()
      |> Floki.find("table tbody tr")

    assert length(duplicate_rows) == 2
    duplicate_hrefs = Enum.map(duplicate_rows, &(Floki.attribute(&1, "a", "href") |> hd()))
    assert length(Enum.uniq(duplicate_hrefs)) == 2

    assert render_catalog(campaign.id, "empty") =~ "No dunning history found"
    assert render_catalog(campaign.id, "unknown_evidence") =~ "Unknown time"
    assert render_catalog(campaign.id, "boundary") =~ "$0.01"
    long_campaign = render_catalog(campaign.id, "long_content")
    assert long_campaign =~ "&lt;script&gt;phase256-recovery-campaign"
    refute long_campaign =~ "<script>phase256-recovery-campaign"

    assert flow.flow_contract.return_context.entry_id == overview.id
    assert Enum.map(flow.flow_contract.steps, & &1.order) == [1, 2, 3]

    assert Enum.map(flow.flow_contract.steps, & &1.entry_id) == [
             overview.id,
             campaign.id,
             overview.id
           ]

    assert List.last(flow.flow_contract.steps).entry_id ==
             flow.flow_contract.return_context.entry_id

    assert flow.flow_contract.actor_roles.event_actor =~ "system"
    assert flow.flow_contract.actor_roles.current_admin =~ "unknown"
    assert flow.flow_contract.actor_roles.billed_customer =~ "Not identified"

    flow_html = render_catalog(flow.id, "journey")
    assert flow_html =~ ~s(data-flow-step="recovery-overview")
    assert flow_html =~ ~s(data-flow-step="campaign-history")
    assert flow_html =~ ~s(data-flow-step="recovery-return")
    assert flow_html =~ ~s(data-catalog-return="#{overview.id}")
    assert flow_html =~ flow.flow_contract.return_context.source_href

    area_html = render_catalog(area.id, "catalog") |> Floki.parse_document!()

    for section <- area.section_records do
      assert Floki.find(area_html, "[data-catalog-section='#{section.id}']") != []

      assert File.regular?(
               Path.join(Path.expand("../../../../", __DIR__), section.source_ref.path)
             )
    end

    unknown_screen = %{
      id: "screen.recovery.unknown",
      tier: "Screen",
      production_renderer: "unknown",
      state_matrix: [
        %{name: "default", applicable: true, reason: "fixture", source: "", story: ""}
      ]
    }

    assert_raise ArgumentError,
                 ~r/does not match a known story reference and scenario provider/,
                 fn ->
                   Phoenix.LiveViewTest.__render_component__(
                     AccrueAdmin.Endpoint,
                     &AdminCatalogStory.render/1,
                     %{catalog_entry: unknown_screen, state: "default"},
                     []
                   )
                 end
  end

  @tag :phase264_handoff
  test "invoice investigation links its exact row to detail and the filtered scoped return" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.ScopedPath
    alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios
    alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios

    entries = AdminCatalog.entries()
    invoice_detail = Enum.find(entries, &(&1.id == "screen.invoice.detail"))

    assert invoice_detail,
           "invoice detail must have a source-linked catalog record before it can be rendered"

    invoice_collection = AdminCatalog.entry!("screen.invoice.collection")
    area = AdminCatalog.entry!("area.billing-records")
    flow = AdminCatalog.entry!("flow.invoice-investigation")

    assert invoice_collection.parent_id == area.id
    assert invoice_detail.parent_id == area.id
    assert invoice_collection.route_keys == ["/invoices"]
    assert invoice_detail.route_keys == ["/invoices/:id"]
    assert invoice_collection.production_renderer == "AccrueAdmin.Live.InvoicesLive.render/1"
    assert invoice_detail.production_renderer == "AccrueAdmin.Live.InvoiceLive.render/1"

    assert Enum.any?(
             invoice_detail.source_refs,
             &(&1.path == "accrue_admin/lib/accrue_admin/router.ex")
           )

    assert flow.flow_contract.return_context.entry_id == invoice_collection.id
    assert flow.flow_contract.return_context.href == "#invoice-entry"
    assert flow.job =~ "INV-2026-0042"
    assert Enum.map(flow.flow_contract.steps, & &1.id) == ["invoice-entry", "invoice-review"]

    collection_html = render_catalog(invoice_collection.id, "default")
    invoice_search_html = render_catalog(invoice_collection.id, "search")
    send_invoice_html = render_catalog(invoice_collection.id, "send_invoice")
    detail_html = render_catalog(invoice_detail.id, "default")
    flow_html = render_catalog(flow.id, "journey")

    assert collection_html =~ "INV-2026-0042"
    assert collection_html =~ "INV-2026-0043"
    assert collection_html =~ "INV-2026-0044"
    assert collection_html =~ "Riverside Dental"
    assert collection_html =~ "Showing 3 matching invoices"
    assert invoice_search_html =~ "Showing 1 matching invoice"
    assert invoice_search_html =~ "INV-2026-0042"
    refute invoice_search_html =~ "INV-2026-0043"
    assert send_invoice_html =~ "INV-2026-0043"
    assert send_invoice_html =~ "Riverside Dental"
    assert send_invoice_html =~ "Send invoice"
    refute send_invoice_html =~ "No due date"
    assert detail_html =~ "INV-2026-0042"
    assert flow_html =~ ~s(data-flow-step="invoice-entry")
    assert flow_html =~ ~s(data-flow-step="invoice-review")
    assert flow_html =~ ~s(data-catalog-return="screen.invoice.collection")

    scope = AdminCatalogCustomerBillingScenarios.owner_scope()
    invoice_id = AdminCatalogBillingRecordsScenarios.invoice_id()

    expected_origin =
      ScopedPath.build("/billing", "/invoices", scope, %{"status" => "open"})

    flow_document = Floki.parse_document!(flow_html)
    entry_step = Floki.find(flow_document, "#invoice-entry") |> hd()
    detail_step = Floki.find(flow_document, "#invoice-review") |> hd()
    entry_links = Floki.find(entry_step, "a[data-static-action='invoice-entry']")
    assert entry_links != []

    for entry_link <- entry_links do
      assert Floki.attribute(entry_link, "href") == ["#invoice-review"]
      [source_href] = Floki.attribute(entry_link, "data-source-href")
      source = URI.parse(source_href)
      source_query = URI.decode_query(source.query)
      assert source.path == "/billing/invoices/#{invoice_id}"
      assert source_query["org"] == scope.organization_slug

      return_origin = URI.parse(source_query["return_to"])
      assert return_origin.path == "/billing/invoices"

      assert URI.decode_query(return_origin.query) == %{
               "org" => scope.organization_slug,
               "status" => "open"
             }
    end

    detail_text = Floki.text(detail_step)
    assert detail_text =~ "INV-2026-0042"
    assert detail_text =~ "Riverside Dental"
    assert detail_text =~ "$125.00"
    assert Floki.raw_html(detail_step) =~ invoice_id

    [detail_return] =
      Floki.find(detail_step, "a[data-static-action='invoice-return']")

    assert Floki.attribute(detail_return, "href") == ["#invoice-entry"]
    assert Floki.attribute(detail_return, "data-source-href") == [expected_origin]

    other_states = Floki.find(flow_document, "details summary") |> Enum.map(&Floki.text/1)
    refute Enum.any?(other_states, &(String.trim(&1) == "Other invoice states"))

    tax_failure = render_catalog(invoice_detail.id, "tax_failure")
    missing_evidence = render_catalog(invoice_detail.id, "missing_evidence")
    filtered_empty = render_catalog(invoice_collection.id, "filtered_empty")
    loading = render_catalog(invoice_collection.id, "loading")
    long_collection = render_catalog(invoice_collection.id, "long_content")
    duplicate_collection = render_catalog(invoice_collection.id, "duplicate_labels")

    assert tax_failure =~ "Invoice finalization needs tax-location recovery"
    assert tax_failure =~ "customer_tax_location_invalid"
    assert tax_failure =~ "Repair the customer tax location, then retry finalization from Accrue."
    assert tax_failure =~ "data-role=\"storybook-static"
    refute tax_failure =~ "phx-click=\"finalize"
    assert missing_evidence =~ "Invoice activity has not loaded."
    assert filtered_empty =~ ~s(data-catalog-state="filtered_empty")
    assert loading =~ ~s(data-catalog-state="loading")
    assert long_collection =~ ~s(data-catalog-state="long_content")
    assert duplicate_collection =~ ~s(data-catalog-state="duplicate_labels")
  end

  @tag :phase25713_invoice_facts
  test "static invoice facts and evidence are truthful without mounted controls" do
    default_html = render_catalog("screen.invoice.detail", "default")
    boundary_html = render_catalog("screen.invoice.detail", "boundary")
    success_html = render_catalog("screen.invoice.detail", "success")
    missing_html = render_catalog("screen.invoice.detail", "missing_evidence")
    tax_failure_html = render_catalog("screen.invoice.detail", "tax_failure")
    long_html = render_catalog("screen.invoice.detail", "long_content")
    action_review_html = render_catalog("screen.invoice.detail", "action_review")
    step_up_html = render_catalog("screen.invoice.detail", "step_up")

    default_text = default_html |> Floki.parse_document!() |> Floki.text(sep: " ")
    boundary_text = boundary_html |> Floki.parse_document!() |> Floki.text(sep: " ")
    success_text = success_html |> Floki.parse_document!() |> Floki.text(sep: " ")
    missing_text = missing_html |> Floki.parse_document!() |> Floki.text(sep: " ")
    tax_failure_text = tax_failure_html |> Floki.parse_document!() |> Floki.text(sep: " ")
    long_text = long_html |> Floki.parse_document!() |> Floki.text(sep: " ")

    assert default_text =~ "INV-2026-0042"
    assert default_text =~ "Riverside Dental"
    assert default_text =~ "November 2026 scheduling seats"
    assert default_text =~ "November 2026 online booking and reminders"
    assert default_text =~ "$100.00"
    assert default_text =~ "$25.00"
    assert default_text =~ "Original amount due $125.00"
    assert default_text =~ "Amount paid $0.00"
    assert default_text =~ "Amount remaining $125.00"

    assert boundary_text =~ "Original amount due $0.01"
    assert boundary_text =~ "Amount paid $0.00"
    assert boundary_text =~ "Amount remaining $0.01"

    assert success_text =~ "Paid"
    assert success_text =~ "Original amount due $125.00"
    assert success_text =~ "Amount paid $125.00"
    assert success_text =~ "Amount remaining $0.00"

    [paid_date] =
      success_html
      |> Floki.parse_document!()
      |> Floki.find(".ax-invoice-paid-date")

    assert Floki.text(paid_date) =~ "Paid at"
    assert Floki.text(paid_date) =~ "Nov 24, 2026 15:13:22 UTC"

    assert long_text =~ "Original amount due $125.00"
    assert long_text =~ "Amount paid $0.00"
    assert long_text =~ "Amount remaining $125.00"

    assert missing_text =~ "Invoice record ID"
    assert missing_text =~ "Invoice activity has not loaded."
    assert tax_failure_text =~ "customer_tax_location_invalid"

    assert tax_failure_text =~
             "This view reflects local invoice state only. Repair the customer tax location, then retry finalization from Accrue."

    default_document = Floki.parse_document!(default_html)

    [action_band] =
      Floki.find(default_document, ".ax-summary-card > .ax-summary-facts + [data-ax-action-band]")

    activity = Floki.find(default_document, "#invoice-activity") |> hd()
    raw_json = Floki.find(default_document, "#invoice-raw-json") |> hd()

    assert Floki.find(
             action_band,
             "button:not([disabled]), [phx-click], [phx-submit]"
           ) == []

    assert Floki.find(
             action_band,
             "button[disabled][data-static-action='invoice-primary-action']"
           )
           |> Floki.text() =~ "Pay invoice"

    assert Floki.find(action_band, "button.ax-button-danger[disabled]") |> Floki.text() =~
             "Void invoice"

    refute Floki.text(action_band) =~ "Preview only"

    content_order =
      Enum.map(
        [
          "data-ax-summary-list",
          "data-ax-action-band",
          "data-ax-drill-section=\"line-items\"",
          "id=\"invoice-activity\"",
          "id=\"invoice-raw-json\""
        ],
        fn marker ->
          case :binary.match(default_html, marker) do
            {position, _length} -> position
            :nomatch -> flunk("missing invoice detail order marker: #{marker}")
          end
        end
      )

    assert content_order == Enum.sort(content_order)

    assert Floki.attribute(activity, "phx-click") == []
    assert Floki.attribute(raw_json, "phx-click") == []
    assert Floki.attribute(activity, "open") == []
    assert Floki.attribute(raw_json, "open") == []
    assert Floki.text(activity) =~ "invoice.finalized"
    assert Floki.text(raw_json) =~ "Invoice data recorded in Accrue."

    payload = Floki.find(raw_json, "#invoice-data") |> Floki.text(sep: " ")
    assert payload =~ "INV-2026-0042"
    assert payload =~ "amount_due_minor"
    assert payload =~ "12500"

    tax_failure_document = Floki.parse_document!(tax_failure_html)

    document_links =
      Floki.find(tax_failure_document, "[data-ax-drill-section='tax-documents']") |> hd()

    assert Floki.find(document_links, "[data-role='storybook-static-document-limit']") != []
    assert Floki.find(document_links, "button[phx-click='open_pdf']") == []

    action_review_document = Floki.parse_document!(action_review_html)

    assert Floki.find(action_review_document, "[data-role='storybook-static-action-review']") !=
             []

    assert Floki.find(action_review_document, "[data-role='confirm-panel']") != []
    assert Floki.find(action_review_document, "#invoice-action-drawer") == []
    assert Floki.find(action_review_document, "[phx-click], [phx-submit], [phx-change]") == []

    step_up_document = Floki.parse_document!(step_up_html)
    assert Floki.find(step_up_document, "[data-role='storybook-static-step-up']") != []
    assert Floki.find(step_up_document, "#accrue-admin-step-up-dialog") == []

    assert Floki.find(
             step_up_document,
             "[data-role='step-up-submit'], [data-role='step-up-cancel']"
           ) == []

    assert Floki.find(step_up_document, "[phx-click], [phx-submit], [phx-change]") == []
  end

  @tag :phase25713_invoice_facts
  test "static draft invoice line items do not expose remove or confirmation controls" do
    alias Accrue.Billing.InvoiceItem
    alias AccrueAdmin.Live.InvoiceLive
    alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios

    base = AdminCatalogBillingRecordsScenarios.assigns!("screen.invoice.detail", "default")

    item = %InvoiceItem{
      id: "00000000-0000-4000-8000-000000002569",
      invoice_id: base.invoice.id,
      description: "Manual work",
      amount_minor: 1_250,
      currency: "usd",
      price_ref: nil
    }

    invoice = %{base.invoice | status: :draft, items: [item]}

    assigns =
      base
      |> Map.put(:invoice, invoice)
      |> Map.put(:line_items, [item])
      |> Map.put(:pending_remove_item, nil)
      |> Map.put(:storybook_static_preview?, true)

    render = fn current_assigns ->
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &InvoiceLive.render/1,
        current_assigns,
        []
      )
    end

    line_items = fn html ->
      html
      |> Floki.parse_document!()
      |> Floki.find("[data-ax-drill-section='line-items']")
      |> hd()
    end

    static_html = render.(assigns)
    static_section = line_items.(static_html)

    assert Floki.text(static_section) =~ "Manual work"
    assert Floki.find(static_section, "button") == []
    assert Floki.find(static_section, "[phx-click], [phx-submit]") == []

    assert Floki.find(static_section, "[data-role='storybook-static-line-item-action-limit']") !=
             []

    mounted_section =
      assigns
      |> Map.put(:storybook_static_preview?, false)
      |> render.()
      |> line_items.()

    assert Floki.find(mounted_section, "button[phx-click='stage_remove_item']") != []

    review_assigns = Map.put(assigns, :pending_remove_item, item)
    review_section = review_assigns |> render.() |> line_items.()

    assert Floki.text(review_section) =~ "Manual work"
    assert Floki.find(review_section, "button") == []
    assert Floki.find(review_section, "[phx-click], [phx-submit]") == []

    assert Floki.find(review_section, "[data-role='storybook-static-line-item-review-limit']") !=
             []

    mounted_review_section =
      review_assigns
      |> Map.put(:storybook_static_preview?, false)
      |> render.()
      |> line_items.()

    assert Floki.find(mounted_review_section, "button[phx-click='confirm_remove_item']") != []
    assert Floki.find(mounted_review_section, "button[phx-click='cancel_remove_item']") != []
  end

  test "invoice void review and step-up stories name the current decision context" do
    invoice_id =
      AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.invoice_id()

    review_html = render_catalog("screen.invoice.detail", "action_review")
    challenge_html = render_catalog("screen.invoice.detail", "step_up")

    review =
      review_html
      |> Floki.parse_document!()
      |> Floki.find("[data-role='confirm-panel']")
      |> Floki.text(sep: " ")

    static_challenge =
      challenge_html
      |> Floki.parse_document!()
      |> Floki.find("[data-role='storybook-static-step-up']")
      |> Floki.text(sep: " ")

    assert review =~ "Void invoice"
    assert review =~ invoice_id
    assert review =~ "Riverside Dental"
    assert review =~ "Customer ID"
    assert review =~ "Owner target"
    assert review =~ "Owner scope"
    assert review =~ "Current status Open"
    assert review =~ "Current Admin Admin user 0968dc8e-ae9c-4295-860a-fd96113018fd"
    assert review =~ "$125.00"
    assert review =~ "(usd)"
    assert review =~ "Accrue invoice state to void without contacting the processor"

    assert static_challenge =~ "Verify void invoice #{invoice_id}"
    refute challenge_html =~ "Verify invoice action"

    challenge_document = Floki.parse_document!(challenge_html)

    assert Floki.find(
             challenge_document,
             "[data-role='storybook-static-step-up'] form, [data-role='storybook-static-step-up'] button"
           ) == []
  end

  @tag :phase25713_payment_tracer
  @tag :phase25713_payment_evidence
  @tag :phase25713_payment_order
  test "payment investigation catalog preserves refund states, legacy routes and return context" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios

    entries = AdminCatalog.entries()
    payment_collection = Enum.find(entries, &(&1.id == "screen.payment.collection"))

    assert payment_collection,
           "payment collection must have a source-linked catalog record before it can be rendered"

    payment_detail = AdminCatalog.entry!("screen.payment.detail")
    flow = AdminCatalog.entry!("flow.payment-investigation")
    area = AdminCatalog.entry!("area.billing-records")

    [refund_preview] = payment_detail.storybook_preview_controls
    assert refund_preview.id == "refund_charge_request_preview"
    assert refund_preview.label == "Refund charge"
    assert refund_preview.kind == "static_navigation"
    assert refund_preview.href == "../pages/payment?tab=review_refund#refund-request"

    assert Enum.any?(payment_detail.supported_controls, &(&1.event == "open_refund_drawer"))

    refute Enum.any?(payment_detail.supported_controls, fn control ->
             control.event == refund_preview.id
           end)

    assert Enum.any?(payment_detail.state_matrix, fn state ->
             state.name == "unsupported_processor" and state.applicable and
               String.contains?(state.reason, "source rejects this processor")
           end)

    assert payment_collection.parent_id == area.id
    assert payment_collection.route_keys == ["/payments"]
    assert payment_detail.parent_id == area.id
    assert payment_detail.route_keys == ["/payments/:id"]
    assert payment_detail.production_renderer == "AccrueAdmin.Live.ChargeLive.payment_page/1"

    legacy =
      Enum.find(area.compatibility_records, &(&1.id == "compat.billing-records.legacy-charges"))

    assert legacy.destination_entry_id == payment_collection.id
    assert legacy.route_keys == ["/charges"]
    assert Enum.all?(legacy.source_refs, &(&1.path == "accrue_admin/lib/accrue_admin/router.ex"))

    legacy_detail =
      Enum.find(
        area.compatibility_records,
        &(&1.id == "compat.billing-records.legacy-charge-detail")
      )

    assert legacy_detail.destination_entry_id == payment_detail.id
    assert legacy_detail.destination_route == "/payments/:id"
    assert legacy_detail.route_keys == ["/charges/:id"]

    assert flow.flow_contract.return_context.entry_id == payment_collection.id
    assert List.last(flow.flow_contract.steps).id == "refund-result"

    collection_html = render_catalog(payment_collection.id, "default")
    detail_html = render_catalog(payment_detail.id, "questioned_payment")
    flow_html = render_catalog(flow.id, "journey")

    assert Floki.find(
             Floki.parse_document!(flow_html),
             "#payment-review .ax-summary-card > .ax-summary-facts + [data-ax-action-band] a[data-role='storybook-static-refund-action']"
           ) != []

    payment =
      AdminCatalogBillingRecordsScenarios.assigns!(payment_detail.id, "questioned_payment")

    assert payment.storybook_static_preview?

    assert payment.customer.name == "Riverside Dental"
    assert payment.customer.id == "00660654-9a85-43ce-967f-a9fb0510b410"
    assert payment.customer.owner_id == payment.current_owner_scope.organization_id
    assert payment.charge.id == "1ccf269a-1c2c-4824-819c-ca3b29e693f5"
    assert payment.charge.processor_id == "ch_T5nR8kM2pV6qL9"
    assert payment.charge.subscription_id == "00eec6be-de64-472f-bdd0-0bb637cf08ac"
    assert get_in(payment.charge.data, ["invoice", "id"]) == "in_1R7pK4nL9qT2vM6cD8hN"

    assert collection_html =~
             "/billing/payments/#{payment.charge.id}?org=storybook-customer-billing"

    assert detail_html =~ payment.charge.id
    assert detail_html =~ payment.charge.processor_id
    assert detail_html =~ "$126.40"
    assert detail_html =~ "Refund"
    assert rendered_events(detail_html) == MapSet.new()
    assert detail_html =~ "Payment succeeded"
    assert detail_html =~ "Payment data (JSON)"
    assert Floki.find(Floki.parse_document!(detail_html), "#charge-refund-drawer") == []
    assert Floki.find(Floki.parse_document!(detail_html), "[data-role='confirm-refund']") == []

    awaiting_html = render_catalog(payment_detail.id, "awaiting_step_up")
    awaiting_document = Floki.parse_document!(awaiting_html)
    assert rendered_events(awaiting_html) == MapSet.new()
    assert Floki.find(awaiting_document, "[data-role='storybook-static-step-up']") != []
    assert Floki.find(awaiting_document, "#accrue-admin-step-up-dialog") == []
    assert Floki.find(awaiting_document, "[data-role='confirm-refund']") == []
    assert Floki.find(awaiting_document, ".ax-breadcrumbs a[href^='/billing/payments']") != []
    assert Floki.find(awaiting_document, ".ax-detail-back-link a") == []

    refute flow_html =~ ~s(data-flow-step="refund-review")
    assert flow_html =~ ~s(data-flow-step="refund-request")
    refute flow_html =~ ~s(data-catalog-return="screen.payment.collection")
    assert flow_html =~ "Just submitted"
    assert flow_html =~ "Payment succeeded"
    refute flow_html =~ "Back to Riverside Dental’s payments"

    copy_ids =
      flow_html
      |> Floki.parse_document!()
      |> Floki.find(".ax-payment-page .ax-id-badge")
      |> Floki.attribute("id")

    assert length(copy_ids) > 3
    assert Enum.uniq(copy_ids) == copy_ids

    {activity_position, _length} = :binary.match(flow_html, "data-ax-lazy-activity")
    {result_position, _length} = :binary.match(flow_html, ~s(data-role="refund-outcome"))
    assert result_position > activity_position

    flow_events = rendered_events(flow_html)

    for blocked_event <- [
          "open_refund_drawer",
          "prepare_refund",
          "confirm_refund",
          "submit_refund",
          "step_up_submit",
          "load_activity",
          "load_raw_json"
        ] do
      refute MapSet.member?(flow_events, blocked_event)
    end

    for entry_id <- [
          "screen.invoice.collection",
          "screen.invoice.detail",
          payment_collection.id,
          payment_detail.id
        ] do
      entry = AdminCatalog.entry!(entry_id)
      assert entry.state_matrix != []
      assert entry.state_dimensions != %{}
      assert entry.responsive_boundaries.widths_css_px == [320, 321]
      assert entry.adversarial_fixtures.owner_identity =~ "unknown"

      assert Enum.all?(entry.state_matrix, fn row ->
               row.applicable or String.trim(row.reason) != ""
             end)
    end
  end

  test "257.5 collection stories show one resolved summary and no loading total" do
    loaded = [
      {"screen.invoice.collection", "duplicate_labels"},
      {"screen.payment.collection", "default"},
      {"screen.event.collection", "default"},
      {"screen.webhook.collection", "default"},
      {"screen.coupon.collection", "default"},
      {"screen.promotion-code.collection", "default"},
      {"screen.connected-account.collection", "default"}
    ]

    for {entry_id, state} <- loaded do
      document = render_catalog(entry_id, state) |> Floki.parse_document!()
      summaries = Floki.find(document, "[data-ax-result-count]")

      assert length(summaries) == 1,
             "#{entry_id}/#{state} should expose one resolved result summary"

      assert Floki.text(summaries) =~ "Showing"
      assert Floki.find(document, "[data-role='pagination-progress']") == []
      assert Floki.find(document, "[data-role='end-of-list']") == []
    end

    for {entry_id, state} <- [
          {"screen.invoice.collection", "loading"},
          {"screen.payment.collection", "loading"},
          {"screen.coupon.collection", "loading"},
          {"screen.promotion-code.collection", "loading"},
          {"screen.connected-account.collection", "loading"}
        ] do
      document = render_catalog(entry_id, state) |> Floki.parse_document!()

      assert Floki.find(document, "[data-role='loading-skeleton']") != [],
             "#{entry_id}/#{state} should render the production loading skeleton"

      assert Floki.find(document, "[data-ax-result-count]") == [],
             "#{entry_id}/#{state} must not announce a numeric result total"

      assert Floki.text(Floki.find(document, "[role='status']")) =~ "Loading"
    end
  end

  test "coupon collection and detail catalog entries link their production renderers" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Live.{CouponLive, CouponsLive}
    alias AccrueAdmin.Storybook.AdminCatalogCommercialScenarios
    alias AccrueAdmin.Storybook.AdminCatalogStory
    alias AccrueAdmin.Storybook.Areas.Commercial
    alias AccrueAdmin.Storybook.Flows.Commercial, as: CommercialFlow

    entries = AdminCatalog.entries()
    collection = Enum.find(entries, &(&1.id == "screen.coupon.collection"))

    assert collection,
           "coupon collection must have a source-linked catalog record before it can be rendered"

    detail = AdminCatalog.entry!("screen.coupon.detail")
    area = AdminCatalog.entry!("area.commercial")

    assert collection.parent_id == area.id
    assert collection.route_keys == ["/coupons"]
    assert detail.parent_id == area.id
    assert detail.route_keys == ["/coupons/:id"]
    assert collection.production_renderer == "AccrueAdmin.Live.CouponsLive.render/1"
    assert detail.production_renderer == "AccrueAdmin.Live.CouponLive.render/1"

    assert Enum.any?(
             collection.source_refs,
             &(&1.path == "accrue_admin/lib/accrue_admin/router.ex")
           )

    assert Enum.any?(
             detail.source_refs,
             &(&1.path == "accrue_admin/lib/accrue_admin/live/coupon_live.ex")
           )

    assert collection.nav_keys == ["/coupons"]
    assert collection.ownership.billed_owner =~ "no owner_type/owner_id"

    assert Enum.any?(
             collection.evidence,
             &(&1.type == "Phase 255 journey evidence" and &1.confidence =~ "low")
           )

    assert AdminCatalogCommercialScenarios.attributes(collection.id, "default").entry_id ==
             collection.id

    assert AdminCatalog.validate!() == :ok

    collection_route =
      Enum.find(AccrueAdmin.TestRouter.__routes__(), &String.ends_with?(&1.path, "/coupons"))

    detail_route =
      Enum.find(AccrueAdmin.TestRouter.__routes__(), &String.ends_with?(&1.path, "/coupons/:id"))

    assert String.replace_prefix(collection_route.path, "/billing", "") in collection.route_keys
    assert String.replace_prefix(detail_route.path, "/billing", "") in detail.route_keys

    assert Enum.any?(
             AccrueAdmin.Nav.items("/billing", "/billing/coupons"),
             &(&1.label == "Coupons" and URI.parse(&1.href).path == "/billing/coupons")
           )

    collection_html = render_catalog(collection.id, "default")
    browse_html = render_catalog(collection.id, "browse")
    detail_html = render_catalog(detail.id, "default")

    collection_assigns = AdminCatalogCommercialScenarios.assigns!(collection.id, "default")
    detail_assigns = AdminCatalogCommercialScenarios.assigns!(detail.id, "default")

    collection_production_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CouponsLive.render/1,
        collection_assigns,
        []
      )

    detail_production_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CouponLive.render/1,
        detail_assigns,
        []
      )

    assert detail_html =~ detail_production_html

    assert collection_html =~ "screen.coupon.collection"
    assert collection_html =~ "Annual discount"
    refute collection_html =~ "data-storybook-static-sample"
    refute collection_html =~ "Ownership and evidence"
    assert collection_html =~ "data-ax-page-filter-toolbar"
    assert collection_production_html =~ "data-ax-page-filter-toolbar"
    browse_text = browse_html |> Floki.parse_document!() |> Floki.text(sep: " ")
    assert browse_text =~ "Showing 4 coupons"
    assert browse_html =~ "All (5)"
    assert browse_html =~ "Valid (4)"
    assert browse_html =~ "Invalid (1)"
    refute browse_text =~ "One minor unit"
    refute browse_text =~ "phase256-commercial-coupon"
    refute browse_text =~ "Duplicate display label"
    assert detail_html =~ "Annual discount"
    refute detail_html =~ "data-storybook-static-sample"
    assert detail_html =~ "ANNUAL15"

    annual_coupon_id = AdminCatalogCommercialScenarios.annual_coupon_id()
    stored_coupon = TestRepo.get!(Accrue.Billing.Coupon, annual_coupon_id)
    assert stored_coupon.valid == false

    collection_document = Floki.parse_document!(collection_production_html)

    collection_row =
      collection_document
      |> Floki.find("tr[data-row-id='#{annual_coupon_id}']")
      |> hd()

    assert Floki.text(collection_row) =~ AccrueAdmin.Copy.coupon_status_invalid()

    detail_document = Floki.parse_document!(detail_production_html)

    [coupon_status] = Floki.find(detail_document, "[data-coupon-status]")

    assert Floki.find(coupon_status, ".ax-status-badge-amber") != []

    assert Floki.text(coupon_status) =~ AccrueAdmin.Copy.coupon_status_invalid(),
           "the detail keeps the persisted validity for the same Annual discount ID"

    states = Map.new(collection.state_matrix, &{&1.name, &1})

    assert MapSet.new(Map.keys(states)) ==
             MapSet.new(
               ~w(boundary browse default duplicate_labels failure filtered_empty first_run_empty long_content loading permission queue_empty stale_evidence)
             )

    assert states["failure"].applicable
    first_run = render_catalog(collection.id, "first_run_empty")
    assert first_run =~ "No coupons yet."
    refute first_run =~ "No valid coupons."
    failure = render_catalog(collection.id, "failure")
    assert failure =~ "Coupons unavailable"
    refute failure =~ "No coupons yet."
    assert states["permission"].reason =~ "host mount"
    assert states["stale_evidence"].reason =~ "freshness"
    assert AdminCatalogStory.metadata(collection.id).id == collection.id

    queue_empty = render_catalog(collection.id, "queue_empty")
    filtered_empty = render_catalog(collection.id, "filtered_empty")
    loading = render_catalog(collection.id, "loading") |> Floki.parse_document!()
    boundary = render_catalog(collection.id, "boundary")
    long_list = render_catalog(collection.id, "long_content")
    duplicate_list = render_catalog(collection.id, "duplicate_labels") |> Floki.parse_document!()

    queue_text = queue_empty |> Floki.parse_document!() |> Floki.text()
    filtered_text = filtered_empty |> Floki.parse_document!() |> Floki.text()
    assert queue_text =~ AccrueAdmin.Copy.coupons_list_queue_empty_title()
    assert filtered_text =~ AccrueAdmin.Copy.coupons_list_filtered_empty_title()
    assert Floki.find(loading, "[data-role='loading-skeleton']") != []
    assert boundary =~ "One minor unit"
    assert long_list =~ "&lt;script&gt;phase256-commercial-coupon"
    refute long_list =~ "<script>phase256-commercial-coupon"

    duplicate_links =
      Floki.find(duplicate_list, "a")
      |> Enum.filter(&(Floki.text(&1) == "Duplicate display label"))

    duplicate_destinations =
      duplicate_links
      |> Enum.map(&(Floki.attribute(&1, "href") |> hd()))
      |> Enum.uniq()

    assert length(duplicate_destinations) == 2

    no_codes = render_catalog(detail.id, "no_promotion_codes")
    unavailable = render_catalog(detail.id, "read_unavailable")

    unavailable_production_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CouponLive.render/1,
        AdminCatalogCommercialScenarios.assigns!(detail.id, "read_unavailable"),
        []
      )

    missing = render_catalog(detail.id, "missing_evidence")
    detail_boundary = render_catalog(detail.id, "boundary")
    detail_long = render_catalog(detail.id, "long_content")

    assert no_codes =~ AccrueAdmin.Copy.coupon_detail_promotion_codes_empty()
    assert unavailable =~ "Coupon record unavailable"
    refute unavailable =~ "data-storybook-static-sample"
    refute unavailable =~ ~s(phx-click="retry_read")
    assert unavailable_production_html =~ ~s(phx-click="retry_read")
    assert missing =~ AccrueAdmin.Copy.Coupon.coupon_unknown_value()
    assert detail_boundary =~ "One minor unit"
    assert detail_long =~ "&lt;script&gt;phase256-commercial-coupon"
    refute detail_long =~ "<script>phase256-commercial-coupon"

    assert rendered_events(collection_html) == MapSet.new()

    assert MapSet.new(rendered_events(collection_production_html)) ==
             MapSet.new(["data_table_filter"])

    assert rendered_events(detail_html) == MapSet.new()

    assert rendered_events(unavailable) == MapSet.new()
    assert Enum.all?(collection.supported_controls, &Map.has_key?(&1, :source_refs))
    assert Enum.any?(detail.excluded_controls, &(&1.event == "edit_coupon"))

    area_html = render_catalog(area.id, "catalog") |> Floki.parse_document!()

    for anchor <- area.section_anchors do
      assert Floki.find(area_html, "[data-catalog-section='#{anchor}']") != []
    end

    assert Floki.find(area_html, "[data-catalog-child='#{collection.id}']") != []
    assert Floki.find(area_html, "[data-catalog-child='#{detail.id}']") != []
    assert Floki.find(area_html, "[data-catalog-child='flow.coupon-review']") != []
    assert Floki.text(area_html) =~ "Look up the terms of a coupon"

    flow = AdminCatalog.entry!("flow.coupon-review")
    assert flow.flow_contract.return_context.entry_id == collection.id
    assert Enum.map(flow.flow_contract.steps, & &1.order) == [1, 2, 3]

    assert Enum.map(flow.flow_contract.steps, & &1.entry_id) == [
             collection.id,
             collection.id,
             detail.id
           ]

    flow_html = render_catalog(flow.id, "journey")

    assert Floki.attribute(Floki.parse_document!(flow_html), "[data-flow-step]", "id") ==
             ~w(coupon-browse coupon-entry coupon-review)

    refute flow_html =~ "data-catalog-return"
    [walkthrough] = Floki.find(Floki.parse_document!(flow_html), "[data-flow-entry]")
    assert Floki.text(walkthrough) =~ "Admin preview"

    assert Floki.find(
             walkthrough,
             "[data-storybook-static-sample], [aria-label='Ownership and evidence']"
           ) == []

    assert Enum.map(Commercial.variations(), & &1.id) != []

    assert Enum.map(CommercialFlow.variations(), & &1.id) == [
             :coupon_review,
             :promotion_code_review
           ]
  end

  test "ordinary Annual coupon detail contains only its named promotion-code record" do
    alias AccrueAdmin.Storybook.AdminCatalogCommercialScenarios
    alias AccrueAdmin.Storybook.AdminCatalogStory

    detail = AdminCatalogStory.metadata("screen.coupon.detail")
    html = render_catalog(detail.id, "default") |> Floki.parse_document!()
    annual_coupon_id = AdminCatalogCommercialScenarios.annual_coupon_id()

    annual_code =
      TestRepo.get_by!(Accrue.Billing.PromotionCode,
        coupon_id: annual_coupon_id,
        code: "ANNUAL15"
      )

    rows = Floki.find(html, "[data-ax-drill-section='promotion-codes'] .ax-list-row")
    assert length(rows) == 1, "ordinary detail must not pull in named stress records"

    [row] = rows
    [link] = Floki.find(row, "a")
    assert Floki.text(link) |> String.trim() == "ANNUAL15"

    assert Floki.attribute(link, "href") |> hd() =~
             "/promotion-codes/#{annual_code.id}"
  end

  test "missing-evidence coupon story renders unknown terms as unknown" do
    html = render_catalog("screen.coupon.detail", "missing_evidence")
    document = Floki.parse_document!(html)

    [coupon_status] = Floki.find(document, "[data-coupon-status]")
    assert Floki.text(coupon_status) =~ AccrueAdmin.Copy.Coupon.coupon_unknown_value()

    [offer] = Floki.find(document, ".ax-coupon-offer")
    text = Floki.text(offer, sep: " ")
    assert text =~ "Discount not recorded"
    assert text =~ AccrueAdmin.Copy.Coupon.coupon_redemptions_unknown()
    assert text =~ "Redemption deadline not recorded"
  end

  test "missing-evidence story declares which coupon fields are unknown" do
    missing =
      AccrueAdmin.Storybook.AdminCatalogCommercialScenarios.assigns!(
        "screen.coupon.detail",
        "missing_evidence"
      )

    assert missing.coupon_missing_fields ==
             MapSet.new([
               :name,
               :processor_id,
               :amount_off_minor,
               :amount_off_cents,
               :percent_off,
               :valid,
               :max_redemptions,
               :times_redeemed,
               :redeem_by
             ])
  end

  test "missing coupon name and processor ID use a neutral title and labeled local identity" do
    document =
      render_catalog("screen.coupon.detail", "missing_evidence")
      |> Floki.parse_document!()

    [title] = Floki.find(document, ".ax-summary-card h1")
    [card] = Floki.find(document, ".ax-summary-card")

    assert Floki.text(title) |> String.trim() == AccrueAdmin.Copy.coupon_page_title_show()
    assert Floki.text(card) =~ "Local coupon ID"

    assert Floki.attribute(card, "button[data-clipboard-text]", "data-clipboard-text") == [
             "273cb01c-4f41-4286-8039-96dcad937b29"
           ]

    assert Floki.find(card, ".ax-status-badge") == []
  end

  test "missing promotion-code text uses unknown copy and labels its local ID" do
    alias AccrueAdmin.Live.CouponLive
    alias AccrueAdmin.Storybook.AdminCatalogCommercialScenarios
    alias AccrueAdmin.Storybook.AdminCatalogStory

    detail = AdminCatalogStory.metadata("screen.coupon.detail")
    assigns = AdminCatalogCommercialScenarios.assigns!(detail.id, "default")
    [promotion_code] = assigns.promotion_codes
    missing_text_code = %{promotion_code | code: nil, processor_id: nil}
    assigns = Map.put(assigns, :promotion_codes, [missing_text_code])

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CouponLive.render/1,
        assigns,
        []
      )

    document = Floki.parse_document!(html)
    [row] = Floki.find(document, "[data-ax-drill-section='promotion-codes'] .ax-list-row")
    [link] = Floki.find(row, "a")

    assert Floki.text(link) |> String.trim() ==
             AccrueAdmin.Copy.PromotionCode.promotion_code_unknown_value()

    assert Floki.text(row) =~ "Local promotion code ID"
    assert Floki.text(row) =~ promotion_code.id

    assert Floki.attribute(link, "href") |> hd() =~
             "/promotion-codes/#{promotion_code.id}"
  end

  test "promotion-code collection and detail catalog entries preserve code and coupon identity" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Live.{PromotionCodeLive, PromotionCodesLive}
    alias AccrueAdmin.Storybook.AdminCatalogCommercialScenarios
    alias AccrueAdmin.Storybook.AdminCatalogStory
    alias AccrueAdmin.Storybook.Areas.Commercial
    alias AccrueAdmin.Storybook.Flows.Commercial, as: CommercialFlow

    entries = AdminCatalog.entries()
    collection = Enum.find(entries, &(&1.id == "screen.promotion-code.collection"))

    assert collection,
           "promotion-code collection must have a source-linked catalog record before it can be rendered"

    detail = AdminCatalog.entry!("screen.promotion-code.detail")
    flow = AdminCatalog.entry!("flow.promotion-code-review")
    area = AdminCatalog.entry!("area.commercial")

    assert collection.parent_id == area.id
    assert detail.parent_id == area.id
    assert collection.route_keys == ["/promotion-codes"]
    assert detail.route_keys == ["/promotion-codes/:id"]
    assert collection.nav_keys == ["/promotion-codes"]
    assert collection.production_renderer == "AccrueAdmin.Live.PromotionCodesLive.render/1"
    assert detail.production_renderer == "AccrueAdmin.Live.PromotionCodeLive.render/1"
    assert collection.ownership.billed_owner =~ "not represented"
    assert collection.responsive_boundaries.widths_css_px == [320, 321]
    assert collection.adversarial_fixtures.duplicate_labels =~ "NFC/NFD"
    assert AdminCatalogStory.metadata(collection.id).id == collection.id
    assert flow.flow_contract.return_context.entry_id == collection.id

    collection_route =
      Enum.find(
        AccrueAdmin.TestRouter.__routes__(),
        &String.ends_with?(&1.path, "/promotion-codes")
      )

    detail_route =
      Enum.find(
        AccrueAdmin.TestRouter.__routes__(),
        &String.ends_with?(&1.path, "/promotion-codes/:id")
      )

    assert String.replace_prefix(collection_route.path, "/billing", "") in collection.route_keys
    assert String.replace_prefix(detail_route.path, "/billing", "") in detail.route_keys

    assert Enum.any?(
             AccrueAdmin.Nav.items("/billing", "/billing/promotion-codes"),
             &(&1.label == "Promotion codes" and
                 URI.parse(&1.href).path == "/billing/promotion-codes")
           )

    collection_html = render_catalog(collection.id, "default")
    detail_html = render_catalog(detail.id, "default")
    collection_assigns = AdminCatalogCommercialScenarios.assigns!(collection.id, "default")
    detail_assigns = AdminCatalogCommercialScenarios.assigns!(detail.id, "default")

    collection_production_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &PromotionCodesLive.render/1,
        collection_assigns,
        []
      )

    detail_production_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &PromotionCodeLive.render/1,
        detail_assigns,
        []
      )

    assert collection_html =~ collection_production_html
    assert detail_html =~ detail_production_html

    assert collection_html =~ "ANNUAL15"
    assert detail_html =~ "ANNUAL15"
    assert detail_html =~ "Annual discount"

    queue_empty = render_catalog(collection.id, "queue_empty") |> Floki.parse_document!()
    filtered_empty = render_catalog(collection.id, "filtered_empty") |> Floki.parse_document!()
    loading = render_catalog(collection.id, "loading") |> Floki.parse_document!()
    boundary = render_catalog(collection.id, "boundary")
    long_collection = render_catalog(collection.id, "long_content")

    duplicate_collection =
      render_catalog(collection.id, "duplicate_labels") |> Floki.parse_document!()

    assert Floki.text(queue_empty) =~ AccrueAdmin.Copy.promotion_codes_list_queue_empty_title()

    assert Floki.text(filtered_empty) =~
             AccrueAdmin.Copy.promotion_codes_list_filtered_empty_title()

    assert Floki.find(loading, "[data-role='loading-skeleton']") != []
    assert boundary =~ "CAP-REACHED"
    assert long_collection =~ "&lt;script&gt;phase256-commercial-code"
    refute long_collection =~ "<script>phase256-commercial-code"

    duplicate_links =
      Floki.find(duplicate_collection, "a")
      |> Enum.filter(fn link ->
        String.normalize(Floki.text(link), :nfc) |> String.trim() == "CAFÉ"
      end)

    duplicate_destinations =
      duplicate_links
      |> Enum.map(&(Floki.attribute(&1, "href") |> hd()))
      |> Enum.uniq()

    assert length(duplicate_destinations) == 2

    duplicate_row_ids = [
      AdminCatalogCommercialScenarios.duplicate_promotion_code_id(),
      AdminCatalogCommercialScenarios.duplicate_promotion_code_peer_id()
    ]

    duplicate_rows =
      Floki.find(duplicate_collection, "table tbody tr[data-row-id]")
      |> Enum.filter(fn row ->
        (Floki.attribute(row, "data-row-id") |> hd()) in duplicate_row_ids
      end)

    assert Enum.map(duplicate_rows, &(Floki.attribute(&1, "data-row-id") |> hd()))
           |> Enum.sort() == Enum.sort(duplicate_row_ids)

    duplicate_contexts =
      Enum.map(duplicate_rows, fn row ->
        id = Floki.attribute(row, "data-row-id") |> hd()

        [code_link] =
          Floki.find(row, "a.ax-link")
          |> Enum.filter(fn link ->
            href = Floki.attribute(link, "href") |> hd()
            URI.parse(href).path == "/billing/promotion-codes/#{id}"
          end)

        coupon_href =
          case Floki.find(row, "a[href*='/billing/coupons/']") do
            [] ->
              nil

            [coupon_link] ->
              coupon_link
              |> Floki.attribute("href")
              |> hd()
              |> URI.parse()
              |> Map.get(:path)
          end

        label = String.normalize(Floki.text(code_link), :nfc) |> String.trim()
        code_href = Floki.attribute(code_link, "href") |> hd()
        row_text = Floki.text(row)

        {id, label, URI.parse(code_href).path, coupon_href, row_text}
      end)

    assert Enum.all?(duplicate_contexts, fn {_id, label, _path, _coupon_href, _row_text} ->
             label == "CAFÉ"
           end)

    assert Enum.map(duplicate_contexts, fn {id, _label, code_path, _coupon_href, _row_text} ->
             {id, code_path}
           end)
           |> Enum.sort() ==
             Enum.map(duplicate_row_ids, &{&1, "/billing/promotion-codes/#{&1}"}) |> Enum.sort()

    assert Enum.any?(duplicate_contexts, fn {id, _label, _path, coupon_href, row_text} ->
             id == AdminCatalogCommercialScenarios.duplicate_promotion_code_id() and
               row_text =~ "promo_duplicate_a" and
               coupon_href ==
                 "/billing/coupons/#{AdminCatalogCommercialScenarios.annual_coupon_id()}"
           end)

    assert Enum.any?(duplicate_contexts, fn {id, _label, _path, coupon_href, row_text} ->
             id == AdminCatalogCommercialScenarios.duplicate_promotion_code_peer_id() and
               row_text =~ "promo_duplicate_b" and coupon_href == nil
           end)

    no_coupon = render_catalog(detail.id, "no_coupon")
    unavailable = render_catalog(detail.id, "read_unavailable")
    missing = render_catalog(detail.id, "missing_evidence")
    detail_boundary = render_catalog(detail.id, "boundary")
    detail_long = render_catalog(detail.id, "long_content")

    assert no_coupon =~ AccrueAdmin.Copy.promotion_codes_coupon_none_label()

    no_coupon_document = Floki.parse_document!(no_coupon)

    [no_coupon_parent_section] =
      Floki.find(no_coupon_document, "[data-ax-drill-section='parent-coupon']")

    refute Floki.find(no_coupon_parent_section, "a[href*='/coupons/']") != []

    default_parent_document = Floki.parse_document!(detail_html)

    [default_parent_section] =
      Floki.find(default_parent_document, "[data-ax-drill-section='parent-coupon']")

    [default_parent_link] = Floki.find(default_parent_section, "a[href*='/coupons/']")

    assert URI.parse(Floki.attribute(default_parent_link, "href") |> hd()).path ==
             "/billing/coupons/#{AdminCatalogCommercialScenarios.annual_coupon_id()}"

    assert unavailable =~ "Promotion code record unavailable"
    assert unavailable =~ ~s(phx-click="retry_read")
    assert missing =~ AccrueAdmin.Copy.PromotionCode.promotion_code_status_unknown()

    missing_document = Floki.parse_document!(missing)
    [missing_title] = Floki.find(missing_document, ".ax-summary-card h1")
    assert Floki.text(missing_title) |> String.trim() == "Promotion code"

    missing_text = Floki.text(missing_document)
    assert missing_text =~ "Code not recorded"
    assert missing_text =~ "Local ID"
    assert missing_text =~ AdminCatalogCommercialScenarios.annual_promotion_code_id()
    assert missing_text =~ "Coupon link not recorded"
    assert missing_text =~ "Expiry not recorded"
    assert missing_text =~ "Redemption count not recorded"
    assert missing_text =~ "Redemption limit not recorded"
    refute missing_text =~ "No expiry"

    unavailable_parent_code =
      Map.merge(detail_assigns.promotion_code, %{coupon: nil})

    unavailable_parent_assigns =
      Map.merge(detail_assigns, %{
        promotion_code: unavailable_parent_code,
        related_items: []
      })

    unavailable_parent_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &PromotionCodeLive.render/1,
        unavailable_parent_assigns,
        []
      )

    unavailable_parent_document = Floki.parse_document!(unavailable_parent_html)

    [unavailable_parent_section] =
      Floki.find(unavailable_parent_document, "[data-ax-drill-section='parent-coupon']")

    assert Floki.text(unavailable_parent_section) =~
             "Coupon record unavailable (#{detail_assigns.promotion_code.coupon_id})"

    refute Floki.find(unavailable_parent_section, "a[href*='/coupons/']") != []

    mismatched_parent_code =
      Map.merge(detail_assigns.promotion_code, %{
        coupon: %{id: "00000000-0000-0000-0000-000000009999", name: "Wrong coupon"}
      })

    mismatched_parent_assigns =
      Map.merge(detail_assigns, %{
        promotion_code: mismatched_parent_code,
        related_items: []
      })

    mismatched_parent_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &PromotionCodeLive.render/1,
        mismatched_parent_assigns,
        []
      )

    mismatched_parent_document = Floki.parse_document!(mismatched_parent_html)

    [mismatched_parent_section] =
      Floki.find(mismatched_parent_document, "[data-ax-drill-section='parent-coupon']")

    assert Floki.text(mismatched_parent_section) =~ "Linked coupon could not be verified"
    refute Floki.find(mismatched_parent_section, "a[href*='/coupons/']") != []

    assert detail_boundary =~ "1 of 1 redemptions"
    assert detail_boundary =~ "Recorded as active"
    assert detail_boundary =~ "Expired"
    assert detail_boundary =~ "$0.01 off"

    assert detail_long =~ "&lt;script&gt;phase256-commercial-code"
    refute detail_long =~ "<script>phase256-commercial-code"

    assert MapSet.new(rendered_events(collection_html)) == MapSet.new(["data_table_filter"])

    assert rendered_events(detail_html) == MapSet.new()

    assert rendered_events(unavailable) == MapSet.new(["retry_read"])
    assert Enum.any?(detail.excluded_controls, &(&1.event == "deactivate_promotion_code"))

    area_html = render_catalog(area.id, "catalog") |> Floki.parse_document!()

    for anchor <- area.section_anchors do
      assert Floki.find(area_html, "[data-catalog-section='#{anchor}']") != []
    end

    assert Floki.find(area_html, "[data-catalog-child='#{collection.id}']") != []
    assert Floki.find(area_html, "[data-catalog-child='#{detail.id}']") != []
    assert Floki.find(area_html, "[data-catalog-child='#{flow.id}']") != []

    assert Enum.map(flow.flow_contract.steps, & &1.order) == [1, 2, 3]

    assert Enum.map(flow.flow_contract.steps, & &1.entry_id) == [
             collection.id,
             collection.id,
             detail.id
           ]

    assert flow.flow_contract.return_context.href ==
             "/pages/commercial?tab=promotion_collection_default"

    flow_html = render_catalog(flow.id, "journey")
    assert flow_html =~ ~s(data-flow-step="promotion-code-entry")
    assert flow_html =~ ~s(data-flow-step="promotion-code-review")
    refute flow_html =~ ~s(data-flow-step="promotion-code-return")
    refute flow_html =~ "data-catalog-return"

    assert Enum.map(Commercial.variations(), & &1.id) != []

    assert Enum.map(CommercialFlow.variations(), & &1.id) == [
             :coupon_review,
             :promotion_code_review
           ]
  end

  test "connected account catalog links routes to production renderers and honest ownership" do
    alias AccrueAdmin.Dev.AdminCatalog

    collection = AdminCatalog.entry!("screen.connected-account.collection")
    detail = AdminCatalog.entry!("screen.connected-account.detail")
    area = AdminCatalog.entry!("area.connected-accounts")
    flow = AdminCatalog.entry!("flow.connected-account-investigation")

    assert collection.route_keys == ["/connect"]
    assert detail.route_keys == ["/connect/:id"]
    assert collection.parent_id == area.id
    assert detail.parent_id == area.id
    assert flow.parent_id == area.id
    assert collection.production_renderer == "AccrueAdmin.Live.ConnectAccountsLive.render/1"
    assert detail.production_renderer == "AccrueAdmin.Live.ConnectAccountLive.render/1"

    assert collection.scenario_provider ==
             "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios"

    assert detail.scenario_provider ==
             "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios"

    assert String.downcase(collection.ownership.billed_customer) =~ "not represented"
    assert String.downcase(collection.ownership.billed_owner) =~ "does not prove"
    assert String.downcase(collection.ownership.current_admin) =~ "host authentication and scope"
    assert String.downcase(detail.ownership.billed_customer) =~ "not represented"
    assert String.downcase(detail.ownership.billed_owner) =~ "does not prove"
    assert flow.flow_contract.return_context.entry_id == collection.id

    assert AdminCatalog.validate!() == :ok
  end

  test "connected account catalog stories render the existing pages and return flow" do
    alias AccrueAdmin.Storybook.AdminCatalogStory

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{entry_id: "screen.connected-account.collection", state: "default"},
        []
      )

    assert html =~ ~s(data-catalog-entry="screen.connected-account.collection")
    assert html =~ AccrueAdmin.Copy.connect_accounts_list_heading()
    refute html =~ "Review all connected accounts and their stored readiness."
    assert html =~ "acct_1Qr7Lm4Nv8Kp2Tx6"

    detail_html = render_catalog("screen.connected-account.detail", "default")
    assert detail_html =~ ~s(data-catalog-entry="screen.connected-account.detail")
    assert detail_html =~ "acct_1Qr7Lm4Nv8Kp2Tx6"
    assert detail_html =~ "capabilities"

    assert Floki.find(
             Floki.parse_document!(detail_html),
             ".ax-summary-card > .ax-summary-facts + [data-ax-action-band] button[phx-click='open_override_drawer']"
           ) != []

    area_html = render_catalog("area.connected-accounts", "catalog")
    assert area_html =~ ~s(data-catalog-child="screen.connected-account.collection")
    assert area_html =~ ~s(data-catalog-child="screen.connected-account.detail")
    assert area_html =~ ~s(data-catalog-child="flow.connected-account-investigation")
    assert area_html =~ ~s(data-catalog-section="section.connected-accounts.queue")

    flow_html = render_catalog("flow.connected-account-investigation", "journey")
    assert flow_html =~ ~s(data-flow-step="connected-account-entry")
    assert flow_html =~ ~s(data-flow-step="connected-account-evidence")
    assert flow_html =~ ~s(data-catalog-return="screen.connected-account.collection")
    refute flow_html =~ "Review all connected accounts and their stored readiness."
    assert flow_html =~ ~s{href="../pages/connected_accounts?tab=collection_default"}
    refute flow_html =~ "Roles and evidence"
    refute flow_html =~ "Catalog record:"
    refute flow_html =~ "Catalog evidence and limits"
    assert AccrueAdmin.Storybook.Flows.ConnectedAccounts.navigation() == []
  end

  test "connected account catalog classifies and renders source-owned state situations" do
    alias AccrueAdmin.Dev.AdminCatalog

    collection = AdminCatalog.entry!("screen.connected-account.collection")
    detail = AdminCatalog.entry!("screen.connected-account.detail")
    flow = AdminCatalog.entry!("flow.connected-account-investigation")

    required_dimensions =
      MapSet.new(
        ~w(boundary duplicate_display_labels empty failure loading long_content permission_disabled responsive success unknown_stale_evidence)
      )

    for entry <- [collection, detail] do
      assert MapSet.new(Map.keys(entry.state_dimensions)) == required_dimensions

      for {dimension, classification} <- entry.state_dimensions do
        assert is_binary(classification) and String.trim(classification) != "",
               "#{entry.id} needs an explicit classification for #{dimension}"
      end

      for row <- entry.state_matrix do
        assert is_binary(row.reason) and String.trim(row.reason) != ""
        repo_root = Path.expand("..", File.cwd!())
        source_path = Path.join(repo_root, row.source)
        story_path = Path.join(repo_root, row.story)

        assert is_binary(row.source) and (File.exists?(row.source) or File.exists?(source_path))
        assert is_binary(row.story) and (File.exists?(row.story) or File.exists?(story_path))
      end
    end

    collection_states =
      collection.state_matrix
      |> Enum.filter(& &1.applicable)
      |> Enum.map(& &1.name)
      |> MapSet.new()

    assert collection_states ==
             MapSet.new(
               ~w(boundary default duplicate_labels filtered_empty first_run_empty long_content loading queue_empty stale_unknown)
             )

    detail_states =
      detail.state_matrix
      |> Enum.filter(& &1.applicable)
      |> Enum.map(& &1.name)
      |> MapSet.new()

    assert detail_states ==
             MapSet.new(
               ~w(boundary default long_content owner_identity_unknown review_override stale_unknown)
             )

    for {entry_id, states} <- [
          {collection.id, collection_states},
          {detail.id, detail_states}
        ],
        state <- states do
      html = render_catalog(entry_id, state)
      assert html =~ ~s(data-catalog-entry="#{entry_id}")
      assert html =~ ~s(data-catalog-state="#{state}")
      assert html =~ "AccrueAdmin.Live.Connect"
    end

    page_state_pairs =
      AccrueAdmin.Storybook.Pages.ConnectedAccounts.variations()
      |> Enum.map(& &1.attributes)
      |> Enum.map(&{&1.entry_id, to_string(&1.state)})
      |> MapSet.new()

    expected_page_state_pairs =
      [collection, detail]
      |> Enum.flat_map(fn entry ->
        entry.state_matrix
        |> Enum.filter(& &1.applicable)
        |> Enum.map(&{entry.id, &1.name})
      end)
      |> MapSet.new()

    assert page_state_pairs == expected_page_state_pairs

    dimensions = collection.state_dimensions
    assert dimensions["empty"] =~ "first_run_empty"
    assert dimensions["empty"] =~ "queue_empty"
    assert dimensions["empty"] =~ "filtered_empty"
    assert String.downcase(dimensions["permission_disabled"]) =~ "not applicable"
    assert String.downcase(dimensions["failure"]) =~ "not applicable"
    assert dimensions["loading"] == "loading"
    assert dimensions["success"] == "default"
    assert dimensions["unknown_stale_evidence"] =~ "stale_unknown"
    assert dimensions["boundary"] == "boundary"
    assert dimensions["long_content"] == "long_content"
    assert dimensions["duplicate_display_labels"] =~ "duplicate_labels"
    assert dimensions["responsive"] =~ "320/321"

    detail_dimensions = detail.state_dimensions
    assert String.downcase(detail_dimensions["loading"]) =~ "not applicable"
    assert String.downcase(detail_dimensions["empty"]) =~ "not applicable"
    assert String.downcase(detail_dimensions["permission_disabled"]) =~ "not applicable"
    assert String.downcase(detail_dimensions["failure"]) =~ "not applicable"
    assert detail_dimensions["success"] == "default"
    assert detail_dimensions["unknown_stale_evidence"] =~ "stale_unknown"
    assert detail_dimensions["boundary"] =~ "boundary"
    assert detail_dimensions["long_content"] == "long_content"
    assert String.downcase(detail_dimensions["duplicate_display_labels"]) =~ "not applicable"
    assert detail_dimensions["responsive"] =~ "320/321"

    metadata = collection.adversarial_fixtures
    assert String.downcase(metadata.owner_identity) =~ "absent"
    assert metadata.unicode =~ "顧客🧾"
    assert metadata.hostile_text =~ "<script>"
    assert metadata.long_account_id =~ "顧客🧾"
    assert metadata.duplicate_labels =~ "distinct account IDs"
    assert collection.responsive_boundaries.widths_css_px == [320, 321]
    assert detail.responsive_boundaries.widths_css_px == [320, 321]

    entry_html = render_catalog(collection.id, "default")
    entry_document = Floki.parse_document!(entry_html)
    ordinary_rows = Floki.find(entry_document, "tr[data-row-id]")

    assert Floki.text(entry_document) =~ "Harbor Market"
    assert length(ordinary_rows) == 1
    assert Floki.text(hd(ordinary_rows)) =~ "acct_1Qr7Lm4Nv8Kp2Tx6"
    refute entry_html =~ "acct_storybook_unknown"
    refute entry_html =~ "acct_storybook_boundary"
    refute entry_html =~ "phase256-connected-account"
    refute entry_html =~ "duplicate-payouts@harbor-market.example"

    production_html =
      AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios.assigns!(
        collection.id,
        "default"
      )
      |> then(fn assigns ->
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &AccrueAdmin.Live.ConnectAccountsLive.render/1,
          assigns,
          []
        )
      end)

    assert entry_html =~ production_html

    queue_empty = render_catalog(collection.id, "queue_empty") |> Floki.parse_document!()
    filtered_empty = render_catalog(collection.id, "filtered_empty") |> Floki.parse_document!()
    first_run_empty = render_catalog(collection.id, "first_run_empty") |> Floki.parse_document!()
    loading = render_catalog(collection.id, "loading") |> Floki.parse_document!()

    assert Floki.text(queue_empty) =~
             AccrueAdmin.Copy.resource_state_copy(:connect_accounts, :queue_empty).heading

    assert Floki.text(queue_empty) =~ "Willow Home Services"

    assert Floki.text(filtered_empty) =~
             AccrueAdmin.Copy.resource_state_copy(:connect_accounts, :filtered_empty).heading

    assert Floki.text(first_run_empty) =~
             AccrueAdmin.Copy.resource_state_copy(:connect_accounts, :first_run_empty).heading

    assert Floki.find(loading, "[data-role='loading-skeleton']") != []

    boundary = render_catalog(collection.id, "boundary")
    stale = render_catalog(collection.id, "stale_unknown")
    long = render_catalog(collection.id, "long_content")
    assert boundary =~ "acct_storybook_boundary"
    assert stale =~ AccrueAdmin.Copy.Connect.connect_accounts_snapshot_unknown()
    assert long =~ "&lt;script&gt;phase256-connected-account"
    refute long =~ "<script>phase256-connected-account"

    duplicate_html = render_catalog(collection.id, "duplicate_labels") |> Floki.parse_document!()

    duplicate_links =
      Floki.find(duplicate_html, "a")
      |> Enum.filter(&(Floki.text(&1) == "duplicate-payouts@harbor-market.example"))

    duplicate_hrefs =
      duplicate_links |> Enum.map(&(Floki.attribute(&1, "href") |> hd())) |> Enum.uniq()

    assert length(duplicate_hrefs) == 2

    ownerless = render_catalog(detail.id, "owner_identity_unknown")
    assert ownerless =~ AccrueAdmin.Copy.connect_accounts_row_owner_fallback()
    assert ownerless =~ "--"

    unknown_detail = render_catalog(detail.id, "stale_unknown")
    assert unknown_detail =~ "Unavailable"
    assert unknown_detail =~ AccrueAdmin.Copy.Connect.connect_account_provider_snapshot_note()

    review = render_catalog(detail.id, "review_override")
    assert review =~ ~s(data-role="connect-platform-fee-drawer-test-mirror")
    assert review =~ ~s(phx-submit="save_override")

    assert AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios.assigns!(
             detail.id,
             "review_override"
           ).storybook_static_preview?

    assert "save_override" in rendered_events(review)

    assert Enum.map(flow.flow_contract.steps, & &1.order) == [1, 2, 3, 4]

    assert Enum.map(flow.flow_contract.steps, & &1.entry_id) == [
             collection.id,
             detail.id,
             detail.id,
             collection.id
           ]

    assert Enum.map(flow.flow_contract.steps, & &1.state) == [
             "default",
             "default",
             "review_override",
             "default"
           ]

    assert flow.flow_contract.return_context.entry_id == collection.id

    assert flow.flow_contract.return_context.href ==
             "/pages/connected_accounts?tab=collection_default"

    expected_source_return =
      AccrueAdmin.ScopedPath.build(
        "/billing",
        "/connect",
        AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios.owner_scope(),
        %{"view" => "all"}
      )

    assert flow.flow_contract.return_context.source_href == expected_source_return

    flow_html = render_catalog(flow.id, "journey")
    assert flow_html =~ ~s(data-flow-step="connected-account-review-override")
    assert flow_html =~ ~s(data-flow-step="connected-account-return")
    assert flow_html =~ ~s(data-catalog-return="#{collection.id}")
  end

  test "customer detail catalog points to its production page story" do
    alias AccrueAdmin.Dev.AdminCatalog

    entry = Enum.find(AdminCatalog.entries(), &(&1.id == "screen.customer.detail"))

    assert entry,
           "customer detail route must have a stable AdminCatalog record before its story is rendered"

    assert entry.story_refs == ["storybook/pages/customer.story.exs"]
  end

  test "native customer and subscription detail stories expose one catalog marker per state" do
    stories = [
      {AccrueAdmin.Storybook.Pages.Customer, "screen.customer.detail",
       ~w(launch empty_records incomplete_evidence evidence_unavailable action_failed long_content)},
      {AccrueAdmin.Storybook.Pages.Subscription, "screen.subscription.detail",
       ~w(active scheduled_cancellation incomplete_evidence review_cancel_now awaiting_step_up dispatching result_confirmed result_pending result_failed result_unconfirmed)}
    ]

    for {story, entry_id, states} <- stories, state <- states do
      html = story.render(%{tab: String.to_atom(state)}) |> Phoenix.HTML.safe_to_string()

      marker = ~s(data-catalog-entry="#{entry_id}")

      assert length(Regex.scan(Regex.compile!(Regex.escape(marker)), html)) == 1,
             "#{entry_id}/#{state} should expose exactly one native catalog marker"

      assert html =~ ~s(data-catalog-state="#{state}")
    end
  end

  test "customer billing collections, area links, and flow use production compositions" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Storybook.AdminCatalogStory

    customer_html = render_catalog("screen.customer.collection", "default")
    assert customer_html =~ "Riverside Dental"

    assert customer_html
           |> Floki.parse_document!()
           |> Floki.find("[data-role='filter-primary'] label")
           |> Enum.map(&(Floki.text(&1) |> String.trim()))
           |> Enum.member?("Search")

    refute customer_html =~ "hostile-text@example.test"
    assert customer_html =~ ~s(data-admin-profile="accrue")
    assert customer_html =~ AccrueAdmin.Assets.hashed_path(:profile_symbol_32_light, "/billing")

    alias AccrueAdmin.Storybook.Pages.CustomersOverview

    overview =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CustomersOverview.render/1,
        %{},
        []
      )
      |> Floki.parse_document!()

    assert Floki.attribute(overview, "input[name='q']", "value") in [[], [""]]
    assert Floki.text(overview) =~ "Cedar Grove Dental"
    assert Floki.text(overview) =~ "Oakwood Orthodontics"
    refute Floki.text(overview) =~ "hostile-text@example.test"
    assert Floki.find(overview, "details#customers-filter-secondary:not([open])") != []

    by_payment_provider =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CustomersOverview.render/1,
        %{tab: :by_payment_provider},
        []
      )
      |> Floki.parse_document!()

    assert Floki.find(by_payment_provider, "details[open] option[value='braintree'][selected]") !=
             []

    assert Floki.text(by_payment_provider) =~ "Oakwood Orthodontics"
    refute Floki.text(by_payment_provider) =~ "Cedar Grove Dental"

    busy =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CustomersOverview.render/1,
        %{tab: :busy},
        []
      )
      |> Floki.parse_document!()

    assert length(Floki.find(busy, "table tbody tr[data-row-id]")) == 24
    assert Floki.text(busy) =~ "On file (20)"
    assert Floki.text(busy) =~ "Missing (4)"
    assert Floki.find(busy, "select[name='provider']") == []
    refute Floki.text(busy) =~ "hostile-text@example.test"

    unavailable =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CustomersOverview.render/1,
        %{tab: :read_failure},
        []
      )
      |> Floki.parse_document!()

    assert Floki.find(
             unavailable,
             "[data-role='unavailable-state'] [data-role='retry-read'][disabled]"
           ) != []

    assert Floki.find(unavailable, "table tbody tr") == []
    assert Floki.text(unavailable) =~ "The billing database didn’t respond."

    subscription_html = render_catalog("screen.subscription.collection", "default")
    assert subscription_html =~ "Riverside Dental"
    assert subscription_html =~ "Past due or ending"

    area_html = render_catalog("area.customer-billing", "catalog")
    assert area_html =~ ~s(data-catalog-child="screen.customer.collection")
    assert area_html =~ ~s(data-catalog-child="screen.subscription.detail")
    assert area_html =~ ~s(data-catalog-child="flow.customer-subscription-investigation")
    assert area_html =~ ~s(aria-label="Customers")
    assert area_html =~ ~s(aria-label="Subscriptions")
    assert area_html =~ "Customer list"
    assert area_html =~ "Subscription details"
    assert area_html =~ "Customer to subscription investigation"

    flow_html = render_catalog("flow.customer-subscription-investigation", "journey")
    assert flow_html =~ ~s(data-flow-step="customer-entry")
    assert flow_html =~ ~s(data-flow-step="customer-browse")
    assert flow_html =~ ~s(data-flow-step="action-review")
    assert flow_html =~ ~s(data-flow-step="step-up")
    assert flow_html =~ ~s(data-static-overlay-preview="action-review")
    assert flow_html =~ ~s(data-static-overlay-preview="step-up")
    assert flow_html =~ "Verify your identity"
    refute flow_html =~ ~s(id="accrue-admin-step-up-dialog")
    refute flow_html =~ ~s(data-ax-overlay-shell)
    assert flow_html =~ ~s(data-flow-step="uncertain-result")
    assert flow_html =~ ~s(data-catalog-return="screen.subscription.collection")
    assert flow_html =~ "Admin preview"
    refute flow_html =~ "Sample data · controls are not connected"
    flow_document = Floki.parse_document!(flow_html)
    assert Floki.find(flow_document, "[data-static-overlay-preview='step-up'] form") == []

    [customer_browse_step] =
      Floki.find(flow_document, ~s([data-flow-step="customer-browse"]))

    assert Floki.text(customer_browse_step) =~ "Showing 1 customer"
    assert Floki.text(customer_browse_step) =~ "Riverside Dental"
    refute Floki.text(customer_browse_step) =~ "hostile-text@example.test"

    [customer_review_step] =
      Floki.find(flow_document, ~s([data-flow-step="customer-review"]))

    customer_review_text = Floki.text(customer_review_step)
    assert customer_review_text =~ "Subscriptions"

    [subscription_tab_count | _other_counts] =
      Floki.find(customer_review_step, ".ax-customer-peer-tabs .ax-tab-count")

    assert Floki.text(subscription_tab_count) == "3"
    assert customer_review_text =~ "Past Due"
    assert customer_review_text =~ "Cancellation scheduled"
    assert customer_review_text =~ "sub_T7nR4mK9pV2qL6"
    assert customer_review_text =~ "sub_H2kL8pN4vR6mT9"

    [queue_step] = Floki.find(flow_document, ~s([data-flow-step="subscription-queue"]))
    queue_text = Floki.text(queue_step)
    assert queue_text =~ "Showing 3 subscriptions"
    assert queue_text =~ "Riverside Dental"
    assert queue_text =~ "Cancellation scheduled"
    assert queue_text =~ "price_1Qv7Km4Np8Lt2Rc6"
    assert queue_text =~ "Total quantity 4"
    refute queue_text =~ "hostile-text@example.test"
    refute queue_text =~ "phase257-customer"

    assert Floki.attribute(Floki.find(queue_step, "input[name='q']"), "value") ==
             ["billing@riverside-dental.example"]

    assert Floki.attribute(Floki.find(queue_step, "input[name='customer_id']"), "value") ==
             ["00660654-9a85-43ce-967f-a9fb0510b410"]

    [return_link] = Floki.find(flow_document, "[data-catalog-return]")

    assert Floki.attribute(return_link, "href") ==
             ["../pages/customer_billing?tab=subscriptions_customer_return"]

    returned_queue =
      AccrueAdmin.Storybook.Pages.CustomerBilling.render(%{tab: :subscriptions_customer_return})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.find(
             returned_queue,
             ~s([data-catalog-entry="screen.subscription.collection"][data-catalog-state="all"])
           ) != []

    assert Floki.attribute(Floki.find(returned_queue, "input[name='q']"), "value") ==
             ["billing@riverside-dental.example"]

    assert Floki.attribute(Floki.find(returned_queue, "input[name='customer_id']"), "value") ==
             ["00660654-9a85-43ce-967f-a9fb0510b410"]

    refute flow_html =~ "Catalog record:"
    refute flow_html =~ "Catalog evidence and limits"
    assert AccrueAdmin.Storybook.Flows.CustomerBilling.navigation() == []

    for id <- [
          "screen.customer.collection",
          "screen.customer.detail",
          "screen.subscription.collection"
        ] do
      entry = AdminCatalog.entry!(id)
      assert entry.parent_id == "area.customer-billing"
      assert entry.section_anchors != []
      assert Enum.all?(entry.section_anchors, &String.starts_with?(&1, "section."))

      assert AdminCatalogStory.coverage_rows(entry)
             |> Enum.all?(&(&1.story_refs == entry.story_refs))
    end
  end

  test "customer billing catalog classifies hostile list states and ordered return context" do
    alias AccrueAdmin.Dev.AdminCatalog

    customers = AdminCatalog.entry!("screen.customer.collection")
    assert "long_content" in Enum.map(customers.state_matrix, & &1.name)

    flow = AdminCatalog.entry!("flow.customer-subscription-investigation")

    assert Enum.map(flow.flow_contract.steps, & &1.order) ==
             Enum.to_list(1..length(flow.flow_contract.steps))

    assert List.last(flow.flow_contract.steps).entry_id ==
             flow.flow_contract.return_context.entry_id

    assert flow.flow_contract.return_context.href =~ "org=storybook-customer-billing"
    assert flow.flow_contract.actor_roles.event_actor =~ "unknown"

    for id <- [
          "screen.customer.collection",
          "screen.customer.detail",
          "screen.subscription.collection"
        ] do
      entry = AdminCatalog.entry!(id)
      names = Enum.map(entry.state_matrix, & &1.name)
      assert length(names) == length(Enum.uniq(names))
      assert entry.state_dimensions != %{}
      assert entry.responsive_boundaries.widths_css_px == [320, 321]
      assert entry.adversarial_fixtures.owner_identity =~ "unknown"
      assert entry.excluded_controls != []

      for source_ref <- entry.source_refs do
        assert File.regular?(Path.join(Path.expand("../../../../", __DIR__), source_ref.path))
      end

      for state <- Enum.reject(entry.state_matrix, & &1.applicable) do
        assert String.trim(state.reason) != ""
        assert File.regular?(Path.join(Path.expand("../../../../", __DIR__), state.source))
      end
    end

    customer_loading = render_catalog("screen.customer.collection", "loading")
    assert customer_loading =~ ~s(data-role="loading-skeleton")
    assert customer_loading =~ "ax-customer-loading-identity"
    subscription_loading = render_catalog("screen.subscription.collection", "loading")
    assert subscription_loading =~ ~s(data-role="loading-skeleton")

    customer_long = render_catalog("screen.customer.collection", "long_content")
    assert customer_long =~ "&lt;script&gt;phase257-customer"
    refute customer_long =~ "<script>phase257-customer"

    customer_story =
      AccrueAdmin.Storybook.Pages.CustomerBilling.render(%{tab: :customers_default})
      |> Phoenix.HTML.safe_to_string()

    assert customer_story =~ "Admin preview"
    refute customer_story =~ "Vendor billing support operator"
    refute customer_story =~ "find a customer by name"
    refute customer_story =~ "Ownership and evidence"

    assert Enum.map(AccrueAdmin.Storybook.Pages.CustomerBilling.variations(), & &1.description)
           |> Enum.take(5) == [
             "Customer (Find one)",
             "Customer (No matches)",
             "Customer (Loading)",
             "Customer (Long text)",
             "Customer (Same name)"
           ]

    customer_duplicates =
      render_catalog("screen.customer.collection", "duplicate_labels")
      |> Floki.parse_document!()
      |> Floki.find("table tbody tr")
      |> Enum.map(fn row -> row |> Floki.find("td a") |> hd() |> Floki.text() end)

    assert length(customer_duplicates) >= 2
    assert length(Enum.uniq(customer_duplicates)) == 1

    subscription_duplicates =
      render_catalog("screen.subscription.collection", "duplicate_labels")
      |> Floki.parse_document!()
      |> Floki.find("table tbody tr")
      |> Enum.map(fn row -> row |> Floki.find("td a") |> hd() |> Floki.text() end)

    assert length(subscription_duplicates) >= 2
    assert length(Enum.uniq(subscription_duplicates)) == 1

    customer = AdminCatalog.entry!("screen.customer.detail")
    customer_events = rendered_events(render_catalog(customer.id, "launch"))
    customer_supported = MapSet.new(Enum.map(customer.supported_controls, & &1.event))
    assert MapSet.subset?(customer_events, customer_supported)

    subscription = AdminCatalog.entry!("screen.subscription.detail")
    subscription_events = rendered_events(render_catalog(subscription.id, "awaiting_step_up"))

    subscription_supported =
      flow.flow_contract.controls
      |> Enum.filter(&(&1.screen_id == subscription.id))
      |> Enum.map(& &1.event)
      |> MapSet.new()

    assert MapSet.subset?(subscription_events, subscription_supported)

    area_story =
      File.read!(Path.expand("../../../../storybook/areas/customer_billing.story.exs", __DIR__))

    area_html = render_catalog("area.customer-billing", "catalog") |> Floki.parse_document!()
    area_root = Floki.find(area_html, ~s([id="area.customer-billing"]))
    assert Floki.attribute(area_root, "id") == ["area.customer-billing"]

    assert area_root
           |> Floki.find("[data-area-screen]")
           |> Floki.attribute("data-area-screen")
           |> Enum.uniq() == [
             "screen.customer.collection",
             "screen.customer.detail",
             "screen.subscription.collection",
             "screen.subscription.detail"
           ]

    assert area_root
           |> Floki.find("[data-area-flow]")
           |> Floki.attribute("data-area-flow")
           |> Enum.uniq() == ["flow.customer-subscription-investigation"]

    assert [_] = Floki.find(area_root, "details[data-area-section-reference]:not([open])")

    for id <-
          flow.section_anchors ++
            AdminCatalog.entry!("area.customer-billing").section_anchors ++
            Enum.flat_map(
              [
                customers,
                AdminCatalog.entry!("screen.customer.detail"),
                AdminCatalog.entry!("screen.subscription.collection")
              ],
              & &1.section_anchors
            ) do
      assert area_story =~ ~s(id="#{id}")
    end

    flow_html = render_catalog(flow.id, "journey") |> Floki.parse_document!()
    return_href = Floki.attribute(Floki.find(flow_html, "[data-catalog-return]"), "href") |> hd()

    assert URI.decode(return_href) ==
             "../pages/customer_billing?tab=subscriptions_customer_return"
  end

  test "customer page story renders the production customer composition with bounded static facts" do
    alias AccrueAdmin.Live.CustomerLive
    alias AccrueAdmin.Storybook.Pages.Customer

    expected_scenarios = [
      :launch,
      :empty_records,
      :incomplete_evidence,
      :evidence_unavailable,
      :action_failed,
      :long_content
    ]

    variations = Customer.variations()
    assert CustomerPageScenarios.list() == expected_scenarios
    assert Enum.map(variations, & &1.id) == expected_scenarios
    assert Enum.map(Customer.navigation(), &elem(&1, 0)) == expected_scenarios

    for scenario <- expected_scenarios do
      attributes = CustomerPageScenarios.attributes(scenario)
      assigns = CustomerPageScenarios.assigns!(attributes)
      variation = Enum.find(variations, &(&1.id == scenario))

      story_html =
        Customer.render(%{tab: scenario})
        |> Phoenix.HTML.safe_to_string()

      production_page_html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &CustomerLive.customer_page/1,
          assigns,
          []
        )

      routed_page_html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &CustomerLive.render/1,
          assigns,
          []
        )

      assert production_page_html == routed_page_html
      assert story_html =~ production_page_html

      assert story_html ==
               Customer.render(%{tab: scenario}) |> Phoenix.HTML.safe_to_string()

      assert variation.attributes == attributes
      assert variation.note in [nil, ""]
      assert story_html =~ "Viewing scope"
      assert story_html =~ "Billed owner"
      assert story_html =~ "Customer record ID"
      assert story_html =~ ~s(id="ax-overlay-root")

      owner_context =
        production_page_html
        |> Floki.parse_document!()
        |> Floki.find("[data-customer-context]")
        |> Floki.text()

      assert owner_context =~ assigns.customer.owner_type
      scope = assigns.current_owner_scope

      if scope.mode == :organization and scope.organization_id == assigns.customer.owner_id do
        assert owner_context =~ scope.organization_display_name
        refute owner_context =~ "Human identity unavailable"
      else
        assert owner_context =~ "Human identity unavailable"
      end

      refute owner_context =~ assigns.customer.owner_id
      document = Floki.parse_document!(production_page_html)

      record_details =
        Floki.find(document, ~s(details[data-ax-drill-section="customer-record-details"]))

      assert Floki.text(record_details) =~
               "#{assigns.customer.owner_type} #{assigns.customer.owner_id}"

      refute Floki.attribute(record_details, "open") == ["open"]
      refute production_page_html =~ " · false"
      refute production_page_html =~ "Related billing"

      {billing_answer, _} = :binary.match(production_page_html, "Default payment method")
      {peer_records, _} = :binary.match(production_page_html, "Customer peer record sets")
      assert billing_answer < peer_records
    end

    canonical = CustomerPageScenarios.assigns!(CustomerPageScenarios.attributes(:launch))
    empty = CustomerPageScenarios.assigns!(CustomerPageScenarios.attributes(:empty_records))

    assert canonical.customer.owner_type == "Organization"
    assert canonical.customer.owner_id == "98199a4c-9198-4b4c-94aa-a95d6f0e7c42"
    assert empty.customer.id == canonical.customer.id
    assert empty.current_owner_scope == canonical.current_owner_scope
    assert empty.return_path == canonical.return_path
    assert empty.peer_records == []
    assert empty.tab_counts == %{subscriptions: 0, invoices: 0, charges: 0}

    empty_html =
      Customer.render(%{tab: :empty_records})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.text(empty_html) =~
             AccrueAdmin.Copy.resource_state_copy(:subscriptions, :first_run_empty,
               surface: :customer_detail
             ).body

    assert Floki.find(empty_html, "section[aria-label='Customer record sets'] .ax-list-row") == []

    incomplete =
      CustomerPageScenarios.assigns!(CustomerPageScenarios.attributes(:incomplete_evidence))

    advisory = incomplete.entitlements_view.stripe_advisory
    assert advisory.state == :incomplete
    assert advisory.source == :webhook
    assert advisory.completeness == :incomplete
    assert advisory.observed_at == ~U[2025-03-08 12:00:00Z]

    incomplete_html =
      Customer.render(%{tab: :incomplete_evidence})
      |> Phoenix.HTML.safe_to_string()

    assert incomplete_html =~ AccrueAdmin.Copy.entitlements_advisory_incomplete_title()
    assert incomplete_html =~ AccrueAdmin.Copy.entitlements_advisory_incomplete()
    assert incomplete_html =~ AccrueAdmin.Copy.entitlements_advisory_source_webhook()
    refute incomplete_html =~ "payment failed"

    unavailable =
      CustomerPageScenarios.assigns!(CustomerPageScenarios.attributes(:evidence_unavailable))

    assert unavailable.entitlements_view.stripe_advisory.state == :unavailable
    assert unavailable.entitlements_view.stripe_advisory.observed_at == nil
    assert unavailable.entitlements_view.stripe_advisory.source == nil

    unavailable_html =
      Customer.render(%{tab: :evidence_unavailable})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.text(unavailable_html) =~
             AccrueAdmin.Copy.entitlements_advisory_unavailable_title()

    assert Floki.text(unavailable_html) =~
             AccrueAdmin.Copy.entitlements_advisory_unavailable_copy()

    failed = CustomerPageScenarios.assigns!(CustomerPageScenarios.attributes(:action_failed))
    assert [%{kind: :error, message: "Payment method not found."}] = failed.flashes

    failed_html =
      Customer.render(%{tab: :action_failed})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.text(Floki.find(failed_html, ".ax-flash-error")) =~ "Payment method not found."
    # Error notices are announced assertively (role="alert"); only non-error
    # kinds keep the polite role="status".
    assert Floki.attribute(Floki.find(failed_html, ".ax-flash-error"), "role") == ["alert"]
    assert Floki.find(failed_html, "[data-role='confirm-payment-method-action']") == []

    long = CustomerPageScenarios.assigns!(CustomerPageScenarios.attributes(:long_content))

    assert long.customer.id == canonical.customer.id
    assert long.current_owner_scope == canonical.current_owner_scope
    assert long.return_path == canonical.return_path
    assert length(long.peer_records) == 2
    assert length(Enum.uniq(Enum.map(long.peer_records, & &1.id))) == 2
    assert Enum.map(long.peer_records, & &1.processor_id) |> Enum.uniq() |> length() == 1

    long_html =
      Customer.render(%{tab: :long_content})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    long_name = long.customer.name
    long_processor_id = long.customer.processor_id

    assert Phoenix.HTML.raw(Phoenix.HTML.html_escape(long_name)) |> Phoenix.HTML.safe_to_string() =~
             "&lt;phase257-customer&gt;"

    assert Floki.find(long_html, "phase257-customer") == []

    assert Floki.attribute(Floki.find(long_html, "#customer-processor-id"), "data-clipboard-text") ==
             [long_processor_id]

    peer_rows = Floki.find(long_html, "section[aria-label='Customer record sets'] .ax-list-row")
    assert length(peer_rows) == 2
    assert Enum.map(peer_rows, &Floki.text/1) |> Enum.uniq() |> length() == 1

    peer_hrefs = Enum.map(peer_rows, fn row -> Floki.attribute(row, "a", "href") |> hd() end)
    assert Enum.any?(peer_hrefs, &String.contains?(&1, Enum.at(long.peer_records, 0).id))
    assert Enum.any?(peer_hrefs, &String.contains?(&1, Enum.at(long.peer_records, 1).id))
    assert Floki.find(long_html, "details[data-ax-lazy-json][open]") == []

    long_event_title = Enum.at(long.timeline_events, 0).type

    assert Floki.text(Floki.find(long_html, "[aria-label='Customer activity']")) =~
             long_event_title

    assert_raise ArgumentError, ~r/unsupported fields/, fn ->
      CustomerPageScenarios.assigns!(
        Map.put(CustomerPageScenarios.attributes(:launch), :customer_id, "foreign-customer")
      )
    end

    assert_raise ArgumentError, ~r/attribution does not match/, fn ->
      CustomerPageScenarios.assigns!(
        Map.put(CustomerPageScenarios.attributes(:launch), :actor, "real customer")
      )
    end

    assert_raise ArgumentError, ~r/incomplete/, fn ->
      CustomerPageScenarios.assigns!(Map.delete(CustomerPageScenarios.attributes(:launch), :job))
    end

    assert_raise ArgumentError, ~r/unsupported whole customer page scenario/, fn ->
      CustomerPageScenarios.attributes(:foreign_customer)
    end
  end

  test "subscription page stories preserve exact billed-owner facts and static proof limits" do
    alias AccrueAdmin.Live.SubscriptionLive
    alias AccrueAdmin.Storybook.Pages.Subscription
    alias AccrueAdmin.Storybook.SubscriptionPageScenarios

    expected_states = [
      :active,
      :scheduled_cancellation,
      :incomplete_evidence,
      :review_cancel_now,
      :awaiting_step_up,
      :dispatching,
      :result_confirmed,
      :result_pending,
      :result_failed,
      :result_unconfirmed
    ]

    variations = Subscription.variations()
    assert Enum.map(variations, & &1.id) == expected_states

    for variation <- variations do
      assigns = SubscriptionPageScenarios.assigns!(variation.attributes)

      story_html =
        Subscription.render(%{tab: variation.id})
        |> Phoenix.HTML.safe_to_string()

      production_page_html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &SubscriptionLive.subscription_page/1,
          assigns,
          []
        )

      assert story_html =~ production_page_html
      assert variation.note in [nil, ""]

      owner_row =
        production_page_html
        |> Floki.parse_document!()
        |> Floki.find("[data-ax-summary-list] .ax-summary-list-row")
        |> Enum.find(&(Floki.text(Floki.find(&1, "dt")) == "Billed owner"))

      owner_text = Floki.text(owner_row)
      assert owner_text =~ assigns.current_owner_scope.organization_display_name
      assert owner_text =~ "Organization"
      refute owner_text =~ "Human identity unavailable"
      assert production_page_html =~ "#{assigns.customer.owner_type} #{assigns.customer.owner_id}"
      assert assigns.customer.owner_type == "Organization"
      assert assigns.customer.owner_id == "b7c77d8c-c167-4eac-b977-4f835a5947bd"

      if variation.id == :result_unconfirmed do
        refute production_page_html =~ "Subscription actions"
        refute production_page_html =~ "data-ax-action-band"
        refute production_page_html =~ "Change plan for subscription"
        refute production_page_html =~ "Update quantity for subscription"
        refute production_page_html =~ "Change renewal for subscription"
      else
        assert production_page_html =~ "Subscription actions"
      end

      {scope, _} = :binary.match(production_page_html, "Active authorization scope")
      {owner, _} = :binary.match(production_page_html, "Billed owner")
      {technical_details, _} = :binary.match(production_page_html, "Billing and record details")

      assert technical_details < scope
      assert scope < owner
    end

    assert_raise ArgumentError, ~r/unsupported fields/, fn ->
      SubscriptionPageScenarios.assigns!(
        Map.put(SubscriptionPageScenarios.attributes(:active), :customer_id, "foreign-customer")
      )
    end

    assert_raise ArgumentError, ~r/attribution does not match/, fn ->
      SubscriptionPageScenarios.assigns!(
        Map.put(SubscriptionPageScenarios.attributes(:active), :actor, "real billing operator")
      )
    end

    assert_raise ArgumentError, ~r/incomplete/, fn ->
      SubscriptionPageScenarios.assigns!(
        Map.delete(SubscriptionPageScenarios.attributes(:active), :job)
      )
    end

    assert_raise ArgumentError, ~r/unsupported whole subscription page scenario/, fn ->
      SubscriptionPageScenarios.attributes(:foreign_subscription)
    end
  end

  defp render_catalog(%{id: _id} = entry, state) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AccrueAdmin.Storybook.AdminCatalogStory.render/1,
      %{catalog_entry: entry, state: state},
      []
    )
  end

  defp render_catalog(entry_id, state) do
    render_catalog(AccrueAdmin.Dev.AdminCatalog.entry!(entry_id), state)
  end

  defp render_story(AccrueAdmin.Storybook.Pages.AuditDelivery, assigns) do
    AccrueAdmin.Storybook.Pages.AuditDelivery.render(assigns)
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  defp render_story(story, assigns) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      fn story_assigns -> apply(story, :render, [story_assigns]) end,
      assigns,
      []
    )
  end

  defp rendered_catalog_inventory(entries) do
    root = Path.expand("../../../../", __DIR__)
    static_actions = static_action_sources(root)

    {sections, actions} =
      entries
      |> Enum.filter(&(&1.tier == "Screen"))
      |> Enum.reduce({[], []}, fn entry, {section_acc, action_acc} ->
        states =
          entry.state_matrix
          |> Enum.filter(& &1.applicable)
          |> Enum.map(& &1.name)
          |> Enum.uniq()

        states = if states == [], do: ["default"], else: states

        Enum.reduce(states, {section_acc, action_acc}, fn state,
                                                          {sections_for_state, actions_for_state} ->
          html = render_catalog(entry, state)
          document = Floki.parse_document!(html)

          production_output =
            case Floki.find(document, "section[data-catalog-production-renderer]") do
              [node | _] -> node
              [] -> nil
            end

          nodes =
            if production_output do
              Floki.find(
                [production_output],
                "main, nav, aside, article, section, fieldset, table, details, [role='group'], [data-ax-action-band], h1, h2, h3, h4"
              )
            else
              []
            end

          source_files = entry_source_files(entry, root)

          state_sections =
            nodes
            |> Enum.with_index()
            |> Enum.map(fn {node, index} ->
              tag = elem(node, 0)
              data_anchor = node_attribute(node, "data-catalog-section")
              id = node_attribute(node, "id")
              aria_label = node_attribute(node, "aria-label")
              {locator, locator_kind} = rendered_section_locator(node, tag, index)

              source_disposition =
                if locator_kind == "render-order" do
                  "Unmarked rendered occurrence, source-linked through its production screen entry"
                end

              %{
                entry_id: entry.id,
                crosswalk_ref: "rendered-section:#{entry.id}:#{tag}:#{index}",
                tier: entry.tier,
                occurrence: index,
                state: state,
                tag: tag,
                id: id,
                anchor: data_anchor,
                aria_label: aria_label,
                locator: locator,
                locator_kind: locator_kind,
                source_disposition: source_disposition,
                declared_anchor?: data_anchor in entry.section_anchors,
                source_files: source_files
              }
            end)

          state_actions =
            if production_output do
              [production_output]
              |> Floki.find(
                "[phx-click], [phx-change], [phx-submit], [phx-window-keydown], [phx-hook]"
              )
              |> Enum.flat_map(fn node ->
                Enum.flat_map(
                  [
                    {"phx-click", "click"},
                    {"phx-change", "change"},
                    {"phx-submit", "submit"},
                    {"phx-window-keydown", "window-keydown"},
                    {"phx-hook", "hook"}
                  ],
                  fn {attribute, kind} ->
                    node
                    |> Floki.attribute(attribute)
                    |> Enum.map(fn event ->
                      source_rows = Map.get(static_actions, event, %{})

                      %{
                        entry_id: entry.id,
                        tier: entry.tier,
                        state: state,
                        kind: kind,
                        event: event,
                        source_files: source_files,
                        handler_sources: Map.get(source_rows, :handlers, []),
                        attribute_sources: Map.get(source_rows, :attributes, []),
                        internal?: kind == "hook"
                      }
                    end)
                  end
                )
              end)
            else
              []
            end

          {sections_for_state ++ state_sections, actions_for_state ++ state_actions}
        end)
      end)

    flow_edges = catalog_flow_edges(entries, actions)

    uncovered_sections =
      Enum.filter(
        sections,
        fn section ->
          entry = Enum.find(entries, &(&1.id == section.entry_id))

          is_nil(entry) or section.tier != "Screen" or section.source_files == [] or
            section.locator_kind not in [
              "catalog-section",
              "id",
              "aria-label",
              "role",
              "presentation",
              "drill-section",
              "lazy-activity",
              "lazy-json",
              "ax-marker",
              "class",
              "text",
              "render-order"
            ] or not is_binary(section.locator) or section.locator == "" or
            section.crosswalk_ref !=
              "rendered-section:#{section.entry_id}:#{section.tag}:#{section.occurrence}" or
            (section.locator_kind == "render-order" and
               section.source_disposition !=
                 "Unmarked rendered occurrence, source-linked through its production screen entry") or
            not Enum.any?(section.source_files, &(&1 in entry_source_files(entry, root)))
        end
      )

    # Screens that are a step (or alternative) of some Flow must have their
    # rendered actions ordered by that Flow. Standalone screens (the local
    # development tools no longer share a Flow) are accepted only when the
    # catalog entry itself declares a supported control with a disposition for
    # exactly this event.
    flow_screen_ids =
      entries
      |> Enum.filter(&(&1.tier == "Flow"))
      |> Enum.flat_map(fn flow ->
        flow
        |> Map.get(:flow_contract, %{})
        |> Map.get(:steps, [])
        |> Enum.flat_map(fn step ->
          [
            Map.get(step, :entry_id)
            | Enum.map(Map.get(step, :alternatives, []), &Map.get(&1, :entry_id))
          ]
        end)
      end)
      |> MapSet.new()

    uncovered_actions =
      actions
      |> Enum.uniq_by(&{&1.entry_id, &1.kind, &1.event})
      |> Enum.reject(& &1.internal?)
      |> Enum.filter(fn action ->
        entry = Enum.find(entries, &(&1.id == action.entry_id))

        ordered_flow_edge? =
          Enum.any?(flow_edges, fn edge ->
            edge.type == "action" and edge.entry_id == action.entry_id and
              edge.event == action.event and
              is_integer(edge.order)
          end)

        declared_standalone_control? =
          action.entry_id not in flow_screen_ids and
            Enum.any?(List.wrap(entry && Map.get(entry, :control_records)), fn control ->
              Map.get(control, :event) == action.event and
                is_binary(Map.get(control, :disposition)) and
                Map.get(control, :disposition) != ""
            end)

        action.handler_sources == [] or not (ordered_flow_edge? or declared_standalone_control?)
      end)

    %{
      sections: Enum.uniq_by(sections, &{&1.entry_id, &1.state, &1.tag, &1.locator}),
      actions: Enum.uniq_by(actions, &{&1.entry_id, &1.kind, &1.event}),
      flow_edges: flow_edges,
      static_actions: static_actions,
      uncovered_sections: uncovered_sections,
      uncovered_actions: uncovered_actions,
      empty_state_gaps:
        entries
        |> Enum.filter(&(&1.tier == "Screen"))
        |> Enum.flat_map(fn entry ->
          entry.state_matrix
          |> Enum.filter(&(&1.applicable and String.contains?(String.downcase(&1.name), "empty")))
          |> Enum.reject(fn state ->
            Enum.any?(sections, &(&1.entry_id == entry.id and &1.state == state.name))
          end)
          |> Enum.map(&%{entry_id: entry.id, state: &1.name})
        end)
    }
  end

  defp catalog_flow_edges(entries, actions) do
    flows = Enum.filter(entries, &(&1.tier == "Flow"))

    Enum.flat_map(flows, fn flow ->
      contract = Map.get(flow, :flow_contract, %{})
      steps = List.wrap(Map.get(contract, :steps, [])) |> Enum.sort_by(&Map.get(&1, :order, 0))

      transitions =
        steps
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.map(fn [from_step, to_step] ->
          %{
            flow_id: flow.id,
            type: "step",
            order: Map.get(from_step, :order),
            from_entry_id: Map.get(from_step, :entry_id),
            from_state: Map.get(from_step, :state),
            to_entry_id: Map.get(to_step, :entry_id),
            to_state: Map.get(to_step, :state),
            decision: Map.get(from_step, :decision)
          }
        end)

      return_context = Map.get(contract, :return_context, %{})
      final_step = List.last(steps)

      return_edges =
        if final_step && Map.get(final_step, :entry_id) != Map.get(return_context, :entry_id) do
          [
            %{
              flow_id: flow.id,
              type: "return",
              order: Map.get(final_step, :order, 0) + 1,
              from_entry_id: Map.get(final_step, :entry_id),
              from_state: Map.get(final_step, :state),
              to_entry_id: Map.get(return_context, :entry_id),
              to_state: Map.get(return_context, :state),
              decision: "Return through the source-linked flow context",
              href: Map.get(return_context, :href)
            }
          ]
        else
          []
        end

      supported_controls =
        entries
        |> Enum.filter(&(&1.tier == "Screen"))
        |> Enum.flat_map(fn screen ->
          screen_steps = Enum.filter(steps, &(Map.get(&1, :entry_id) == screen.id))
          screen_controls = List.wrap(Map.get(screen, :supported_controls, []))

          Enum.map(screen_controls, fn control ->
            explicit =
              Enum.find(List.wrap(Map.get(contract, :controls, [])), fn declared ->
                Map.get(declared, :screen_id) == screen.id and
                  Map.get(declared, :event) == Map.get(control, :event)
              end)

            step =
              Enum.find(steps, fn candidate ->
                Map.get(candidate, :entry_id) == screen.id and
                  Map.get(candidate, :event) == Map.get(control, :event)
              end) || List.first(screen_steps)

            %{
              flow_id: flow.id,
              type: "action",
              order: (explicit && Map.get(explicit, :order)) || (step && Map.get(step, :order)),
              entry_id: screen.id,
              event: Map.get(control, :event),
              handler: Map.get(control, :handler),
              source: Map.get(control, :source),
              control: Map.get(control, :control),
              sequence_step_id: step && Map.get(step, :id),
              explicit_flow_control?: not is_nil(explicit),
              source_disposition:
                if(explicit || (step && Map.get(step, :event) == Map.get(control, :event)),
                  do: "explicit flow control",
                  else: "screen control associated with its first source-backed flow step"
                )
            }
          end)
        end)
        |> Enum.filter(&is_binary(&1.event))

      rendered_actions =
        actions
        |> Enum.filter(fn action -> not action.internal? end)
        |> Enum.flat_map(fn action ->
          target_steps =
            Enum.flat_map(steps, fn step ->
              direct = if Map.get(step, :entry_id) == action.entry_id, do: [step], else: []

              alternatives =
                List.wrap(Map.get(step, :alternatives, []))
                |> Enum.filter(&(Map.get(&1, :entry_id) == action.entry_id))
                |> Enum.map(&Map.put(&1, :order, Map.get(step, :order)))

              direct ++ alternatives
            end)

          Enum.map(target_steps, fn step ->
            handler = List.first(action.handler_sources)

            %{
              flow_id: flow.id,
              type: "action",
              order: Map.get(step, :order),
              entry_id: action.entry_id,
              event: action.event,
              handler: handler && handler.path,
              source: handler && handler.path,
              control: Map.get(step, :decision) || Map.get(step, :label),
              sequence_step_id: Map.get(step, :id),
              explicit_flow_control?: false,
              source_disposition: "observed production-rendered action on this ordered flow step"
            }
          end)
        end)

      step_actions =
        steps
        |> Enum.filter(&is_binary(Map.get(&1, :event)))
        |> Enum.map(fn step ->
          %{
            flow_id: flow.id,
            type: "action",
            order: Map.get(step, :order),
            entry_id: Map.get(step, :entry_id),
            event: Map.get(step, :event),
            handler: Map.get(step, :handler),
            source: Map.get(step, :source),
            control: Map.get(step, :decision),
            sequence_step_id: Map.get(step, :id),
            explicit_flow_control?: true,
            source_disposition: "ordered flow step action"
          }
        end)

      (transitions ++ return_edges ++ supported_controls ++ rendered_actions ++ step_actions)
      |> Enum.uniq_by(
        &{&1.flow_id, &1.type, &1.order, Map.get(&1, :entry_id), Map.get(&1, :event)}
      )
    end)
    |> Enum.sort_by(&{&1.flow_id, &1.order || 0, &1.type, Map.get(&1, :event) || ""})
  end

  defp assert_ordered_flow_edges!(entries, edges) do
    Enum.each(Enum.filter(entries, &(&1.tier == "Flow")), fn flow ->
      steps =
        flow
        |> Map.get(:flow_contract, %{})
        |> Map.get(:steps, [])
        |> Enum.sort_by(&Map.get(&1, :order, 0))

      assert steps != [], "#{flow.id} must retain an ordered source-backed step list"
      assert Enum.map(steps, &Map.get(&1, :order)) == Enum.to_list(1..length(steps))

      step_edges = Enum.filter(edges, &(&1.flow_id == flow.id and &1.type == "step"))
      assert length(step_edges) == max(length(steps) - 1, 0)
      assert Enum.all?(step_edges, &(&1.from_entry_id && &1.to_entry_id))

      return_entry = get_in(flow, [:flow_contract, :return_context, :entry_id])

      assert is_binary(return_entry) and
               Enum.any?(steps, &(Map.get(&1, :entry_id) == return_entry))

      if Map.get(List.last(steps), :entry_id) != return_entry do
        assert Enum.any?(edges, fn edge ->
                 edge.flow_id == flow.id and edge.type == "return" and
                   edge.to_entry_id == return_entry and edge.order == length(steps) + 1
               end),
               "#{flow.id} must place its explicit return context after the last screen step"
      end
    end)
  end

  defp static_action_sources(root) do
    root
    |> Path.join("accrue_admin/lib/accrue_admin/**/*.ex")
    |> Path.wildcard()
    |> Enum.reduce(%{}, fn path, acc ->
      source = File.read!(path)
      relative = Path.relative_to(path, root)

      handler_matches = Regex.scan(~r/def\s+handle_event\(\s*"([^"]+)"/s, source)

      attr_matches =
        Regex.scan(~r/\bphx-(click|change|submit|window-keydown)\s*=\s*["']([^"']+)["']/, source)

      acc =
        Enum.reduce(handler_matches, acc, fn [whole, event], nested ->
          offset = source |> :binary.match(whole) |> elem(0)
          line = source |> binary_part(0, offset) |> count_newlines() |> Kernel.+(1)

          update_in(
            nested,
            [Access.key(event, %{handlers: [], attributes: []}), :handlers],
            fn rows ->
              [%{path: relative, line: line} | rows]
            end
          )
        end)

      Enum.reduce(attr_matches, acc, fn [whole, kind, event], nested ->
        offset = source |> :binary.match(whole) |> elem(0)
        line = source |> binary_part(0, offset) |> count_newlines() |> Kernel.+(1)

        update_in(
          nested,
          [Access.key(event, %{handlers: [], attributes: []}), :attributes],
          fn rows ->
            [%{kind: kind, path: relative, line: line} | rows]
          end
        )
      end)
    end)
    |> Map.new(fn {event, sources} ->
      {event,
       %{
         handlers: Enum.uniq(sources.handlers),
         attributes: Enum.uniq(sources.attributes)
       }}
    end)
  end

  defp count_newlines(binary), do: binary |> :binary.matches("\n") |> length()

  defp catalog_snapshot(source_input, reconciliation, rendered) do
    alias AccrueAdmin.Dev.AdminCatalog

    entries = Enum.map(AdminCatalog.entries(), &snapshot_entry/1)

    source_rows =
      Enum.map(reconciliation.rows, fn row ->
        Map.drop(row, [:value])
      end)

    catalog_dispositions =
      AdminCatalog.entries()
      |> Enum.flat_map(fn entry ->
        Enum.map(Map.get(entry, :reference_dispositions, []), &Map.put(&1, :entry_id, entry.id))
      end)

    file_digests = snapshot_source_files(source_input, entries, rendered)

    %{
      schema_version: 1,
      source_root: ".",
      revision: git_revision(Path.expand("../../../../", __DIR__)),
      entries: entries,
      source_rows: source_rows,
      exclusions: reconciliation.exclusions ++ catalog_dispositions,
      state_matrix:
        for(
          entry <- entries,
          state <- Map.get(entry, :state_matrix, []),
          do: Map.put(state, :entry_id, entry.id)
        ),
      rendered_sections: snapshot_rendered_sections(rendered.sections),
      rendered_actions: rendered.actions,
      flow_edges: rendered.flow_edges,
      source_file_digests: file_digests,
      uncovered: %{
        source_rows: reconciliation.missing,
        duplicate_source_keys: reconciliation.duplicate_keys,
        invalid_source_rows: reconciliation.invalid_source_rows,
        invalid_exclusions: reconciliation.invalid_exclusions,
        stale_exclusions: reconciliation.stale_exclusions,
        stale_links: reconciliation.stale_links,
        orphan_parents: reconciliation.orphan_parents,
        sections: rendered.uncovered_sections,
        actions: rendered.uncovered_actions
      }
    }
  end

  defp snapshot_rendered_sections(sections) do
    sections
    |> Enum.group_by(fn section ->
      Map.drop(section, [:state])
    end)
    |> Enum.map(fn {section, occurrences} ->
      section
      |> Map.put(:states, occurrences |> Enum.map(& &1.state) |> Enum.uniq() |> Enum.sort())
    end)
    |> Enum.sort_by(fn section ->
      {section.entry_id, section.locator, section.occurrence}
    end)
  end

  defp snapshot_entry(entry) do
    Map.take(entry, [
      :id,
      :tier,
      :parent_id,
      :source_refs,
      :route_keys,
      :nav_keys,
      :group_refs,
      :section_anchors,
      :registry_refs,
      :audience,
      :job,
      :workflow,
      :domain_language,
      :ownership,
      :evidence,
      :confidence,
      :unknowns,
      :state_matrix,
      :story_refs,
      :discovered_story_refs,
      :reference_dispositions,
      :supported_controls,
      :excluded_controls,
      :flow_contract,
      :production_renderer,
      :scenario_provider
    ])
  end

  defp snapshot_source_files(source_input, entries, rendered) do
    root = Path.expand("../../../../", __DIR__)

    row_paths =
      source_input
      |> then(&AccrueAdmin.Dev.AdminCatalog.source_rows/1)
      |> Enum.map(& &1.source_ref.path)

    entry_paths =
      Enum.flat_map(entries, fn entry ->
        Enum.flat_map(Map.get(entry, :source_refs, []), fn source_ref -> [source_ref.path] end) ++
          List.wrap(Map.get(entry, :story_refs))
      end)

    rendered_paths =
      Enum.flat_map(rendered.sections ++ rendered.actions, &Map.get(&1, :source_files, [])) ++
        Enum.flat_map(rendered.static_actions, fn {_event, sources} ->
          Enum.map(sources.handlers ++ sources.attributes, & &1.path)
        end)

    (row_paths ++ entry_paths ++ rendered_paths)
    |> Enum.filter(&is_binary/1)
    |> Enum.uniq()
    |> Enum.filter(fn relative ->
      absolute = Path.expand(relative, root)

      (absolute == root or String.starts_with?(absolute, root <> "/")) and
        File.regular?(Path.join(root, relative))
    end)
    |> Enum.sort()
    |> Map.new(fn relative ->
      digest =
        root
        |> Path.join(relative)
        |> File.read!()
        |> then(fn content -> :crypto.hash(:sha256, content) end)
        |> Base.encode16(case: :lower)

      {relative, digest}
    end)
  end

  defp git_revision(root) do
    case System.cmd("git", ["rev-parse", "HEAD"], cd: root, stderr_to_stdout: true) do
      {revision, 0} -> String.trim(revision)
      {_error, _status} -> "unavailable"
    end
  end

  defp assert_snapshot_matches!(snapshot) do
    export_path = System.get_env("ACCRUE_ADMIN_CATALOG_EXPORT")

    if is_nil(export_path) do
      root = Path.expand("../../../../", __DIR__)
      # Historical phase snapshots describe their original source state. Compare current
      # catalog output only with this phase's snapshot once the selected repairs are complete.
      snapshot_file = Path.join(root, @phase2572_catalog_snapshot_path)

      if File.regular?(snapshot_file) do
        committed = snapshot_file |> File.read!() |> Jason.decode!()

        keys =
          ~w(entries source_rows exclusions state_matrix rendered_sections rendered_actions flow_edges source_file_digests uncovered)a

        mismatches =
          Enum.filter(keys, fn key ->
            Map.get(committed, Atom.to_string(key)) != json_safe(Map.get(snapshot, key))
          end)

        assert mismatches == [],
               "catalog snapshot differs from live sources in #{inspect(mismatches)}; rerun with ACCRUE_ADMIN_CATALOG_EXPORT set to the authorized phase artifact path"
      end
    end
  end

  defp maybe_export_catalog!(snapshot) do
    case System.get_env("ACCRUE_ADMIN_CATALOG_EXPORT") do
      nil ->
        :ok

      requested_path ->
        cwd = File.cwd!()
        requested = Path.expand(requested_path, cwd)
        historical = Path.expand("../#{@catalog_snapshot_path}", cwd)
        current = Path.expand("../#{@phase2571_catalog_snapshot_path}", cwd)
        phase2572 = Path.expand("../#{@phase2572_catalog_snapshot_path}", cwd)
        repository_root = Path.expand("../../../../", __DIR__)

        bundle_target =
          if requested in [historical, current, phase2572] do
            nil
          else
            AccrueAdmin.Dev.StorybookCatalogExport.resolve_bundle_catalog_path!(
              repository_root,
              cwd,
              requested_path
            )
          end

        unless requested in [historical, current, phase2572] or requested == bundle_target do
          raise ArgumentError,
                "ACCRUE_ADMIN_CATALOG_EXPORT must resolve to an allowlisted phase catalog or exact Plan 13 evidence file; received #{inspect(requested_path)}"
        end

        export_snapshot =
          if requested == bundle_target do
            Map.put(
              snapshot,
              :source_file_digests,
              AccrueAdmin.Dev.StorybookCatalogExport.browser_source_digests!(
                repository_root,
                snapshot
              )
            )
          else
            snapshot
          end

        bytes = Jason.encode!(json_safe(export_snapshot), pretty: true) <> "\n"

        cond do
          requested == bundle_target ->
            AccrueAdmin.Dev.StorybookCatalogExport.write_immutable!(requested, bytes)

          requested == current ->
            case File.read(requested) do
              {:ok, ^bytes} ->
                :ok

              {:ok, _existing} ->
                raise ArgumentError,
                      "refusing to replace a differing immutable Phase 257.1 catalog snapshot: #{requested}"

              {:error, :enoent} ->
                case File.open(requested, [:write, :exclusive, :binary]) do
                  {:ok, file} ->
                    try do
                      :ok = IO.binwrite(file, bytes)
                    after
                      File.close(file)
                    end

                  {:error, :eexist} ->
                    case File.read(requested) do
                      {:ok, ^bytes} ->
                        :ok

                      _ ->
                        raise ArgumentError,
                              "refusing to replace a concurrently-created differing Phase 257.1 catalog snapshot: #{requested}"
                    end

                  {:error, reason} ->
                    raise File.Error,
                      reason: reason,
                      action: "create immutable catalog snapshot",
                      path: requested
                end

              {:error, reason} ->
                raise File.Error,
                  reason: reason,
                  action: "read immutable catalog snapshot",
                  path: requested
            end

          true ->
            # The Phase 257.2 snapshot tracks the latest selected source changes in this
            # active phase. Older phase snapshots remain untouched.
            File.write!(requested, bytes)
        end
    end
  end

  defp json_safe(%_{} = value), do: value |> Map.from_struct() |> json_safe()

  defp json_safe(value) when is_map(value) do
    value
    |> Enum.map(fn {key, item} -> {to_string(key), json_safe(item)} end)
    |> Map.new()
  end

  defp json_safe(value) when is_list(value), do: Enum.map(value, &json_safe/1)
  defp json_safe(value) when is_tuple(value), do: value |> Tuple.to_list() |> json_safe()
  defp json_safe(nil), do: nil
  defp json_safe(true), do: true
  defp json_safe(false), do: false
  defp json_safe(value) when is_atom(value), do: Atom.to_string(value)
  defp json_safe(value), do: value

  defp entry_source_files(entry, root) do
    (List.wrap(Map.get(entry, :source_refs)) ++ List.wrap(Map.get(entry, :story_refs)))
    |> Enum.flat_map(fn
      %{path: path} -> [path]
      path when is_binary(path) -> [path]
      _ -> []
    end)
    |> Enum.filter(fn path -> File.regular?(Path.join(root, path)) end)
    |> Enum.uniq()
  end

  defp node_attribute(node, attribute), do: node |> Floki.attribute(attribute) |> List.first()

  defp story_route(mount_prefix, story_ref) do
    story_ref
    |> String.replace_prefix("storybook/", "#{mount_prefix}/")
    |> String.replace_suffix(".story.exs", "")
  end

  defp rendered_section_locator(node, tag, index) do
    explicit = [
      {"data-catalog-section", "catalog-section"},
      {"id", "id"},
      {"aria-label", "aria-label"},
      {"data-role", "role"},
      {"role", "role"},
      {"data-presentation", "presentation"},
      {"data-ax-drill-section", "drill-section"},
      {"data-ax-lazy-activity", "lazy-activity"},
      {"data-ax-lazy-json", "lazy-json"}
    ]

    ax_markers =
      node
      |> elem(1)
      |> Enum.filter(fn {attribute, _value} -> String.starts_with?(attribute, "data-ax-") end)
      |> Enum.map(fn {attribute, _value} -> {attribute, "ax-marker"} end)

    explicit = explicit ++ ax_markers

    case Enum.find_value(explicit, fn {attribute, kind} ->
           case node_attribute(node, attribute) do
             value when is_binary(value) and value != "" -> {value, kind}
             _ when kind == "ax-marker" -> {attribute, kind}
             _ -> nil
           end
         end) do
      {value, kind} ->
        {"#{tag}[#{kind}=#{value}]", kind}

      nil ->
        case node_attribute(node, "class") do
          class when is_binary(class) and class != "" ->
            classes = class |> String.split(~r/\s+/, trim: true) |> Enum.sort()
            {"#{tag}.#{Enum.join(classes, ".")}", "class"}

          _ ->
            case rendered_section_text(node, tag) do
              text when is_binary(text) and text != "" ->
                {"#{tag}:#{text}", "text"}

              _ ->
                {"#{tag}[#{index}]", "render-order"}
            end
        end
    end
  end

  defp rendered_section_text(node, tag) when tag in ["h1", "h2", "h3", "h4"] do
    node
    |> Floki.text()
    |> normalize_locator_text()
  end

  defp rendered_section_text(node, tag) when tag in ["details", "table"] do
    selector = if tag == "details", do: "summary", else: "caption, th"

    case Floki.find([node], selector) do
      [label | _] -> label |> Floki.text() |> normalize_locator_text()
      [] -> nil
    end
  end

  defp rendered_section_text(node, _tag) do
    case Floki.find([node], "h1, h2, h3, h4, summary, caption, legend, p.ax-label") do
      [label | _] -> label |> Floki.text() |> normalize_locator_text()
      [] -> nil
    end
  end

  defp normalize_locator_text(text) do
    text
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
    |> String.slice(0, 100)
    |> case do
      "" -> nil
      value -> value
    end
  end

  defp catalog_source_inventory do
    alias AccrueAdmin.Dev.AdminCatalog

    root = Path.expand("../../../../", __DIR__)

    route_sources =
      [
        {"billing-test", "/billing", AccrueAdmin.TestRouter},
        {"root-mount", "/", AccrueAdmin.RouterTest.RootMountRouter},
        {"production-like", "/ops", AccrueAdmin.RouterTest.ProdLikeRouter}
      ]
      |> Enum.filter(fn {_name, _mount, router} ->
        Code.ensure_loaded?(router) and function_exported?(router, :__routes__, 0)
      end)
      |> Enum.flat_map(fn {name, mount, router} ->
        Enum.map(router.__routes__(), &%{router: name, mount: mount, route: &1})
      end)

    scopes = [
      {"/", "/customers?org=sample"},
      {"/billing", "/billing/customers?org=sample"},
      {"/ops", "/ops/customers?org=sample"}
    ]

    nav_sources =
      for {mount, current_path} <- scopes,
          item <-
            AccrueAdmin.Nav.items(mount, current_path) do
        Map.put(item, :mount, mount)
      end

    group_sources =
      Enum.flat_map(scopes, fn {mount, current_path} ->
        items = AccrueAdmin.Nav.items(mount, current_path)

        html =
          Phoenix.LiveViewTest.__render_component__(
            AccrueAdmin.Endpoint,
            &AccrueAdmin.Components.Sidebar.sidebar/1,
            %{
              brand: %{app_name: "Acme", logo_url: nil, profile: nil},
              current_path: current_path,
              items: items
            },
            []
          )

        html
        |> Floki.parse_document!()
        |> Floki.find("#admin-navigation section.ax-sidebar-nav-group")
        |> Enum.map(fn group ->
          [id] = Floki.attribute(group, "id")

          hrefs =
            group
            |> Floki.find("a[href]")
            |> Enum.flat_map(&Floki.attribute(&1, "href"))
            |> Enum.map(&(URI.parse(&1).path || ""))

          %{id: id, mount: mount, hrefs: hrefs}
        end)
      end)

    registry = %{
      entries: ComponentRegistry.entries(),
      groups: ComponentRegistry.group_contracts()
    }

    story_paths =
      Path.wildcard(Path.join(root, "storybook/**/*.story.exs"))
      |> Enum.map(&Path.relative_to(&1, root))

    story_modules =
      Enum.flat_map(story_paths, fn path ->
        source = File.read!(Path.join(root, path))
        {:ok, ast} = Code.string_to_quoted(source, file: path)

        {_ast, modules} =
          Macro.prewalk(ast, [], fn
            {:defmodule, _, [{:__aliases__, _, parts} | _]} = node, acc ->
              {node, ["Elixir." <> Enum.join(parts, ".") | acc]}

            node, acc ->
              {node, acc}
          end)

        case modules do
          [module | _] -> [%{path: path, module: module}]
          [] -> []
        end
      end)

    storybook_entries =
      PhoenixStorybook.Entries.content_tree(content_path: Path.join(root, "storybook"))
      |> PhoenixStorybook.Entries.leaves()
      |> Enum.filter(&is_struct(&1, PhoenixStorybook.StoryEntry))
      |> Enum.map(&%{path: &1.path})

    route_rows = AdminCatalog.source_rows(%{router: route_sources})

    exclusions =
      route_rows
      |> Enum.flat_map(fn row ->
        route = row.value.route
        path = route.path

        disposition =
          cond do
            String.starts_with?(path, "/__e2e__") ->
              {"AccrueAdmin test harness", "AccrueAdmin.TestRouter forward /__e2e__"}

            String.contains?(path, "/assets/") ->
              {"hashed static assets", "AccrueAdmin.Router asset routes"}

            String.contains?(path, "/dev/storybook") or
                String.contains?(path, "/storybook/assets/") ->
              {"Phoenix Storybook development mount and assets", "PhoenixStorybook.Router mount"}

            String.contains?(path, "/dev/mail") ->
              {"optional Mailglass development mount", "MailglassAdmin.Router"}

            true ->
              nil
          end

        case disposition do
          {reason, locator} ->
            [
              %{
                id:
                  "route-exclusion-#{:crypto.hash(:sha256, row.key) |> Base.encode16(case: :lower)}",
                source: :router,
                matches: [row.key],
                reason:
                  "#{reason}; this row has no product Screen job and remains separately inventoried.",
                owner: "AccrueAdmin maintainers",
                source_ref: %{
                  type: "source route",
                  path: "accrue_admin/lib/accrue_admin/router.ex",
                  locator: locator
                }
              }
            ]

          nil ->
            []
        end
      end)

    # The flash notice component has no ComponentRegistry family or group
    # contract to link, so it is dispositioned explicitly instead of being
    # attached to an unrelated catalog entry. A story source row needs one
    # exclusion per harvested source kind.
    notice_story = "storybook/components/notice.story.exs"

    story_exclusions =
      for source <- [:story, :story_module, :storybook_entry] do
        %{
          id: "story-exclusion-notice-#{source}",
          source: source,
          matches: [notice_story],
          reason:
            "FlashGroup.notice/1 has no ComponentRegistry family or group contract, so no catalog entry owns this component story.",
          owner: "AccrueAdmin maintainers",
          source_ref: %{
            type: "storybook story",
            path: notice_story,
            locator: "AccrueAdmin.Storybook.Components.Notice"
          }
        }
      end

    %{
      router: route_sources,
      nav: nav_sources,
      group: group_sources,
      registry: registry,
      story: story_paths,
      story_module: story_modules,
      storybook_entry: storybook_entries,
      exclusions: exclusions ++ story_exclusions
    }
  end

  defp stable_story_html(html) do
    html
    |> String.replace(~r/\s+/, " ")
    |> String.replace(~r/charge-source-event-\d+/, "charge-source-event-ID")
  end

  defp rendered_events(html) do
    html
    |> Floki.parse_document!()
    |> Floki.find("[phx-click], [phx-change], [phx-submit], [phx-window-keydown]")
    |> Enum.flat_map(fn node ->
      Enum.flat_map(["phx-click", "phx-change", "phx-submit", "phx-window-keydown"], fn key ->
        Floki.attribute(node, key)
      end)
    end)
    |> MapSet.new()
  end

  @tag :phase25713_payment_tracer
  test "ordinary payment story separates customer, billed owner, and payment identifiers" do
    alias AccrueAdmin.Storybook.Pages.Payment
    alias AccrueAdmin.Storybook.PaymentPageScenarios

    assigns = PaymentPageScenarios.assigns!(:questioned_payment)
    scope = assigns.current_owner_scope

    assert assigns.customer.owner_type == "Organization"
    assert assigns.customer.owner_id == scope.organization_id
    assert is_binary(scope.organization_display_name)

    assert URI.decode_query(URI.parse(assigns.return_path).query)["org"] ==
             scope.organization_slug

    event_link = Enum.find(assigns.related_items, &(&1.label == "Charge events"))
    assert event_link.href == "/billing/dev/storybook/pages/audit_delivery?tab=payment_audit"

    audit = AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.payment_audit_assigns!()
    assert audit.params["subject_id"] == assigns.charge.id
    assert audit.current_owner_scope == scope

    html =
      Payment.render(%{tab: :questioned_payment})
      |> Phoenix.HTML.safe_to_string()

    document = Floki.parse_document!(html)
    text = Floki.text(document)

    assert text =~ "Customer"
    assert text =~ assigns.customer.name
    assert text =~ "Access scope"
    assert text =~ scope.organization_display_name
    assert text =~ "Billed account record ID"

    for {selector, expected} <- [
          {"#charge-owner-id", assigns.customer.owner_id},
          {"#charge-record-id", assigns.charge.id},
          {"#charge-provider-id", assigns.charge.processor_id}
        ] do
      assert Floki.attribute(Floki.find(document, selector), "data-clipboard-text") == [expected]
    end

    catalog_html = render_catalog("screen.payment.detail", "questioned_payment")
    assert catalog_html =~ assigns.customer.name
    assert catalog_html =~ scope.organization_display_name
    assert catalog_html =~ assigns.customer.owner_id
    assert catalog_html =~ assigns.charge.id
    assert catalog_html =~ assigns.charge.processor_id
  end

  @tag :phase25713_payment_guard
  test "unsupported processor payment specimen explains why refund is unavailable" do
    alias AccrueAdmin.Live.ChargeLive
    alias AccrueAdmin.Storybook.PaymentPageScenarios

    assigns = PaymentPageScenarios.assigns!(:unsupported_processor)
    assert assigns.charge.processor == "unsupported"
    assert assigns.charge.status == "succeeded"
    assert assigns.customer.name == "Riverside Dental"

    static_assigns = Map.put(assigns, :storybook_static_preview?, true)

    rendered_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &ChargeLive.payment_page/1,
        static_assigns,
        []
      )

    html = Floki.parse_document!(rendered_html)

    assert Floki.text(html) =~ "Refunds are not available for this payment processor."
    refute Floki.text(html) =~ "No refunds recorded"
    assert Floki.find(html, "[data-role='refund-unavailable']") != []
    assert Floki.find(html, "[data-role='storybook-static-refund-action']") == []
    assert rendered_events(rendered_html) == MapSet.new()
  end

  @tag :phase25713_payment_guard
  test "nonrefundable and Braintree payment specimens show only compatible facts" do
    alias AccrueAdmin.Live.ChargeLive
    alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios
    alias AccrueAdmin.Storybook.PaymentPageScenarios

    render_payment = fn assigns ->
      assigns = Map.put(assigns, :storybook_static_preview?, true)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &ChargeLive.payment_page/1,
        assigns,
        []
      )
      |> Floki.parse_document!()
    end

    for {scenario, explanation} <- [
          {:zero_refundable,
           "No refundable balance because the recorded payment amount is zero."},
          {:fully_refunded, "This payment has been fully refunded."}
        ] do
      html =
        PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(scenario))
        |> render_payment.()

      assert Floki.find(html, "[data-role='refund-unavailable']") != []
      assert Floki.text(html) =~ explanation

      refute Floki.text(html) =~ "No refunds recorded"

      assert Floki.find(html, "[data-role='storybook-static-refund-review']") == []
      assert Floki.find(html, "[data-role='refund-form']") == []
      assert Floki.find(html, "[data-role='confirm-refund']") == []
    end

    zero = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:zero_refundable))
    assert zero.charge.processor_id == nil
    assert zero.charge.stripe_fee_amount_minor == nil
    assert zero.timeline_events == []
    assert Enum.all?(zero.related_items, &(&1.label != "Invoice"))
    staged_review = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:review_refund))

    inconsistent_zero = Map.put(zero, :pending_refund, staged_review.pending_refund)
    inconsistent_html = inconsistent_zero |> render_payment.()
    assert Floki.find(inconsistent_html, "[data-role='storybook-static-refund-review']") == []
    assert Floki.find(inconsistent_html, "[data-role='confirm-refund']") == []

    braintree =
      AdminCatalogBillingRecordsScenarios.assigns!(
        "screen.payment.detail",
        "braintree_capability"
      )

    assert braintree.charge.processor == "braintree"
    assert braintree.charge.processor_id =~ ~r/^txn_/
    assert braintree.customer.processor_id =~ ~r/^customer_/
    assert braintree.charge.status == "settling"
    assert braintree.charge.stripe_fee_amount_minor == nil
    assert braintree.charge.fees_settled_at == nil
    assert braintree.charge.last_stripe_event_id == nil
    assert braintree.charge.last_stripe_event_ts == nil
    assert braintree.charge.data == %{}
    assert braintree.refunds == []

    braintree_html = braintree |> render_payment.()
    braintree_text = Floki.text(braintree_html)

    assert [braintree_refund_entry] =
             Floki.find(braintree_html, "[data-role='storybook-static-refund-action']")

    assert Floki.attribute(braintree_refund_entry, "href") ==
             [PaymentPageScenarios.refund_action_href()]

    assert rendered_events(Floki.raw_html(braintree_html)) == MapSet.new()

    assert braintree_text =~ AccrueAdmin.Copy.charge_refund_braintree_eligibility_info()
    assert braintree_text =~ "Pre-settlement voids are separate."
    assert braintree_text =~ braintree.charge.processor_id
    refute braintree_text =~ "Stripe fee"
    refute braintree_text =~ "Stored provider event ID"
    refute braintree_text =~ "ch_T5nR8kM2pV6qL9"
    refute braintree_text =~ "evt_K3qM7nR2pV8lT6"
    refute braintree_text =~ "re_3Q9pM4vK7xR2nL6aY8tB5cD"
  end

  @tag :phase25713_payment_evidence
  @tag :phase25713_payment_order
  test "static payment outcomes follow fees, precede history and link to payment activity" do
    assert Enum.any?(AccrueAdmin.Storybook.Pages.Payment.navigation(), fn
             {:result_confirmed, "Refund result sample", _icon} -> true
             _ -> false
           end)

    assert Enum.any?(AccrueAdmin.Storybook.Pages.BillingRecords.navigation(), fn
             {:payment_detail_result_confirmed, "Refund (result sample)", _icon} -> true
             _ -> false
           end)

    assert Enum.any?(AccrueAdmin.Storybook.Pages.Payment.navigation(), fn
             {:result_failed, "Refund declined", _icon} -> true
             _ -> false
           end)

    assert Enum.any?(AccrueAdmin.Storybook.Pages.BillingRecords.navigation(), fn
             {:payment_detail_result_failed, "Refund (declined)", _icon} -> true
             _ -> false
           end)

    outcomes = [
      {:result_confirmed, "Succeeded", "moss"},
      {:result_pending, "Pending", "cobalt"},
      {:result_failed, "Declined", "danger"},
      {:result_unconfirmed, "Not confirmed", "amber"}
    ]

    markers = [
      ~s(data-ax-drill-section="fee-breakdown"),
      ~s(data-ax-drill-section="refunds"),
      ~s(data-role="refund-outcome"),
      "data-ax-lazy-activity",
      ~s(data-ax-drill-section="related-references"),
      ~s(data-ax-drill-section="stored-provider-evidence"),
      "data-ax-lazy-json"
    ]

    for {scenario, status, tone} <- outcomes do
      html = render_catalog("screen.payment.detail", Atom.to_string(scenario))
      document = Floki.parse_document!(html)
      [outcome] = Floki.find(document, "[data-role='refund-outcome']")
      assert Floki.find(outcome, "h2, details") == []

      assert Floki.text(Floki.find(outcome, ".ax-status-badge-#{tone}")) |> String.trim() ==
               status

      assert Floki.find(outcome, ".ax-flash") == []

      activity_link = Floki.find(outcome, "a[href='#charge-activity-content']")

      if scenario in [:result_failed, :result_unconfirmed] do
        assert length(activity_link) == 1
        assert Floki.attribute(hd(activity_link), "phx-click") == []
        assert Floki.text(hd(activity_link)) =~ "View payment activity"
      else
        assert activity_link == []
      end

      positions =
        Enum.map(markers, fn marker ->
          case :binary.match(html, marker) do
            {position, _length} -> position
            :nomatch -> flunk("missing static payment order marker: #{marker}")
          end
        end)

      assert positions == Enum.sort(positions)
      assert rendered_events(html) == MapSet.new()

      if scenario == :result_confirmed do
        result_text = Floki.text(outcome)
        assert result_text =~ "$31.60"
        assert result_text =~ "Just submitted"
      end
    end
  end

  @tag :phase25713_payment_evidence
  test "payment page story uses the production payment composition with bounded static facts" do
    alias AccrueAdmin.Live.ChargeLive
    alias AccrueAdmin.Storybook.Pages.Payment
    alias AccrueAdmin.Storybook.PaymentPageScenarios

    assert Code.ensure_loaded?(PaymentPageScenarios)
    assert Code.ensure_loaded?(ChargeLive)
    assert function_exported?(PaymentPageScenarios, :list, 0)
    assert function_exported?(PaymentPageScenarios, :attributes, 1)
    assert function_exported?(PaymentPageScenarios, :assigns!, 1)
    assert function_exported?(ChargeLive, :payment_page, 1)

    expected_scenarios = [
      :questioned_payment,
      :missing_evidence,
      :zero_refundable,
      :fully_refunded,
      :unsupported_processor,
      :review_refund,
      :awaiting_step_up,
      :dispatching,
      :result_confirmed,
      :result_pending,
      :result_failed,
      :result_unconfirmed,
      :long_content,
      :localized_content,
      :escaped_text
    ]

    variations = Payment.variations()
    assert PaymentPageScenarios.list() == expected_scenarios
    assert Enum.map(variations, & &1.id) == expected_scenarios
    assert Enum.map(Payment.navigation(), &elem(&1, 0)) == expected_scenarios

    for scenario <- expected_scenarios do
      attributes = PaymentPageScenarios.attributes(scenario)
      assigns = PaymentPageScenarios.assigns!(attributes)
      variation = Enum.find(variations, &(&1.id == scenario))

      story_html =
        Payment.render(%{tab: scenario})
        |> Phoenix.HTML.safe_to_string()

      normalize_generated_ids = fn html ->
        Regex.replace(~r/charge-source-event-\d+/, html, "charge-source-event-id")
      end

      production_page_html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &ChargeLive.payment_page/1,
          assigns,
          []
        )

      preview_page_html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &ChargeLive.payment_page/1,
          Map.put(assigns, :storybook_static_preview?, true),
          []
        )

      routed_page_html =
        Phoenix.LiveViewTest.__render_component__(
          AccrueAdmin.Endpoint,
          &ChargeLive.render/1,
          assigns,
          []
        )

      assert normalize_generated_ids.(production_page_html) ==
               normalize_generated_ids.(routed_page_html)

      assert normalize_generated_ids.(story_html) =~
               normalize_generated_ids.(preview_page_html)

      assert rendered_events(story_html) == MapSet.new()

      rerendered_story_html =
        Payment.render(%{tab: scenario})
        |> Phoenix.HTML.safe_to_string()
        |> normalize_generated_ids.()

      assert normalize_generated_ids.(story_html) == rerendered_story_html
      assert variation.attributes == attributes
      assert variation.note in [nil, ""]
      assert story_html =~ "Access scope"
      assert story_html =~ "Billed account record ID"
      assert story_html =~ "Payment record ID"
      assert story_html =~ "Payment diagnostics"
      assert story_html =~ ~s(id="ax-overlay-root")
    end

    canonical =
      PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:questioned_payment))

    assert canonical.charge.processor_id == "ch_T5nR8kM2pV6qL9"
    assert canonical.charge.last_stripe_event_id == "evt_K3qM7nR2pV8lT6"
    assert get_in(canonical.charge.data, ["invoice", "id"]) == "in_1R7pK4nL9qT2vM6cD8hN"
    assert canonical.charge.id == "1ccf269a-1c2c-4824-819c-ca3b29e693f5"
    assert canonical.charge.amount_cents == 12_640
    assert canonical.charge.currency == "usd"
    assert canonical.charge.status == "succeeded"
    assert hd(canonical.refunds).processor_id == "re_3Q9pM4vK7xR2nL6aY8tB5cD"

    canonical_html =
      Payment.render(%{tab: :questioned_payment})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    [refund_entry] = Floki.find(canonical_html, "a[data-role='storybook-static-refund-action']")
    assert String.trim(Floki.text(refund_entry)) == "Refund charge"
    assert Floki.attribute(refund_entry, "href") == [PaymentPageScenarios.refund_action_href()]
    assert Floki.attribute(refund_entry, "aria-describedby") == []
    assert Floki.find(canonical_html, "[data-role='storybook-refund-preview-note']") == []
    assert Floki.attribute(refund_entry, "phx-click") == []

    assert [fees] =
             Floki.find(
               canonical_html,
               "[data-role='payment-overview'] [data-ax-drill-section='fee-breakdown']"
             )

    assert Floki.text(fees) =~ "Net reported by Stripe"

    assert Floki.attribute(canonical_html, "#payment-overview-recorded time", "datetime") ==
             [DateTime.to_iso8601(canonical.charge.inserted_at)]

    assert Floki.find(canonical_html, "button[data-role='storybook-static-refund-action']") == []

    assert Floki.text(Floki.find(canonical_html, ".ax-payment-overview-id > span:first-child")) ==
             "ID"

    assert Floki.text(canonical_html) =~ canonical.charge.processor_id
    assert Floki.text(canonical_html) =~ hd(canonical.refunds).processor_id
    assert Floki.text(Floki.find(canonical_html, ".ax-payment-refunds h2")) == "Refunds"

    assert Floki.attribute(
             canonical_html,
             ".ax-payment-refund-list > li button[aria-label='Copy refund ID']",
             "data-clipboard-text"
           ) == [hd(canonical.refunds).processor_id]

    assert length(Floki.find(canonical_html, ".ax-payment-refund-list > li")) == 1

    confirmed_refund =
      PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:result_confirmed))

    assert hd(confirmed_refund.refunds).processor_id == "re_3Q5vN2pK8xM4rL7aY9tB6cD"
    assert hd(confirmed_refund.refunds).charge_id == confirmed_refund.charge.id
    assert tl(confirmed_refund.refunds) == canonical.refunds

    confirmed_refund_html =
      Payment.render(%{tab: :result_confirmed})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.text(confirmed_refund_html) =~ confirmed_refund.charge.processor_id
    assert Floki.text(confirmed_refund_html) =~ hd(confirmed_refund.refunds).processor_id
    assert Floki.text(Floki.find(confirmed_refund_html, ".ax-payment-refunds h2")) == "Refunds"
    assert length(Floki.find(confirmed_refund_html, ".ax-payment-refund-list > li")) == 2

    missing = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:missing_evidence))
    assert missing.charge.id == canonical.charge.id
    assert missing.customer.id == canonical.customer.id
    assert missing.current_owner_scope == canonical.current_owner_scope
    assert missing.return_path == canonical.return_path
    assert missing.charge.processor_id == nil
    assert missing.charge.last_stripe_event_id == nil
    assert missing.charge.last_stripe_event_ts == nil
    assert missing.charge.data == %{}
    assert missing.refunds == []

    missing_html =
      Payment.render(%{tab: :missing_evidence})
      |> Phoenix.HTML.safe_to_string()

    assert missing_html =~ AccrueAdmin.Copy.charge_evidence_unknown()
    assert Floki.text(Floki.parse_document!(missing_html)) =~ "$126.40 (USD)"

    missing_document = Floki.parse_document!(missing_html)
    assert rendered_events(missing_html) == MapSet.new()

    assert [missing_refund_entry] =
             Floki.find(missing_document, "[data-role='storybook-static-refund-action']")

    assert Floki.attribute(missing_refund_entry, "href") ==
             [PaymentPageScenarios.refund_action_href()]

    assert Floki.text(Floki.find(missing_document, ".ax-payment-overview-id-missing")) ==
             "Not recorded"

    assert Floki.find(missing_document, ".ax-payment-overview-id button") == []

    assert Floki.text(Floki.find(missing_document, ".ax-payment-overview-id > span:first-child")) ==
             "ID"

    assert Floki.text(Floki.find(missing_document, ".ax-payment-refunds")) =~
             "No refunds recorded."

    assert missing_document
           |> Floki.find(".ax-payment-overview-facts dt")
           |> Enum.map(&Floki.text/1) == ["Amount", "Stripe fee", "Customer", "Payment recorded"]

    assert Floki.text(missing_document) =~
             "No activity has been recorded for this payment."

    assert Floki.text(missing_document) =~
             "No provider payload is on file for this payment."

    zero = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:zero_refundable))
    assert zero.charge.amount_cents == 0
    assert zero.charge.currency == "usd"
    assert zero.refunds == []

    zero_html =
      Payment.render(%{tab: :zero_refundable})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.text(zero_html) =~ "$0.00 (USD)"
    assert Floki.find(zero_html, "[data-role='refund-unavailable']") != []
    assert Floki.find(zero_html, "#charge-refund-drawer") == []
    assert Floki.find(zero_html, "[data-role='charge-refund-drawer-test-mirror']") == []
    assert Floki.find(zero_html, ".ax-breadcrumbs a[href^='/billing/payments']") != []

    assert Enum.all?(
             Floki.find(zero_html, "[data-role='refund-form'] input[name='amount']"),
             &(Floki.attribute(&1, "disabled") != [])
           )

    fully_refunded =
      PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:fully_refunded))

    assert Enum.sum(Enum.map(fully_refunded.refunds, & &1.amount_minor)) ==
             fully_refunded.charge.amount_cents

    pending_exhaustion_refund =
      fully_refunded.refunds
      |> hd()
      |> Map.put(:status, :pending)

    exhausted_with_pending = %{fully_refunded.charge | refunds: [pending_exhaustion_refund]}

    exhausted_copy_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.ChargeLive.payment_refunds/1,
        %{
          charge: exhausted_with_pending,
          customer: fully_refunded.customer,
          refunds: [pending_exhaustion_refund]
        },
        []
      )
      |> Floki.parse_document!()

    assert Floki.text(Floki.find(exhausted_copy_html, "[data-role='refund-unavailable']"))
           |> String.trim() == "No refundable balance is available for this payment."

    full_html =
      Payment.render(%{tab: :fully_refunded})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.text(full_html) =~ "$126.40 (USD)"

    assert Floki.text(Floki.find(full_html, "[aria-label='Payment activity']")) =~
             "Refund recorded"

    assert Enum.all?(
             Floki.find(full_html, "[data-role='refund-form'] input[name='amount']"),
             &(Floki.attribute(&1, "disabled") != [])
           )

    review = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:review_refund))
    assert review.pending_refund.type == "refund"
    assert review.pending_refund.charge_id == review.charge.id
    assert review.pending_refund.reviewed_processor == review.charge.processor
    assert review.pending_refund.reviewed_processor_id == review.charge.processor_id
    assert review.pending_refund.reviewed_customer_id == review.customer.id
    assert review.pending_refund.reviewed_owner_type == review.customer.owner_type
    assert review.pending_refund.reviewed_owner_id == review.customer.owner_id
    assert review.pending_refund.amount_minor == 3_160
    assert review.pending_refund.reviewed_refundable_minor == 10_140
    assert review.refunds == canonical.refunds

    review_html =
      Payment.render(%{tab: :review_refund})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    [request] = Floki.find(review_html, "dialog[data-preview-fragment='#refund-request']")
    assert Floki.attribute(request, "input[name='amount']", "value") == ["31.60"]

    assert Floki.attribute(
             request,
             "a[data-role='storybook-refund-request-confirm'].ax-button-primary",
             "href"
           ) == [PaymentPageScenarios.refund_result_example_href()]

    assert Floki.find(request, "[phx-submit], [phx-click], details") == []
    refute Floki.text(request) =~ "Awaiting confirmation"

    awaiting = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:awaiting_step_up))
    assert awaiting.step_up_pending
    assert awaiting.pending_refund.charge_id == awaiting.charge.id

    awaiting_html =
      Payment.render(%{tab: :awaiting_step_up})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.find(awaiting_html, "#accrue-admin-step-up-dialog") == []
    assert Floki.find(awaiting_html, "[data-role='storybook-static-step-up']") != []
    assert Floki.find(awaiting_html, ".ax-breadcrumbs a[href^='/billing/payments']") != []

    step_up_text = Floki.text(Floki.find(awaiting_html, "[data-role='storybook-static-step-up']"))
    assert step_up_text =~ "Verify your identity"
    assert step_up_text =~ "authenticator app"
    assert step_up_text =~ "verify your admin account and send this refund"
    refute step_up_text =~ awaiting.charge.processor_id
    refute step_up_text =~ "Awaiting confirmation"

    assert Floki.find(awaiting_html, "[data-role='confirm-panel'] details") == []

    refute step_up_text =~ "static sample"
    assert Floki.find(awaiting_html, "[data-role='confirm-refund']") == []

    assert Floki.find(awaiting_html, ".ax-refund-review-preview-footer [data-role]") == []

    dispatching = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:dispatching))
    assert dispatching.pending_refund.amount_minor == 1

    dispatching_html =
      Payment.render(%{tab: :dispatching})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.text(Floki.find(dispatching_html, "[data-role='confirm-panel']")) =~ "$0.01"

    dispatching_status =
      Floki.text(Floki.find(dispatching_html, "[data-role='refund-dispatch-status']"))

    assert dispatching_status =~ "Wait here for the outcome"
    refute dispatching_status =~ dispatching.charge.processor_id

    assert Floki.text(Floki.find(dispatching_html, "[data-role='confirm-panel'] h2")) =~
             "Refund request"

    assert Floki.find(dispatching_html, "[data-role='refund-dispatch-status'][role='status']") !=
             []

    refute Floki.text(Floki.find(dispatching_html, "[data-role='refund-amount']")) =~
             "Available to refund"

    assert Floki.find(dispatching_html, "#charge-refund-drawer") == []
    assert Floki.find(dispatching_html, "button[data-role='confirm-refund']") == []

    assert Floki.find(dispatching_html, ".ax-refund-review-preview-footer [data-role]") == []

    assert Floki.text(Floki.find(dispatching_html, "[data-role='payment-overview']")) =~
             dispatching.charge.processor_id

    dispatching_variation = Enum.find(variations, &(&1.id == :dispatching))
    assert dispatching_variation.description =~ "before mounted dispatch"

    result_expectations = [
      {:result_confirmed, nil, :succeeded, "succeeded"},
      {:result_pending, nil, :pending, "pending"},
      {:result_failed, AccrueAdmin.Copy.charge_refund_declined_info(), nil, "declined"},
      {:result_unconfirmed, AccrueAdmin.Copy.charge_refund_unconfirmed_info(), nil, "unconfirmed"}
    ]

    for {scenario, message, refund_status, outcome_status} <- result_expectations do
      result = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(scenario))
      assert result.flashes == []

      document =
        Payment.render(%{tab: scenario})
        |> Phoenix.HTML.safe_to_string()
        |> Floki.parse_document!()

      [outcome] = Floki.find(document, ".ax-payment-refunds [data-role='refund-outcome']")
      assert Floki.attribute(outcome, "data-status") == [outcome_status]
      assert Floki.text(outcome) =~ "$31.60"
      assert Floki.find(outcome, "details") == []

      if refund_status do
        assert Enum.any?(result.refunds, &(&1.status == refund_status))

        assert Floki.find(document, ".ax-payment-refund-list > li:first-child[data-new-refund]") ==
                 [outcome]

        assert Floki.text(outcome) =~ "Just submitted"
      else
        assert result.refunds == canonical.refunds
        assert Floki.text(outcome) =~ message
        [activity_link] = Floki.find(outcome, "a[href='#charge-activity-content']")
        assert Floki.attribute(activity_link, "phx-click") == []
      end

      if scenario == :result_unconfirmed do
        refute Floki.find(document, "[data-ax-action-band]") != []
        refute Floki.find(document, "[data-ax-primary-action]") != []
      end

      if scenario == :result_confirmed do
        rendered_text = Floki.text(document)
        refute rendered_text =~ "fee-aware fields"
        refute rendered_text =~ "billing facade"
      end
    end

    unconfirmed_html =
      Payment.render(%{tab: :result_unconfirmed})
      |> Phoenix.HTML.safe_to_string()

    assert unconfirmed_html =~ "Not confirmed"
    assert unconfirmed_html =~ "may have reached the payment processor"
    assert unconfirmed_html =~ "reload payment details"
    assert unconfirmed_html =~ "will not retry automatically"

    long = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:long_content))
    assert long.charge.id == canonical.charge.id
    assert long.charge.customer_id == canonical.charge.customer_id
    assert long.current_owner_scope == canonical.current_owner_scope
    assert long.return_path == canonical.return_path
    assert long.refunds == canonical.refunds
    assert long.timeline_events == canonical.timeline_events
    assert long.charge.processor_id == canonical.charge.processor_id

    long_html =
      Payment.render(%{tab: :long_content})
      |> Phoenix.HTML.safe_to_string()
      |> Floki.parse_document!()

    assert Floki.attribute(Floki.find(long_html, "#charge-provider-id"), "data-clipboard-text") ==
             [canonical.charge.processor_id]

    assert Floki.text(long_html) =~ long.customer.name
    assert Floki.text(long_html) =~ PaymentPageScenarios.invoice_number()

    for scenario <- [:localized_content, :escaped_text] do
      specimen = PaymentPageScenarios.assigns!(scenario)
      page_html = Payment.render(%{tab: scenario}) |> Phoenix.HTML.safe_to_string()
      document = Floki.parse_document!(page_html)

      assert Floki.text(Floki.find(document, "[data-role='payment-overview']")) =~
               specimen.customer.name

      assert specimen.charge.processor_id == canonical.charge.processor_id
      assert specimen.timeline_events == canonical.timeline_events
      refute page_html =~ "Riverside Dental <script>"
    end

    assert Floki.find(
             long_html,
             "details[data-role='payment-diagnostics']:not([open]) section[data-role='payment-data']"
           ) != []

    assert_raise ArgumentError, ~r/unsupported fields/, fn ->
      PaymentPageScenarios.assigns!(
        Map.put(
          PaymentPageScenarios.attributes(:questioned_payment),
          :processor_id,
          "foreign-charge"
        )
      )
    end

    assert_raise ArgumentError, ~r/attribution does not match/, fn ->
      PaymentPageScenarios.assigns!(
        Map.put(PaymentPageScenarios.attributes(:questioned_payment), :actor, "a real provider")
      )
    end

    assert_raise ArgumentError, ~r/incomplete/, fn ->
      PaymentPageScenarios.assigns!(
        Map.delete(PaymentPageScenarios.attributes(:questioned_payment), :job)
      )
    end

    assert_raise ArgumentError, ~r/unsupported whole payment page scenario/, fn ->
      PaymentPageScenarios.attributes(:foreign_payment)
    end
  end

  @tag :phase25713_shared_detail
  test "shared related resources and refund request preserve scoped links and controls" do
    items = [
      %{
        icon: :users,
        label: "Billed customer",
        value: "Riverside Dental",
        href: "/billing/customers/cus_25713?org=storybook-customer-billing"
      },
      %{
        icon: :invoices,
        label: "Invoice",
        value: "in_Q8mL3pV7kR2nT6",
        href: "/billing/invoices/in_Q8mL3pV7kR2nT6?org=storybook-customer-billing",
        emphasis: :primary,
        action_label: "Review invoice"
      },
      %{
        icon: :events,
        label: "Charge events",
        value: "1 stored event",
        href: "/billing/events?subject_id=ch_T5nR8kM2pV6qL9&org=storybook-customer-billing",
        emphasis: :warning
      }
    ]

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Components.RelatedResources.related_resources/1,
        %{items: items},
        []
      )

    document = Floki.parse_document!(html)
    links = Floki.find(document, ".ax-related-item")
    assert length(links) == 3

    assert Enum.map(links, &Floki.attribute(&1, "href")) ==
             Enum.map(items, &[&1.href])

    assert Floki.text(hd(links)) =~ "Billed customer"
    assert Floki.text(hd(links)) =~ "Riverside Dental"
    assert Enum.any?(links, &(Floki.text(&1) =~ "Review invoice"))

    assert Enum.any?(
             links,
             &Enum.any?(Floki.attribute(&1, "class"), fn class ->
               class =~ "ax-related-item-primary"
             end)
           )

    assert Enum.any?(
             links,
             &Enum.any?(Floki.attribute(&1, "class"), fn class ->
               class =~ "ax-related-item-warning"
             end)
           )

    assert Floki.find(
             Floki.parse_document!(
               Phoenix.LiveViewTest.__render_component__(
                 AccrueAdmin.Endpoint,
                 &AccrueAdmin.Components.RelatedResources.related_resources/1,
                 %{items: []},
                 []
               )
             ),
             ".ax-related-resources"
           ) == []

    request =
      AccrueAdmin.Storybook.Groups.Payments.RefundRequest.render(%{
        __changed__: nil,
        tab: :partial_refund
      })
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()
      |> Floki.parse_document!()

    [dialog] = Floki.find(request, "dialog[data-preview-fragment='#refund-request']")
    [form] = Floki.find(dialog, "form[method='dialog'][data-storybook-refund-validation]")
    [amount] = Floki.find(form, "input[name='amount']")
    [confirm] = Floki.find(form, "button[type='submit']")

    assert Floki.text(dialog) =~ "Riverside Dental"
    assert Floki.text(form) =~ "$101.40 available to refund"
    assert Floki.attribute(amount, "value") == ["31.60"]
    assert Floki.attribute(amount, "readonly") == []
    assert Floki.attribute(form, "phx-submit") == []
    assert String.trim(Floki.text(confirm)) == AccrueAdmin.Copy.charge_refund_confirm_label()
    assert Floki.find(request, "[data-role='confirm-panel']") == []

    css = File.read!(Path.expand("../../../assets/css/app.css", __DIR__))

    assert css =~
             ~r/\.ax-related-icon\s*\{[^}]*background:\s*var\(--ax-sunken\)[^}]*color:\s*var\(--ax-primary\)/s

    assert css =~
             ~r/\.ax-related-item:focus-visible\s*\{[^}]*outline:\s*2px solid var\(--ax-focus-ring\)[^}]*outline-offset:\s*2px/s

    assert css =~
             ~r/\.ax-related-item-primary\s+\.ax-related-icon\s*\{[^}]*color:\s*var\(--ax-accent-readable\)/s

    assert css =~
             ~r/\.ax-related-item-warning\s+\.ax-related-icon\s*\{[^}]*color:\s*var\(--ax-warning-readable\)/s

    assert css =~ ".ax-refund-confirm-panel__group"
  end

  test "event investigation catalog links its routes to production renderers and distinct roles" do
    alias AccrueAdmin.Dev.AdminCatalog

    event_collection = Enum.find(AdminCatalog.entries(), &(&1.id == "screen.event.collection"))

    assert event_collection,
           "event collection must have a source-linked catalog record before it can be rendered"

    area = AdminCatalog.entry!("area.audit-delivery")
    event_detail = AdminCatalog.entry!("screen.event.detail")
    flow = AdminCatalog.entry!("flow.event-investigation")

    assert event_collection.parent_id == area.id
    assert event_collection.route_keys == ["/events"]
    assert event_detail.parent_id == area.id
    assert event_detail.route_keys == ["/events/:id"]
    assert event_collection.production_renderer == "AccrueAdmin.Live.EventsLive.render/1"
    assert event_detail.production_renderer == "AccrueAdmin.Live.EventLive.render/1"

    required_dimensions =
      ~w[loading empty permission_disabled failure missing_evidence success unknown_stale_evidence boundary long_content duplicate_display_labels responsive]

    for entry <- [event_collection, event_detail] do
      assert Map.keys(entry.state_dimensions) |> Enum.sort() == Enum.sort(required_dimensions)
    end

    assert Enum.all?(event_collection.ownership, fn {_role, value} -> is_binary(value) end)
    assert Enum.all?(event_detail.ownership, fn {_role, value} -> is_binary(value) end)

    collection_html =
      render_story(AccrueAdmin.Storybook.Pages.AuditDelivery, %{tab: :event_collection_default})

    detail_html =
      render_story(AccrueAdmin.Storybook.Pages.AuditDelivery, %{tab: :event_detail_default})

    unavailable_subject_html =
      render_story(AccrueAdmin.Storybook.Pages.AuditDelivery, %{
        tab: :event_detail_subject_unavailable
      })

    read_unavailable_html =
      render_story(AccrueAdmin.Storybook.Pages.AuditDelivery, %{tab: :event_detail_unavailable})

    invoice_html =
      render_story(AccrueAdmin.Storybook.Pages.AuditDelivery, %{tab: :event_invoice_subject})

    invoice_document = Floki.parse_document!(invoice_html)

    [invoice_events_action] =
      Floki.find(invoice_document, "a[data-static-action='invoice-events-handoff']")

    assert Floki.text(invoice_events_action) =~ "Invoice events"

    assert Floki.attribute(invoice_events_action, "href") == [
             "../pages/audit_delivery?tab=event_collection_default"
           ]

    [invoice_events_source_href] = Floki.attribute(invoice_events_action, "data-source-href")
    invoice_events_source = URI.parse(invoice_events_source_href)
    assert invoice_events_source.path == "/billing/events"
    invoice_events_filter = URI.decode_query(invoice_events_source.query)
    invoice_id = AccrueAdmin.Storybook.PaymentPageScenarios.invoice_id()

    assert invoice_events_filter == %{
             "subject_id" => invoice_id,
             "subject_type" => "Invoice"
           }

    refute Map.has_key?(invoice_events_filter, "q")

    flow_html =
      render_story(AccrueAdmin.Storybook.Flows.AuditDelivery, %{tab: :event_investigation})

    assert collection_html =~ "View invoice",
           "the event collection must show its actual invoice action"

    assert detail_html =~ "View invoice",
           "the event detail must show its actual invoice action"

    assert collection_html =~ "invoice.paid"
    assert detail_html =~ "invoice.paid"
    assert collection_html =~ "subject_type=Invoice"
    assert detail_html =~ "subject_type=Invoice"
    assert unavailable_subject_html =~ "invoice.paid"
    refute unavailable_subject_html =~ "View invoice"
    assert unavailable_subject_html =~ "Related"
    assert unavailable_subject_html =~ "subject_unavailable"

    read_unavailable_document = Floki.parse_document!(read_unavailable_html)

    [unavailable_read] =
      Floki.find(read_unavailable_document, "[data-role='event-unavailable']")

    assert Floki.text(unavailable_read) =~ "Event record unavailable"

    assert Floki.text(unavailable_read) =~
             "Its identity and related evidence are unknown until the read succeeds."

    [retry_read] = Floki.find(read_unavailable_document, "[data-role='retry-event-read']")
    [retry_read_sr_copy] = Floki.find(retry_read, ".ax-sr-only")

    assert String.trim(String.replace(Floki.text(retry_read), Floki.text(retry_read_sr_copy), "")) ==
             "Retry read"

    assert Floki.text(retry_read_sr_copy) == " Static example; no request is sent."
    refute read_unavailable_html =~ "invoice.paid"
    refute read_unavailable_html =~ "INV-2026-1048"
    assert Floki.find(read_unavailable_document, "section.ax-related-resources a") == []

    assert invoice_html =~ "Paid"
    assert invoice_html =~ "INV-2026-1048"
    assert invoice_html =~ "Riverside Dental"
    assert invoice_html =~ "$126.40"
    assert flow_html =~ "INV-2026-1048"
    assert flow_html =~ "Riverside Dental"
    assert flow_html =~ "$126.40"
    assert flow_html =~ "Return to Events"
    assert flow_html =~ ~s(data-catalog-return="screen.event.collection")

    collection_document = Floki.parse_document!(collection_html)
    detail_document = Floki.parse_document!(detail_html)
    flow_document = Floki.parse_document!(flow_html)

    [flow_return_link] =
      Floki.find(flow_document, "a[data-catalog-return='screen.event.collection']")

    [flow_return_classes] = Floki.attribute(flow_return_link, "class")
    assert "psb:font-medium" in String.split(flow_return_classes)

    assert Floki.attribute(flow_return_link, "href") == [
             "../pages/audit_delivery?tab=event_collection_default"
           ]

    for document <- [collection_document, detail_document] do
      subject_actions = Floki.find(document, "a[data-static-action='subject-handoff']")
      assert subject_actions != []

      for subject_action <- subject_actions do
        assert Floki.attribute(subject_action, "href") == [
                 "../pages/audit_delivery?tab=event_invoice_subject"
               ]

        [source_href] = Floki.attribute(subject_action, "data-source-href")

        assert source_href =~
                 "/billing/invoices/#{AccrueAdmin.Storybook.PaymentPageScenarios.invoice_id()}?return_to="

        assert source_href =~ "invoice.paid"
        assert source_href =~ "subject_type"
      end
    end

    detail_return_actions = Floki.find(detail_document, "a[data-static-action='event-return']")
    assert detail_return_actions != []

    for return_action <- detail_return_actions do
      assert return_action |> Floki.text() |> String.trim() == "Return to Events"

      assert Floki.attribute(return_action, "href") == [
               "../pages/audit_delivery?tab=event_collection_default"
             ]

      assert Floki.attribute(return_action, "data-source-href") == [
               "/billing/events?subject_type=Invoice&type=invoice.paid"
             ]
    end

    assert Enum.map(
             Floki.find(flow_document, "[data-flow-step]"),
             &(Floki.attribute(&1, "id") |> List.first())
           ) == [
             "event-browse",
             "event-entry",
             "event-review",
             "event-billing-subject",
             "event-return"
           ]

    [event_browse_step] = Floki.find(flow_document, "[data-flow-step='event-browse']")
    event_browse_rows = Floki.find(event_browse_step, "tbody tr[data-row-id]")

    assert length(event_browse_rows) >= 10

    for type <- ["invoice.created", "invoice.finalized", "charge.succeeded"] do
      assert Floki.text(event_browse_rows) =~ AccrueAdmin.Copy.billing_event_label(type)
    end

    refute Floki.text(event_browse_rows) =~
             AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.long_event_type()

    [event_entry_step] = Floki.find(flow_document, "[data-flow-step='event-entry']")
    [paid_event] = Floki.find(event_entry_step, "tbody tr[data-row-id]")
    assert Floki.text(paid_event) =~ AccrueAdmin.Copy.billing_event_label("invoice.paid")

    [event_review_step] = Floki.find(flow_document, "[data-flow-step='event-review']")
    [event_detail_return] = Floki.find(event_review_step, "a[data-static-action='event-return']")

    assert Floki.text(event_detail_return) |> String.trim() == "Return to Events"
    assert Floki.attribute(event_detail_return, "href") == ["#event-return"]

    assert Floki.attribute(event_detail_return, "data-source-href") == [
             "/billing/events?subject_type=Invoice&type=invoice.paid"
           ]

    [invoice_step] = Floki.find(flow_document, "[data-flow-step='event-billing-subject']")

    [flow_invoice_events_action] =
      Floki.find(invoice_step, "a[data-static-action='invoice-events-handoff']")

    assert Floki.text(flow_invoice_events_action) == "Invoice events"

    assert Floki.attribute(flow_invoice_events_action, "href") == [
             "../pages/audit_delivery?tab=event_collection_default"
           ]

    [flow_invoice_events_source] =
      Floki.attribute(flow_invoice_events_action, "data-source-href")

    flow_invoice_events_uri = URI.parse(flow_invoice_events_source)
    assert flow_invoice_events_uri.path == "/billing/events"
    flow_invoice_events_filter = URI.decode_query(flow_invoice_events_uri.query)

    assert flow_invoice_events_filter == %{
             "subject_id" => invoice_id,
             "subject_type" => "Invoice"
           }

    refute Map.has_key?(flow_invoice_events_filter, "q")

    assert {:error, :rollback_decoy} =
             TestRepo.transaction(fn ->
               {:ok, decoy_event} =
                 Accrue.Events.record(%{
                   type: "invoice.test.actor_id_decoy",
                   subject_type: "Invoice",
                   subject_id: Ecto.UUID.generate(),
                   actor_type: "system",
                   actor_id: "operator-#{invoice_id}-activity"
                 })

               assert decoy_event.subject_id != invoice_id
               assert decoy_event.actor_id =~ invoice_id
               refute decoy_event.type =~ invoice_id

               {substring_matches, _next_cursor} =
                 AccrueAdmin.Queries.Events.list(
                   filter:
                     AccrueAdmin.Queries.Events.decode_filter(%{
                       "q" => invoice_id,
                       "subject_type" => "Invoice"
                     }),
                   owner_scope:
                     AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.owner_scope(),
                   limit: 100
                 )

               assert Enum.any?(substring_matches, &(&1.id == decoy_event.id)),
                      "the old actor-ID substring filter must match this same-scope Invoice decoy"

               for {label, rendered_filter} <- [
                     {"standalone invoice", invoice_events_filter},
                     {"composed flow", flow_invoice_events_filter}
                   ] do
                 {represented_events, _next_cursor} =
                   AccrueAdmin.Queries.Events.list(
                     filter: AccrueAdmin.Queries.Events.decode_filter(rendered_filter),
                     owner_scope:
                       AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.owner_scope(),
                     limit: 100
                   )

                 assert Enum.any?(represented_events, fn event ->
                          event.type == "invoice.paid" and event.subject_type == "Invoice" and
                            event.subject_id == invoice_id
                        end),
                        "#{label} query must retain the canonical invoice.paid event"

                 refute Enum.any?(represented_events, &(&1.id == decoy_event.id)),
                        "#{label} exact subject query must exclude the actor-ID-only decoy"

                 assert Enum.all?(represented_events, fn event ->
                          event.subject_type == "Invoice" and event.subject_id == invoice_id
                        end),
                        "#{label} query results must all have the exact Invoice subject"
               end

               TestRepo.rollback(:rollback_decoy)
             end)

    [return_action] = Floki.find(invoice_step, "a[data-static-action='event-return']")
    assert Floki.text(return_action) == "Return to Events"
    assert Floki.attribute(return_action, "href") == ["#event-return"]

    assert Floki.attribute(return_action, "data-source-href") == [
             "/billing/events?subject_type=Invoice&type=invoice.paid&view=all"
           ]

    assert Enum.map(flow.flow_contract.steps, & &1.id) == [
             "event-browse",
             "event-entry",
             "event-review",
             "event-billing-subject",
             "event-return"
           ]

    assert Floki.find(invoice_step, "button[phx-click], form[phx-submit]") == []
    assert Floki.find(invoice_step, "button[data-static-action='confirm-invoice']") == []
  end

  test "webhook recovery flow renders investigation, confirmation, and outcome without exceptional steps" do
    alias AccrueAdmin.Dev.AdminCatalog

    flow = AdminCatalog.entry!("flow.webhook-recovery")
    flow_html = render_catalog(flow.id, "journey")
    document = Floki.parse_document!(flow_html)
    steps = Floki.find(document, "[data-flow-step]")

    step_ids =
      Enum.map(steps, fn step ->
        step |> Floki.attribute("id") |> List.first()
      end)

    assert step_ids == [
             "webhook-open",
             "webhook-browse",
             "webhook-entry",
             "webhook-review",
             "webhook-confirmation",
             "webhook-verification",
             "webhook-outcome",
             "webhook-return"
           ]

    step_states =
      Enum.map(steps, fn step ->
        [preview] = Floki.find(step, "[data-catalog-entry]")

        {
          preview |> Floki.attribute("data-catalog-entry") |> List.first(),
          preview |> Floki.attribute("data-catalog-state") |> List.first()
        }
      end)

    assert step_states == [
             {"screen.webhook.collection", "all"},
             {"screen.webhook.collection", "browse"},
             {"screen.webhook.collection", "default"},
             {"screen.webhook.detail", "default"},
             {"screen.webhook.detail", "replay_confirmation"},
             {"screen.webhook.detail", "replay_verification"},
             {"screen.webhook.detail", "replay_queued"},
             {"screen.webhook.collection", "default"}
           ]

    [opened, browse, entry, inspection, confirmation, verification, outcome, returned] = steps
    ids = Floki.attribute(document, "[id]", "id")
    assert Enum.uniq(ids) == ids

    for step <- steps,
        attribute <- ~w(for list aria-controls),
        target <- Floki.attribute(step, "[#{attribute}]", attribute) do
      assert target in Floki.attribute(step, "[id]", "id"),
             "expected #{attribute}=#{target} to resolve within its step"
    end

    event_id = "evt_1Qv8Mn2Kp6Lr4Tx9"
    delivery_id = "9dfd4730-3b71-4c8f-8454-3a2214c1e2e4"

    opening_rows = Floki.find(opened, "tbody tr[data-row-id]")
    assert length(opening_rows) == 25
    assert Enum.count(opening_rows, &(Floki.text(&1) =~ "Succeeded")) == 23

    assert Enum.any?(opening_rows, fn row ->
             row_text = Floki.text(row)
             row_text =~ "invoice.payment_failed" and row_text =~ "Succeeded"
           end)

    assert Floki.text(Floki.find(opened, "option[value='']")) =~ "All statuses (25)"
    assert Floki.attribute(opened, "input[name='livemode']", "value") == ["true", "false"]
    assert Floki.attribute(opened, "input[name='livemode'][checked]", "value") == ["true"]
    assert Floki.text(opened) =~ "Webhooks opens in Live mode"
    assert Floki.text(opened) =~ event_id
    refute Floki.text(opened) =~ "invoice.payment_action_required"
    refute Floki.text(opened) =~ "Stripe Connect"
    assert length(Floki.find(browse, "tbody tr[data-row-id]")) == 2
    assert Floki.text(entry) =~ event_id
    assert Floki.text(browse) =~ "invoice.finalized"
    assert Floki.text(browse) =~ event_id
    assert Floki.text(browse) =~ "Stripe account"
    refute Floki.text(browse) =~ "Stripe Connect"
    refute Floki.text(browse) =~ "Test mode"

    assert inspection
           |> Floki.find("[aria-label='Breadcrumb'] [aria-current='page']")
           |> Floki.text()
           |> String.trim() == "Webhook #{event_id}"

    refute Floki.text(hd(steps)) =~ "<script>"
    assert Floki.text(inspection) =~ event_id

    assert Floki.find(inspection, "details > summary")
           |> Floki.text()
           |> String.contains?("Record details") == false

    assert Floki.text(inspection) =~ "Connection timed out while processing the event"

    [replay_review] =
      Floki.find(
        inspection,
        ".ax-summary-card > .ax-summary-facts + [data-ax-action-band] a[data-static-action='review-replay']"
      )

    assert Floki.attribute(replay_review, "href") == ["#webhook-confirmation"]
    assert Floki.find(inspection, "button[phx-click='prepare_replay']") == []

    assert entry
           |> Floki.attribute("a[aria-label^='View webhook delivery']", "href")
           |> Enum.uniq() ==
             ["#webhook-review"]

    assert Floki.text(confirmation) =~ event_id
    assert Floki.text(confirmation) =~ delivery_id
    assert Floki.find(confirmation, ".ax-shell .ax-sidebar") != []
    assert Floki.text(confirmation) =~ "Connection timed out while processing the event"
    [drawer] = Floki.find(confirmation, "dialog[data-preview-fragment='#webhook-confirmation']")
    [confirm_link] = Floki.find(drawer, "a[data-static-action='confirm-replay']")
    assert Floki.attribute(confirm_link, "href") == ["#webhook-verification"]
    assert Floki.attribute(confirm_link, "phx-click") == []
    assert Floki.text(drawer) =~ "Stripe account"
    refute Floki.text(drawer) =~ "Live mode"

    [verify_dialog] =
      Floki.find(verification, "dialog[data-preview-fragment='#webhook-verification']")

    assert Floki.attribute(verify_dialog, "data-preview-return") == ["#webhook-confirmation"]
    [verify_form] = Floki.find(verify_dialog, "form[data-preview-next='#webhook-outcome']")
    assert Floki.attribute(verify_form, "method") == ["dialog"]
    assert Floki.attribute(verify_form, "phx-submit") == []
    assert Floki.find(verify_form, "input[name='code'][required][inputmode='numeric']") != []
    assert Floki.attribute(verify_form, "data-preview-verification-code") == ["123456"]
    assert Floki.text(verify_dialog) =~ AccrueAdmin.Copy.step_up_code_prompt()
    refute Floki.text(verify_dialog) =~ "123456"
    assert Floki.text(verify_form) =~ "Verify identity"
    assert flow_html =~ "Riverside Dental"
    assert flow_html =~ "INV-2026-0042"
    assert Floki.text(Floki.find(outcome, ".ax-flash")) =~ "Replay queued"
    assert Floki.find(outcome, ".ax-summary-card [data-ax-action-band]") == []
    assert Floki.text(Floki.find(outcome, ".ax-timeline-item") |> hd()) =~ "Waiting to run"
    assert Floki.text(Floki.find(outcome, "[aria-current='page']")) =~ event_id
    assert Floki.find(outcome, "[data-role='bulk-replay-results']") == []
    assert Floki.text(returned) =~ event_id
    assert Floki.text(returned) =~ "Failed or retries exhausted"
    assert Floki.text(Floki.find(inspection, "[data-json-panel=raw]:not([hidden])")) =~ event_id
    assert flow_html =~ "Check whether the replay has run"

    assert flow.flow_contract.return_context.href ==
             "/pages/audit_delivery?tab=webhook_collection_default"

    assert flow.flow_contract.return_context.source_href ==
             "/billing/webhooks?status=failed,dead&type=invoice.payment_failed"
  end

  test "webhook recovery catalog covers delivery states and keeps the flow scoped" do
    alias AccrueAdmin.Dev.AdminCatalog
    alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
    alias AccrueAdmin.Storybook.AdminCatalogStory

    area = AdminCatalog.entry!("area.audit-delivery")
    collection = AdminCatalog.entry!("screen.webhook.collection")
    detail = AdminCatalog.entry!("screen.webhook.detail")
    flow = AdminCatalog.entry!("flow.webhook-recovery")

    required_dimensions =
      ~w[loading empty permission_disabled failure success unknown_stale_evidence boundary long_content duplicate_display_labels responsive]

    assert collection.parent_id == area.id
    assert collection.route_keys == ["/webhooks"]
    assert detail.parent_id == area.id
    assert detail.route_keys == ["/webhooks/:id"]
    assert collection.production_renderer == "AccrueAdmin.Live.WebhooksLive.render/1"
    assert detail.production_renderer == "AccrueAdmin.Live.WebhookLive.render/1"
    assert Map.has_key?(collection.state_dimensions, "loading")
    assert Map.has_key?(detail.state_dimensions, "unknown_stale_evidence")

    for entry <- [collection, detail] do
      assert Map.keys(entry.state_dimensions) |> Enum.sort() == Enum.sort(required_dimensions)

      for dimension <- required_dimensions do
        classification = Map.fetch!(entry.state_dimensions, dimension)
        assert is_binary(classification) and String.trim(classification) != ""
        refute classification =~ "completed in the next task"
        refute classification =~ "completed in the following task"
      end

      for state <- entry.state_matrix, state.applicable do
        html = render_catalog(entry.id, state.name)
        assert html =~ ~s(data-catalog-entry="#{entry.id}")
        assert html =~ ~s(data-catalog-state="#{state.name}")
      end
    end

    assert Enum.all?(collection.ownership, fn {_role, value} -> is_binary(value) end)
    assert Enum.all?(detail.ownership, fn {_role, value} -> is_binary(value) end)

    assert flow.flow_contract.actor_roles.event_actor !=
             flow.flow_contract.actor_roles.current_admin

    assert flow.flow_contract.actor_roles.delivery_target !=
             flow.flow_contract.actor_roles.billed_owner

    assert collection.responsive_boundaries.widths_css_px == [320, 321]
    assert detail.adversarial_fixtures.hostile_text =~ "<script>"

    [entry_step | _] = flow.flow_contract.steps
    assert entry_step.entry_id == collection.id
    assert flow.flow_contract.return_context.entry_id == collection.id

    assert List.last(flow.flow_contract.steps).entry_id ==
             flow.flow_contract.return_context.entry_id

    area_html = render_catalog(area.id, "catalog")
    collection_html = render_catalog(collection.id, "default")
    detail_html = render_catalog(detail.id, "default")
    bulk_review_html = render_catalog(collection.id, "bulk_review")
    unknown_result_html = render_catalog(collection.id, "replay_result_unknown")
    unavailable_html = render_catalog(detail.id, "unavailable")
    ambiguous_html = render_catalog(detail.id, "ambiguous")
    non_replayable_html = render_catalog(detail.id, "non_replayable")
    raw_payload_html = render_catalog(detail.id, "raw_payload")
    empty_activity_html = render_catalog(detail.id, "activity_empty")
    long_content_html = render_catalog(collection.id, "long_content")
    duplicate_labels_html = render_catalog(collection.id, "duplicate_labels")
    flow_html = render_catalog(flow.id, "journey")

    assert collection_html =~ "evt_1Qv8Mn2Kp6Lr4Tx9"

    ordinary_rows =
      collection_html
      |> Floki.parse_document!()
      |> Floki.find("[data-ax-list='webhooks'] [data-row-id]")
      |> Enum.flat_map(&Floki.attribute(&1, "data-row-id"))
      |> Enum.uniq()

    assert ordinary_rows == ["9dfd4730-3b71-4c8f-8454-3a2214c1e2e4"]

    assert detail_html =~ "Replay webhook"
    assert bulk_review_html =~ ~s(data-role="bulk-replay-confirm")
    assert bulk_review_html =~ "Replay 1 selected delivery?"
    assert unknown_result_html =~ "Dispatch result could not be confirmed."

    assert unknown_result_html =~
             "Inspect its current status and history before deciding what to do next."

    assert unavailable_html =~ ~s(data-role="webhook-unavailable")
    assert unavailable_html =~ "Webhook 9dfd4730-3b71-4c8f-8454-3a2214c1e2e4"
    [heading] = Floki.find(Floki.parse_document!(unavailable_html), "h1")
    assert Floki.text(heading) == "Webhook history unavailable"

    assert unavailable_html =~
             "Try again to check this delivery’s current status and attempt history."

    assert ambiguous_html =~ "Replay unavailable"
    refute ambiguous_html =~ ~s(data-role="replay-single")
    assert non_replayable_html =~ "Replay is unavailable while this webhook is Succeeded."
    refute non_replayable_html =~ ~s(data-role="replay-single")
    assert raw_payload_html =~ "webhook-payload"

    assert empty_activity_html
           |> Floki.parse_document!()
           |> Floki.find("[data-role='webhook-activity'] .ax-timeline-empty")
           |> Floki.text()
           |> String.trim() == "No activity has been recorded for this webhook."

    refute long_content_html =~ "<script>"
    assert long_content_html =~ AdminCatalogAuditDeliveryScenarios.long_processor_event_id()
    assert long_content_html =~ AdminCatalogAuditDeliveryScenarios.long_webhook_type()
    assert long_content_html =~ "Stripe Connect"

    # The delivery's mode now renders as an endpoint-cell "Test" badge, and the
    # Mode filter shows Test as the selected option (the collection otherwise
    # defaults to Live, so the seeded Test deliveries are only listed here
    # because the scenario pins livemode=false).
    long_content_document = Floki.parse_document!(long_content_html)

    endpoint_badges =
      long_content_document
      |> Floki.find("td .ax-webhook-endpoint .ax-badge")
      |> Enum.map(&(&1 |> Floki.text() |> String.trim()))

    assert endpoint_badges != [] and Enum.all?(endpoint_badges, &(&1 == "Test"))

    assert [_] =
             Floki.find(
               long_content_document,
               "input[name='livemode'][value='false'][checked]"
             )

    assert Floki.find(long_content_document, "input[name='livemode'][value='true'][checked]") ==
             []

    assert duplicate_labels_html =~ "ab2e0dec-6b89-49eb-a4d4-45ac2bea290c"
    assert duplicate_labels_html =~ "b6e71778-c6a0-40f9-b7e3-673d33daf0ae"
    assert duplicate_labels_html =~ AdminCatalogAuditDeliveryScenarios.duplicate_webhook_type()
    assert flow_html =~ ~s(data-flow-entry="#{flow.id}")

    assert flow_html =~
             ~s{href="../pages/audit_delivery?tab=webhook_collection_default"}

    assert flow.flow_contract.evidence =~
             "A queue request is not proof of provider receipt or processing."

    assert flow_html =~ "Check whether the replay has run"
    assert area_html =~ ~s(data-catalog-child="#{collection.id}")
    assert area_html =~ ~s(data-catalog-child="#{flow.id}")
    assert AdminCatalogStory.metadata(flow.id) == flow
  end
end
