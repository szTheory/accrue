import assert from "node:assert/strict";
import fs from "node:fs";
import { createRequire } from "node:module";
import path from "node:path";
import test from "node:test";
import { fileURLToPath, pathToFileURL } from "node:url";
import { expectedNodeTestIdentities } from "./phase252_reporters.mjs";
import { repositoryRelativePhaseEvidencePath } from "./phase_evidence_path.mjs";
import { readChangedPathsFile, readProjection, selectCases } from "./phase254_selection.mjs";

const root = path.resolve(process.env.PHASE253_REPO_ROOT || path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../.."));
const runnerPath = path.join(root, "scripts/ci/verify_phase253_compositions.mjs");
const testSource = "scripts/ci/verify_phase253_compositions.test.mjs";
const historicalSummarySource = repositoryRelativePhaseEvidencePath(
  "252-production-backed-subscription-stories",
  "252-08-SUMMARY.md",
  { root },
);
const phase253MetadataSources = [
  ...Array.from({ length: 6 }, (_, index) => `253-${String(index + 1).padStart(2, "0")}-PLAN.md`),
  ...Array.from({ length: 6 }, (_, index) => `253-${String(index + 1).padStart(2, "0")}-SUMMARY.md`),
  "253-CONTEXT.md", "253-RESEARCH.md", "253-PATTERNS.md", "253-UI-SPEC.md", "253-VALIDATION.md",
  "253-EDGE-PROBE.json", "253-UI-PROBE.json",
].map((name) => repositoryRelativePhaseEvidencePath("253-real-groups-and-a-whole-subscription-job", name, { root }));
const require = createRequire(import.meta.url);
const browserHelpers = require("../../accrue_admin/e2e/phase253-composition-helpers.js");

// D-32 runs this Node suite in the docs job, independently from the Admin
// producer job that writes accrue_admin/tmp/phase253/manifest.json. Keep the
// pure cell-universe tests on an explicit compiled-manifest fixture; the live
// manifest and browser run are validated by verify_phase253_compositions.mjs
// after their producers run in verify_phase200_admin_guardrails.sh.
const COLLECTION_VARIATION_IDS = Object.freeze([
  "new_host_empty", "filtered_empty", "queue_empty", "one_row", "multiple_rows",
  "page_boundary", "loading", "unavailable", "partial_cursor_error", "incomplete_projection",
]);
const PAGE_VARIATION_IDS = Object.freeze([
  "active", "scheduled_cancellation", "incomplete_evidence", "review_cancel_now",
  "awaiting_step_up", "dispatching", "result_confirmed", "result_pending",
  "result_failed", "result_unconfirmed",
]);

function compiledManifestFixture() {
  const collectionVariations = COLLECTION_VARIATION_IDS.map((variationId) => {
    const scenarioId = variationId === "one_row" ? "launch" : variationId;
    return {
      story_path: "/groups/subscriptions_collection",
      variation_id: variationId,
      collection_state: variationId,
      scenario_id: scenarioId,
      transport_kind: "live_component",
      production_renderer: "AccrueAdmin.Live.SubscriptionsLive.subscriptions_collection/1",
      fact_source: `CadenceSubscriptionFacts.fetch!(:${scenarioId})`,
      proof_lane: "presentation-only",
      direct_path: `/billing/dev/storybook/groups/subscriptions_collection?variation_id=${variationId}`,
      iframe_path: `/billing/dev/storybook/iframe/groups/subscriptions_collection?variation_id=${variationId}`,
      expected: { subscription_id: `subscription-${scenarioId}`, customer_name: `Customer ${scenarioId}` },
    };
  });
  const pageEntries = PAGE_VARIATION_IDS.map((variationId) => ({
    story_path: "/pages/subscription",
    variation_id: variationId,
    transport_kind: "page_story",
    route_parameter: "tab",
    production_renderer: "AccrueAdmin.Live.SubscriptionLive.subscription_page/1",
    fact_source: `CadenceSubscriptionFacts.fetch!(:${variationId})`,
    proof_lane: "presentation-only",
    direct_path: `/billing/dev/storybook/pages/subscription?tab=${variationId}`,
    presentation_snapshot: `fixture-${variationId}`,
    expected: { scenario: variationId, snapshot: `fixture-${variationId}` },
  }));
  return { collection_variations: collectionVariations, page_entries: pageEntries };
}

const wholePageSources = [
  "accrue_admin/lib/accrue_admin/billing_presentation.ex",
  "accrue_admin/lib/accrue_admin/components/app_shell.ex",
  "accrue_admin/lib/accrue_admin/components/breadcrumbs.ex",
  "accrue_admin/lib/accrue_admin/components/detail.ex",
  "accrue_admin/lib/accrue_admin/components/detail_drawer.ex",
  "accrue_admin/lib/accrue_admin/components/dropdown_menu.ex",
  "accrue_admin/lib/accrue_admin/components/flash_group.ex",
  "accrue_admin/lib/accrue_admin/components/id_badge.ex",
  "accrue_admin/lib/accrue_admin/components/json_viewer.ex",
  "accrue_admin/lib/accrue_admin/components/related_resources.ex",
  "accrue_admin/lib/accrue_admin/components/status_badge.ex",
  "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex",
  "accrue_admin/lib/accrue_admin/components/timeline.ex",
  "accrue_admin/lib/accrue_admin/components/timestamp.ex",
  "accrue_admin/lib/accrue_admin/copy.ex",
  "accrue_admin/lib/accrue_admin/copy/locked.ex",
  "accrue_admin/lib/accrue_admin/copy/subscription.ex",
  "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
  "accrue_admin/lib/accrue_admin/owner_scope.ex",
  "accrue_admin/lib/accrue_admin/scoped_path.ex",
  "accrue_admin/lib/accrue_admin/step_up.ex",
  "accrue_admin/lib/accrue_admin/tax_ownership_row.ex",
  "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
  "storybook/pages/subscription.story.exs",
];
const runId = "b".repeat(32);
const manifestDigest = "c".repeat(64);

async function loadRunner() {
  let runner;
  try {
    runner = await import(pathToFileURL(runnerPath));
  } catch {
    assert.fail("focused Phase 253 composition runner must exist and load");
  }
  return runner;
}

function tapReport(identities, options = {}) {
  const rows = identities.map((identity, index) => {
    const skipped = options.skippedIndex === index;
    const failed = options.failedIndex === index;
    const status = failed ? "not ok " : "ok ";
    const suffix = skipped ? " # SKIP required assertion was not executed" : "";
    return status + (index + 1) + " - " + identity + suffix;
  });
  const failed = options.failedIndex == null ? 0 : 1;
  const skipped = options.skippedIndex == null ? 0 : 1;
  const pass = identities.length - failed - skipped;
  return [
    "TAP version 13",
    ...rows,
    "1.." + identities.length,
    "# tests " + identities.length,
    "# pass " + pass,
    "# fail " + failed,
    "# cancelled 0",
    "# skipped " + skipped,
    "# todo 0",
    "",
  ].join("\n");
}

function tapSpec(runner, overrides = {}) {
  const identities = expectedNodeTestIdentities(root, [testSource]);
  return {
    id: "contract-fixture",
    sources: [testSource],
    reporter: { kind: "node-tap", testFiles: [testSource] },
    assertion_bindings: {
      runner_contract: ["focused Phase 253 composition runner exposes its bounded serial acceptance plan"],
    },
    ...overrides,
    identities,
  };
}

function tapExecution(runner, spec, overrides = {}) {
  const identities = spec.identities || expectedNodeTestIdentities(root, spec.reporter.testFiles);
  return {
    run_id: runId,
    exitCode: 0,
    stdout: tapReport(identities),
    manifest_sha256: manifestDigest,
    source_digests: Object.fromEntries(spec.sources.map((source) => [source, runner.fileDigest(root, source)])),
    ...overrides,
  };
}

test("focused Phase 253 composition runner exposes its bounded serial acceptance plan", async () => {
  const runner = await loadRunner();
  assert.equal(typeof runner.buildCommandPlan, "function");
  assert.equal(typeof runner.validateLaneEvidence, "function");
  assert.equal(typeof runner.executeCommandSequence, "function");
});

test("composition fan-out is bounded, explicit and off by default (CIQ-02 D-13, D-24 step 3)", async () => {
  const runner = await loadRunner();
  const plan = (browserWorkers) => runner.buildCommandPlan({
    id: runId,
    adminBuildPath: "/tmp/phase253-contract/mix-build",
    outputDirectory: "/tmp/phase253-contract/output",
    ...(browserWorkers === undefined ? {} : { browserWorkers }),
  });
  const browser = (rows) => rows.find(({ id }) => id === "phase253-compositions-browser");
  const defaultPlan = plan();
  const browserSpec = browser(defaultPlan);
  const compositionReport = browserSpec.env.PLAYWRIGHT_JSON_OUTPUT_FILE;
  const designReport = defaultPlan.find(({ id }) => id === "phase254-design-browser").env.PLAYWRIGHT_JSON_OUTPUT_FILE;
  assert.equal(browserSpec.env.PLAYWRIGHT_OUTPUT_DIR, path.join("/tmp/phase253-contract/output", "playwright-output"));
  assert.equal(compositionReport, path.join("/tmp/phase253-contract/output", "playwright-reports", "phase253-compositions.json"));
  assert.equal(designReport, path.join("/tmp/phase253-contract/output", "playwright-reports", "phase254-design.json"));
  assert.ok(!compositionReport.startsWith(`${browserSpec.env.PLAYWRIGHT_OUTPUT_DIR}${path.sep}`));
  assert.ok(!designReport.startsWith(`${browserSpec.env.PLAYWRIGHT_OUTPUT_DIR}${path.sep}`));
  assert.notEqual(compositionReport, designReport);
  // Default: the unchanged serial run, no worker flag, display string as before.
  assert.ok(!browser(plan()).args.some((arg) => arg.startsWith("--workers")));
  assert.ok(!browser(plan()).display.includes("--workers"));
  assert.deepEqual(plan().map(({ id }) => id), runner.REQUIRED_COMMAND_IDS);
  // Enabled: the flag sits after --reporter=json and before the specs, the inventory is unchanged.
  const fanned = browser(plan(3));
  const reporterAt = fanned.args.indexOf("--reporter=json");
  assert.equal(fanned.args[reporterAt + 1], "--workers=3");
  assert.ok(fanned.args.indexOf("e2e/subscription-compositions-phase253.spec.js") > reporterAt + 1);
  assert.match(fanned.display, / --workers=3 e2e\/subscription-compositions-phase253\.spec\.js/);
  assert.deepEqual(plan(3).map(({ id }) => id), runner.REQUIRED_COMMAND_IDS);
  assert.doesNotThrow(() => runner.assertRequiredCommandPlan(plan(3)));
  // Out-of-range and non-integer worker counts are refused.
  for (const bad of [0, -1, 5, 2.5, "3", null]) assert.throws(() => plan(bad), /browser workers must be an integer/, String(bad));
  // The environment knob: unset or empty is serial; 1 to MAX is accepted; anything else is refused.
  assert.equal(runner.resolveCompositionWorkers({}), 1);
  assert.equal(runner.resolveCompositionWorkers({ PHASE254_COMPOSITION_WORKERS: "" }), 1);
  assert.equal(runner.resolveCompositionWorkers({ PHASE254_COMPOSITION_WORKERS: "3" }), 3);
  assert.equal(runner.resolveCompositionWorkers({ PHASE254_COMPOSITION_WORKERS: String(runner.MAX_COMPOSITION_WORKERS) }), runner.MAX_COMPOSITION_WORKERS);
  for (const bad of ["0", "01", "-2", "5", "3.5", "three", "3 --retries=2", "3;rm"]) {
    assert.throws(() => runner.resolveCompositionWorkers({ PHASE254_COMPOSITION_WORKERS: bad }), /PHASE254_COMPOSITION_WORKERS/, bad);
  }
});

test("only the composition cells project is fully parallel; every other run of the lab config stays serial", () => {
  const config = fs.readFileSync(path.join(root, "accrue_admin/playwright.phase252.config.js"), "utf8");
  assert.match(config, /^  workers: 1,$/m, "the top-level worker count stays 1");
  assert.match(config, /^  fullyParallel: false,$/m);
  const projectAt = (name) => config.slice(config.indexOf(`name: "${name}"`), config.indexOf(`name: "${name}"`) + 900).split(/\n    \},?\n/)[0];
  assert.match(projectAt("phase252-owned-review"), /fullyParallel: true/);
  assert.doesNotMatch(projectAt("phase252-owned-stories"), /fullyParallel/);
  assert.doesNotMatch(projectAt("phase254-reconcile"), /fullyParallel/);
  const runner = fs.readFileSync(path.join(root, "scripts/ci/verify_phase200_admin_guardrails.sh"), "utf8");
  assert.match(runner, /^export PHASE254_COMPOSITION_WORKERS=3$/m);
});

test("the runner has a finite serial lane inventory with unique disposable resources", async () => {
  const runner = await loadRunner();
  const plan = runner.buildCommandPlan({
    id: runId,
    adminBuildPath: "/tmp/phase253-contract/mix-build",
    outputDirectory: "/tmp/phase253-contract/output",
  });
  assert.deepEqual(plan.map(({ id }) => id), runner.REQUIRED_COMMAND_IDS);
  assert.doesNotThrow(() => runner.assertRequiredCommandPlan(plan));

  const mutable = plan.filter(({ lane }) => lane === "admin-test" || lane === "admin-review-browser");
  assert.equal(new Set(mutable.map(({ partition }) => partition)).size, mutable.length);
  assert.ok(mutable.every(({ partition }) => /^\d{8,16}$/.test(partition)));
  for (const lane of plan.filter(({ lane }) => lane === "admin-test")) {
    assert.ok(lane.args.includes("scripts/dev/phase252_lab.mjs"));
    assert.ok(lane.args.includes("--lane"));
    assert.equal(lane.args[lane.args.indexOf("--lane") + 1], "admin-test");
    assert.ok(lane.args.at(-1).includes("cd accrue_admin &&"));
    assert.equal(lane.env.PHASE252_TAP_REPORT, "1");
  }
  const browserArgs = plan.find(({ id }) => id === "phase253-compositions-browser").args;
  assert.deepEqual(
    browserArgs.slice(-2),
    ["e2e/subscription-compositions-phase253.spec.js", "e2e/subscription-compositions-reconcile-phase254.spec.js"],
    "the cells spec runs with the dependent phase254-reconcile spec in the same browser lane",
  );
  assert.ok(plan.find(({ id }) => id === "phase253-acceptance-contract").reporter.testFiles.includes("scripts/ci/generate_phase253_acceptance.test.mjs"));
  assert.throws(() => runner.assertRequiredCommandPlan(plan.slice(1)), /finite Phase 253 lane inventory/);
});

test("the lane sequence is awaited in order and stops after the first failed command", async () => {
  const runner = await loadRunner();
  const commands = [{ id: "one" }, { id: "two" }, { id: "three" }];
  const calls = [];
  const snapshots = [];
  const result = await runner.executeCommandSequence(
    commands,
    async ({ id }) => {
      calls.push(id);
      return { exitCode: id === "two" ? 1 : 0 };
    },
    async ({ status }) => snapshots.push(status),
  );
  assert.deepEqual(calls, ["one", "two"]);
  assert.deepEqual(snapshots, ["running", "failed"]);
  assert.equal(result.status, "failed");
  assert.equal(snapshots.includes("passed"), false);
});

test("TAP evidence binds exact executed test identities and rejects missing, failed, skipped, or forged records", async () => {
  const runner = await loadRunner();
  const spec = tapSpec(runner);
  const accepted = runner.validateLaneEvidence(spec, tapExecution(runner, spec), {
    root,
    expectedRunId: runId,
    expectedSourceDigests: { [testSource]: runner.fileDigest(root, testSource) },
    expectedManifestDigest: manifestDigest,
  });
  assert.equal(accepted.test_count, spec.identities.length);
  assert.equal(accepted.skipped, 0);
  assert.deepEqual(accepted.assertion_refs, ["runner_contract"]);
  assert.ok(accepted.assertion_bindings.runner_contract.length > 0);

  assert.throws(() => runner.validateLaneEvidence(spec, tapExecution(runner, spec, { stdout: "" }), {
    root, expectedRunId: runId, expectedManifestDigest: manifestDigest,
  }), /missing or empty/);
  assert.throws(() => runner.validateLaneEvidence(spec, tapExecution(runner, spec, {
    exitCode: 1,
  }), { root, expectedRunId: runId }), /command failed with exit/);
  assert.throws(() => runner.validateLaneEvidence(spec, tapExecution(runner, spec, {
    stdout: tapReport(spec.identities, { skippedIndex: 0 }),
  }), { root, expectedRunId: runId }), /skipped|TODO/);

  const fakeAssertionSpec = {
    ...spec,
    assertion_bindings: { fabricated_assertion: ["not an executed test identity"] },
  };
  assert.throws(() => runner.validateLaneEvidence(fakeAssertionSpec, tapExecution(runner, fakeAssertionSpec), {
    root, expectedRunId: runId,
  }), /no matching executed reporter identity/);
  assert.throws(() => runner.validateLaneEvidence(spec, tapExecution(runner, spec, {
    assertion_refs: ["fabricated_assertion"],
  }), { root, expectedRunId: runId }), /assertion references/);
});

test("TAP evidence rejects wrong-run and stale-source results", async () => {
  const runner = await loadRunner();
  const spec = tapSpec(runner);
  const expectedSourceDigests = { [testSource]: runner.fileDigest(root, testSource) };
  assert.throws(() => runner.validateLaneEvidence(spec, tapExecution(runner, spec, {
    run_id: "d".repeat(32),
  }), { root, expectedRunId: runId, expectedSourceDigests }), /different run/);
  assert.throws(() => runner.validateLaneEvidence(spec, tapExecution(runner, spec, {
    source_digests: { [testSource]: "e".repeat(64) },
  }), { root, expectedRunId: runId, expectedSourceDigests }), /source digest is missing or stale/);
});

test("TAP freshness rejects stale production copy and component digests", async () => {
  const runner = await loadRunner();
  for (const source of wholePageSources) {
    const spec = tapSpec(runner, { sources: [testSource, source] });
    const expectedSourceDigests = Object.fromEntries(
      spec.sources.map((entry) => [entry, runner.fileDigest(root, entry)]),
    );
    const execution = tapExecution(runner, spec, {
      source_digests: { ...expectedSourceDigests, [source]: "e".repeat(64) },
    });
    assert.throws(
      () => runner.validateLaneEvidence(spec, execution, { root, expectedRunId: runId, expectedSourceDigests }),
      /source digest is missing or stale/,
      `stale digest for ${source} must be rejected`,
    );
  }
});

function playwrightReport(identities, reconcileTitle = null) {
  return {
    status: "passed",
    stats: { expected: identities.length, unexpected: 0, skipped: 0, flaky: 0, duration: 1234.5 },
    errors: [],
    suites: [{
      specs: identities.map((title, index) => ({
        title,
        ok: true,
        tests: [{
          projectName: title === reconcileTitle ? "phase254-reconcile" : "phase252-owned-review",
          expectedStatus: "passed",
          results: [{ status: "passed", retry: 0, duration: 100 + index }],
        }],
      })),
    }],
  };
}

function browserFixture(runner, resultPath) {
  const css = "accrue_admin/priv/static/storybook.css";
  const js = "accrue_admin/priv/static/storybook.js";
  const digests = {
    [testSource]: runner.fileDigest(root, testSource),
    [css]: runner.fileDigest(root, css),
    [js]: runner.fileDigest(root, js),
  };
  const collectionIdentity = (scenarioId, suffix) => ({
    story_path: "/groups/subscriptions_collection",
    renderer: "AccrueAdmin.Live.SubscriptionsLive.subscriptions_collection/1",
    fact_source: `CadenceSubscriptionFacts.fetch!(:${scenarioId})`,
    proof_lane: "presentation-only",
    expected_facts: {
      subscription_id: `subscription-${suffix}`,
      customer_name: `Customer ${suffix}`,
      amount_state: "unavailable",
    },
  });
  const keys = [
    {
      key: "one_row::breakpoint::767::light", case_kind: "breakpoint",
      executed_test: "one_row | breakpoint edge | 767px | light", variation_id: "one_row", scenario_id: "launch",
      width: 767, viewport: { width: 767, container_width: null }, theme: "light",
      url: "/billing/dev/storybook/iframe/groups/subscriptions_collection?variation_id=one_row",
      source_identity: collectionIdentity("launch", "one-row"),
    },
    {
      key: "filtered_empty::breakpoint::768::dark", case_kind: "breakpoint",
      executed_test: "filtered_empty | breakpoint edge | 768px | dark", variation_id: "filtered_empty", scenario_id: "growing_team",
      width: 768, viewport: { width: 768, container_width: null }, theme: "dark",
      url: "/billing/dev/storybook/iframe/groups/subscriptions_collection?variation_id=filtered_empty",
      source_identity: collectionIdentity("growing_team", "filtered-empty"),
    },
    {
      key: "one_row::viewport::320::light", case_kind: "viewport",
      executed_test: "one_row | viewport | 320px | light", variation_id: "one_row", scenario_id: "launch",
      width: 320, viewport: { width: 320, container_width: null }, theme: "light",
      url: "/billing/dev/storybook/iframe/groups/subscriptions_collection?variation_id=one_row",
      source_identity: collectionIdentity("launch", "one-row"),
    },
    {
      key: "one_row::viewport::1280::dark", case_kind: "viewport",
      executed_test: "one_row | viewport | 1280px | dark", variation_id: "one_row", scenario_id: "launch",
      width: 1280, viewport: { width: 1280, container_width: null }, theme: "dark",
      url: "/billing/dev/storybook/iframe/groups/subscriptions_collection?variation_id=one_row",
      source_identity: collectionIdentity("launch", "one-row"),
    },
    {
      key: "geometry::negative-controls::320::light", case_kind: "geometry_negative_controls",
      executed_test: "geometry controls detect hidden essential content and page overflow",
      variation_id: "one_row", scenario_id: "launch", width: 320,
      viewport: { width: 320, container_width: null }, theme: "light",
      url: "/billing/dev/storybook/iframe/groups/subscriptions_collection?variation_id=one_row",
      source_identity: collectionIdentity("launch", "one-row"),
    },
  ];
  const cases = keys.map((definition) => {
    const { key, case_kind, variation_id } = definition;
    const assertionIds = case_kind === "geometry_negative_controls"
      ? ["geometry_detected"]
      : case_kind === "breakpoint"
        ? [variation_id === "one_row" ? "actual_transition" : "filtered_empty_layout"]
        : ["cell_rendered"];
    return {
      ...definition,
      key,
      case_kind,
      run_id: runId,
      manifest_sha256: manifestDigest,
      completed_at: "2026-10-27T20:00:00.000Z",
      status: "passed",
      assertion_ids: assertionIds,
      served_assets: { css_sha256: digests[css], js_sha256: digests[js], verified: true },
      negative_controls: case_kind === "geometry_negative_controls"
        ? { hidden_essential_detected: true, page_overflow_detected: true }
        : undefined,
    };
  });
  const reconciliation = "reconciles the fixture browser cells";
  const spec = {
    id: "browser-fixture",
    sources: Object.keys(digests),
    reporter: { kind: "playwright-json" },
    assertion_bindings: {
      rendered_cells: ["viewport"],
      breakpoint_controls: ["breakpoint"],
      geometry_negative_controls: ["geometry_negative_controls"],
      manifest_reconciliation: ["__reconciliation__"],
    },
    browser_contract: {
      expected_cell_definitions: () => keys,
      reconciliation_title: reconciliation,
      asset_paths: [css, js],
      assertion_ids: {
        viewport: ["cell_rendered"],
        breakpoint: {
          one_row: ["actual_transition"],
          filtered_empty: ["filtered_empty_layout"],
        },
        geometry_negative_controls: ["geometry_detected"],
      },
      result_path: resultPath,
    },
  };
  const result = {
    schema_version: 1,
    run_id: runId,
    manifest_sha256: manifestDigest,
    human_judgment: false,
    proof_lane: "actual direct browser presentation; no mounted-effect claims",
    expected_case_keys: keys.map(({ key }) => key),
    source_and_asset_sha256: { [css]: digests[css], [js]: digests[js] },
    cases,
  };
  const report = playwrightReport([...cases.map(({ executed_test }) => executed_test), reconciliation], reconciliation);
  return { spec, result, report, digests, keys, cases, reconciliation };
}

test("browser evidence accepts the complete cell control and rejects duplicates, pooled runs, and stale assets", async () => {
  const runner = await loadRunner();
  const resultPath = "accrue_admin/tmp/phase253/ci-results/contract-browser-result.json";
  const fixture = browserFixture(runner, resultPath);
  const absoluteResultPath = path.join(root, resultPath);
  fs.mkdirSync(path.dirname(absoluteResultPath), { recursive: true });
  fs.writeFileSync(absoluteResultPath, JSON.stringify(fixture.result), { mode: 0o600 });
  try {
    const execution = {
      run_id: runId,
      exitCode: 0,
      stdout: JSON.stringify(fixture.report),
      manifest_sha256: manifestDigest,
      source_digests: fixture.digests,
    };
    const accepted = runner.validateLaneEvidence(fixture.spec, execution, {
      root,
      expectedRunId: runId,
      expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest,
      browserResult: fixture.result,
      expectedBrowserCells: fixture.keys,
    });
    assert.equal(accepted.test_count, 6);
    assert.equal(accepted.browser_cells.length, 5);
    // Phase 254 (CIQ-04): the lane evidence keeps every test's duration and the report's stats.duration.
    assert.equal(accepted.durations.length, 6);
    assert.deepEqual(accepted.durations.map((entry) => entry.duration_ms), [100, 101, 102, 103, 104, 105]);
    assert.deepEqual(accepted.durations.map((entry) => entry.identity), accepted.test_identities);
    assert.equal(accepted.stats_duration_ms, 1234.5);
    assert.deepEqual(accepted.assertion_refs, ["breakpoint_controls", "geometry_negative_controls", "manifest_reconciliation", "rendered_cells"]);

    const validateBrowser = (browserResult, stdout = execution.stdout) => runner.validateLaneEvidence(fixture.spec, {
      ...execution,
      stdout,
    }, {
      root, expectedRunId: runId, expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest, browserResult, expectedBrowserCells: fixture.keys,
    });
    const titleSwap = structuredClone(fixture.result);
    [titleSwap.cases[0].executed_test, titleSwap.cases[1].executed_test] =
      [titleSwap.cases[1].executed_test, titleSwap.cases[0].executed_test];
    assert.deepEqual(
      titleSwap.cases.map(({ executed_test }) => executed_test).sort(),
      fixture.result.cases.map(({ executed_test }) => executed_test).sort(),
      "swapping titles preserves the unordered Playwright identity set",
    );
    assert.throws(() => validateBrowser(titleSwap), /exact definition/);

    const attributionMutations = [
      ["case kind", (row) => { row.case_kind = "container"; }],
      ["scenario", (row) => { row.scenario_id = "launch"; }],
      ["variation", (row) => { row.variation_id = "one_row"; }],
      ["route", (row) => { row.url = "/billing/dev/storybook/iframe/wrong"; }],
      ["renderer", (row) => { row.source_identity.renderer = "Wrong.Renderer/1"; }],
      ["fact source", (row) => { row.source_identity.fact_source = "CadenceSubscriptionFacts.fetch!(:wrong)"; }],
      ["proof lane", (row) => { row.source_identity.proof_lane = "provider-completion"; }],
      ["expected facts", (row) => { row.source_identity.expected_facts.customer_name = "Invented Customer"; }],
    ];
    for (const [label, mutate] of attributionMutations) {
      const changed = structuredClone(fixture.result);
      mutate(changed.cases[1]);
      assert.equal(browserHelpers.matchesExpectedBrowserCell(changed.cases[1], fixture.keys[1]), false, `${label} mutation changes the exact cell binding`);
      assert.throws(() => validateBrowser(changed), /kind|exact definition/, `${label} mutation must fail closed`);
    }

    // Phase 254 D-13: the reconcile identity must execute in the dependent project.
    const wrongReconcileProject = structuredClone(fixture.report);
    wrongReconcileProject.suites[0].specs.at(-1).tests[0].projectName = "phase252-owned-review";
    assert.throws(() => validateBrowser(fixture.result, JSON.stringify(wrongReconcileProject)), /did not execute in the phase254-reconcile project/);
    const cellInReconcileProject = structuredClone(fixture.report);
    cellInReconcileProject.suites[0].specs[0].tests[0].projectName = "phase254-reconcile";
    assert.throws(() => validateBrowser(fixture.result, JSON.stringify(cellInReconcileProject)), /did not execute in the phase252-owned-review project/);
    const unnamedProject = structuredClone(fixture.report);
    delete unnamedProject.suites[0].specs.at(-1).tests[0].projectName;
    assert.throws(() => validateBrowser(fixture.result, JSON.stringify(unnamedProject)), /did not execute in the phase254-reconcile project: undefined/);

    const missingIdentity = structuredClone(fixture.report);
    delete missingIdentity.suites[0].specs[0].title;
    assert.throws(() => runner.validateLaneEvidence(fixture.spec, {
      ...execution,
      stdout: JSON.stringify(missingIdentity),
    }, {
      root, expectedRunId: runId, expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest, browserResult: fixture.result, expectedBrowserCells: fixture.keys,
    }), /spec identity/);

    const retried = structuredClone(fixture.report);
    retried.suites[0].specs[0].tests[0].results[0].retry = 1;
    assert.throws(() => runner.validateLaneEvidence(fixture.spec, {
      ...execution,
      stdout: JSON.stringify(retried),
    }, {
      root, expectedRunId: runId, expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest, browserResult: fixture.result, expectedBrowserCells: fixture.keys,
    }), /retried/);

    const duplicate = structuredClone(fixture.result);
    duplicate.cases[1].key = duplicate.cases[0].key;
    assert.throws(() => runner.validateLaneEvidence(fixture.spec, execution, {
      root, expectedRunId: runId, expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest, browserResult: duplicate, expectedBrowserCells: fixture.keys,
    }), /mismatch|duplicate|pooled/i);

    const pooled = structuredClone(fixture.result);
    pooled.cases.pop();
    assert.throws(() => runner.validateLaneEvidence(fixture.spec, execution, {
      root, expectedRunId: runId, expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest, browserResult: pooled, expectedBrowserCells: fixture.keys,
    }), /incomplete, pooled, or contains extra cells/);

    const wrongRun = structuredClone(fixture.result);
    wrongRun.cases[0].run_id = "d".repeat(32);
    assert.throws(() => runner.validateLaneEvidence(fixture.spec, execution, {
      root, expectedRunId: runId, expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest, browserResult: wrongRun, expectedBrowserCells: fixture.keys,
    }), /different run|failed, stale, or pooled/);

    const staleAsset = structuredClone(fixture.result);
    staleAsset.cases[0].served_assets.css_sha256 = "f".repeat(64);
    assert.throws(() => runner.validateLaneEvidence(fixture.spec, execution, {
      root, expectedRunId: runId, expectedSourceDigests: fixture.digests,
      expectedManifestDigest: manifestDigest, browserResult: staleAsset, expectedBrowserCells: fixture.keys,
    }), /differs from the current compiled asset bytes/);
  } finally {
    fs.rmSync(absoluteResultPath, { force: true });
  }
});

test("browser helper binds all 161 full cell keys from the compiled-manifest fixture", () => {
  const manifest = compiledManifestFixture();
  const definitions = browserHelpers.createExpectedBrowserCellDefinitions(manifest);
  const results = {
    run_id: runId,
    expected_case_keys: definitions.map(({ key }) => key),
    cases: definitions.map((definition) => ({
      ...definition,
      run_id: runId,
      manifest_sha256: manifestDigest,
      status: "passed",
      assertion_ids: ["contract-cell"],
      served_assets: { verified: true },
    })),
  };
  assert.deepEqual(browserHelpers.reconcileResults(results, manifest, manifestDigest), []);

  const swappedTitles = structuredClone(results);
  [swappedTitles.cases[0].executed_test, swappedTitles.cases[1].executed_test] =
    [swappedTitles.cases[1].executed_test, swappedTitles.cases[0].executed_test];
  assert.deepEqual(
    swappedTitles.cases.map(({ executed_test }) => executed_test).sort(),
    results.cases.map(({ executed_test }) => executed_test).sort(),
    "title swapping leaves the aggregate executed-title set intact",
  );
  assert.ok(browserHelpers.reconcileResults(swappedTitles, manifest, manifestDigest).some((error) => /exact definition/.test(error)));

  const wrongCollectionFacts = structuredClone(results);
  wrongCollectionFacts.cases[0].source_identity.expected_facts.customer_name = "Wrong Customer";
  assert.ok(browserHelpers.reconcileResults(wrongCollectionFacts, manifest, manifestDigest).some((error) => /exact definition/.test(error)));
});

// --- Phase 254 CIQ-02 (D-11/D-14): the lane executes exactly the reported selection ------------------------

const selectionReportDirectory = path.join(root, "accrue_admin/tmp/phase254");

function compiledDefinitions() {
  const manifest = compiledManifestFixture();
  return { manifest, definitions: browserHelpers.createExpectedBrowserCellDefinitions(manifest) };
}

// A real report from the committed projection and the collection-only fixture (the same
// input the local verification and the wave-boundary gate use).
function collectionOnlyReport() {
  const { projection, projectionSha256 } = readProjection(root);
  const read = readChangedPathsFile("scripts/ci/fixtures/phase254-selection/collection-only.txt", { root });
  return selectCases({
    projection,
    run: read.run,
    changedPaths: read.changedPaths,
    fullReasons: read.fullReasons,
    projectionSha256,
    selectorSha256: null,
    fixtureSource: read.fixtureSource,
  });
}

function withReportFile(report, fn) {
  fs.mkdirSync(selectionReportDirectory, { recursive: true });
  const file = path.join(selectionReportDirectory, `selection-contract-${process.pid}-${Math.random().toString(16).slice(2)}.json`);
  fs.writeFileSync(file, JSON.stringify(report));
  try {
    return fn(path.relative(root, file));
  } finally {
    fs.rmSync(file, { force: true });
  }
}

test("with no selection file the lane expects every compiled cell in full mode", () => {
  const { definitions } = compiledDefinitions();
  assert.equal(definitions.length, 161);
  for (const env of [{}, { PHASE254_SELECTION: "" }]) {
    const selection = browserHelpers.resolveSelection(definitions, { env, root });
    assert.equal(selection.mode, "full");
    assert.equal(selection.selected_keys.length, 161);
    assert.deepEqual(selection.excluded_keys, []);
    assert.deepEqual(selection.block, { report_sha256: null, mode: "full", selected_count: 161, total_count: 161, reason: "no-selection-file" });
  }
});

test("the lane registers exactly the selected case ids from a collection-only selection report", () => {
  const { definitions } = compiledDefinitions();
  const report = collectionOnlyReport();
  assert.equal(report.mode, "affected", "positive control: the fixture selects a strict subset");
  assert.ok(report.excluded.length > 0);
  withReportFile(report, (reportPath) => {
    const selection = browserHelpers.resolveSelection(definitions, { env: { PHASE254_SELECTION: reportPath }, root });
    assert.equal(selection.mode, "affected");
    assert.equal(selection.block.selected_count, report.selected.length);
    assert.ok(selection.block.selected_count < 161);
    assert.equal(selection.block.total_count, 161);
    assert.match(selection.block.report_sha256, /^[a-f0-9]{64}$/);
    assert.deepEqual([...selection.selected_keys].sort(), report.selected.map((item) => item.id).sort());
    assert.deepEqual([...selection.excluded_keys].sort(), report.excluded.map((item) => item.id).sort());
    assert.equal(selection.selected_keys.length + selection.excluded_keys.length, 161);
    assert.ok(selection.excluded_keys.every((key) => !selection.selected_keys.includes(key)));
  });
});

test("a selection report that is invalid, foreign or stale fails closed before any cell is registered", () => {
  const { definitions } = compiledDefinitions();
  const good = collectionOnlyReport();
  const resolve = (report, env = {}) => withReportFile(report, (reportPath) =>
    browserHelpers.resolveSelection(definitions, { env: { PHASE254_SELECTION: reportPath, ...env }, root }));
  assert.doesNotThrow(() => resolve(good), "positive control: the untouched report resolves");

  const otherProjection = structuredClone(good);
  otherProjection.projection_sha256 = "e".repeat(64);
  assert.throws(() => resolve(otherProjection), /projection digest differs from the committed projection/);

  const missingDigest = structuredClone(good);
  missingDigest.projection_sha256 = null;
  assert.throws(() => resolve(missingDigest), /projection digest differs/);

  const omitsSentinel = structuredClone(good);
  const sentinel = omitsSentinel.sentinels[0];
  omitsSentinel.excluded.push({ id: sentinel, reason: "forged" });
  omitsSentinel.selected = omitsSentinel.selected.filter((item) => item.id !== sentinel);
  assert.throws(() => resolve(omitsSentinel), /sentinels/);

  const otherUniverse = structuredClone(good);
  const dropped = otherUniverse.excluded.pop().id;
  otherUniverse.total_ids = otherUniverse.total_ids.filter((id) => id !== dropped);
  otherUniverse.counts = { total: otherUniverse.total_ids.length, selected: otherUniverse.selected.length, excluded: otherUniverse.excluded.length };
  assert.throws(() => resolve(otherUniverse), /case universe differs from the compiled cell universe/);

  assert.throws(() => browserHelpers.resolveSelection(definitions, { env: { PHASE254_SELECTION: "../outside.json" }, root }), /inside the repository/);
  assert.throws(() => browserHelpers.resolveSelection(definitions, { env: { PHASE254_SELECTION: "accrue_admin/tmp/phase254/does-not-exist.json" }, root }), /unreadable/);
});

test("reconciliation expects exactly the selected set and rejects excluded and missing rows", () => {
  const { manifest, definitions } = compiledDefinitions();
  const report = collectionOnlyReport();
  withReportFile(report, (reportPath) => {
    const selection = browserHelpers.resolveSelection(definitions, { env: { PHASE254_SELECTION: reportPath }, root });
    const selectedSet = new Set(selection.selected_keys);
    const rowFor = (definition) => ({
      ...definition,
      run_id: runId,
      manifest_sha256: manifestDigest,
      status: "passed",
      assertion_ids: ["contract-cell"],
      served_assets: { verified: true },
    });
    const selectedRows = definitions.filter(({ key }) => selectedSet.has(key)).map(rowFor);
    const results = { run_id: runId, expected_case_keys: [...selection.selected_keys], cases: selectedRows };
    assert.deepEqual(browserHelpers.reconcileResults(results, manifest, manifestDigest, selection), [], "positive control: exactly the selected rows reconcile");

    const excludedDefinition = definitions.find(({ key }) => !selectedSet.has(key));
    const withExcluded = { ...results, cases: [...selectedRows, rowFor(excludedDefinition)] };
    assert.ok(
      browserHelpers.reconcileResults(withExcluded, manifest, manifestDigest, selection).some((error) => error === `result row for an excluded case: ${excludedDefinition.key}`),
      "an extra row for an excluded id fails",
    );

    const missing = { ...results, cases: selectedRows.slice(1) };
    assert.ok(
      browserHelpers.reconcileResults(missing, manifest, manifestDigest, selection).some((error) => error === `missing browser cell: ${selectedRows[0].key} (selected)`),
      "a missing selected row fails",
    );

    const widened = { ...results, expected_case_keys: definitions.map(({ key }) => key) };
    assert.ok(
      browserHelpers.reconcileResults(widened, manifest, manifestDigest, selection).some((error) => /declared browser cell keys differ from the selected set/.test(error)),
      "a header that declares the full universe cannot widen a selection",
    );
  });
});

test("aggregate browser evidence accepts exactly the selection and rejects excluded rows, missing rows and a forged block", async () => {
  const runner = await loadRunner();
  const resultPath = "accrue_admin/tmp/phase253/ci-results/contract-selection-result.json";
  const fixture = browserFixture(runner, resultPath);
  const chosen = ["one_row::viewport::320::light", "geometry::negative-controls::320::light"];
  const selection = {
    mode: "affected",
    selected_keys: chosen,
    excluded_keys: fixture.keys.map(({ key }) => key).filter((key) => !chosen.includes(key)),
    block: { report_sha256: "a".repeat(64), mode: "affected", selected_count: 2, total_count: 5, reason: "selection-report" },
  };
  const absoluteResultPath = path.join(root, resultPath);
  fs.mkdirSync(path.dirname(absoluteResultPath), { recursive: true });
  fs.writeFileSync(absoluteResultPath, JSON.stringify(fixture.result), { mode: 0o600 });
  const rows = fixture.cases.filter(({ key }) => chosen.includes(key));
  const result = { ...fixture.result, expected_case_keys: chosen, selection: selection.block, cases: rows };
  const reportFor = (cases) => playwrightReport([...cases.map(({ executed_test }) => executed_test), fixture.reconciliation], fixture.reconciliation);
  const execution = (cases) => ({
    run_id: runId, exitCode: 0, stdout: JSON.stringify(reportFor(cases)), manifest_sha256: manifestDigest, source_digests: fixture.digests,
  });
  const validate = (browserResult, cases, overrides = {}) => runner.validateLaneEvidence(fixture.spec, execution(cases), {
    root, expectedRunId: runId, expectedSourceDigests: fixture.digests, expectedManifestDigest: manifestDigest,
    browserResult, expectedBrowserCells: fixture.keys, selection, ...overrides,
  });

  try {
    const accepted = validate(result, rows);
    assert.equal(accepted.browser_cells.length, 2);
    assert.equal(accepted.test_count, 3);
    assert.deepEqual(accepted.assertion_refs, ["geometry_negative_controls", "manifest_reconciliation", "rendered_cells"],
      "an affected selection without a breakpoint cell binds no breakpoint assertion");

    const extra = fixture.cases.find(({ key }) => key === "one_row::breakpoint::767::light");
    const withExcluded = { ...result, cases: [...rows, extra] };
    assert.throws(() => validate(withExcluded, [...rows, extra]), /row for an excluded case: one_row::breakpoint::767::light/);

    const missingRows = rows.slice(0, 1);
    assert.throws(() => validate({ ...result, cases: missingRows }, missingRows), /incomplete, pooled, or contains extra cells/);

    assert.throws(() => validate({ ...result, selection: { ...selection.block, selected_count: 3 } }, rows), /selection block differs/);
    assert.throws(() => validate({ ...result, selection: undefined }, rows), /selection block differs/);

    assert.throws(() => validate(result, rows, { selection: { ...selection, selected_keys: [...chosen, "page::not-in-the-universe::viewport::320::light"] } }), /outside the compiled cell universe/);

    // Acceptance evidence is a full sweep: an affected result cannot be validated without its selection.
    assert.throws(() => validate(result, rows, { selection: null }), /requires a full sweep/);
    // Positive control for the guard above: a full-mode block validates without a selection.
    const full = { ...fixture.result, selection: { report_sha256: null, mode: "full", selected_count: 5, total_count: 5, reason: "no-selection-file" } };
    assert.doesNotThrow(() => validate(full, fixture.cases, { selection: null }));
  } finally {
    fs.rmSync(absoluteResultPath, { force: true });
  }
});

test("browser assertion inventories include breakpoint and page stress controls", async () => {
  const runner = await loadRunner();
  const plan = runner.buildCommandPlan({
    id: runId,
    adminBuildPath: "/tmp/phase253-contract/admin",
    outputDirectory: "/tmp/phase253-contract/output",
  });
  const browser = plan.find(({ id }) => id === "phase253-compositions-browser");
  const pageSlice = plan.find(({ id }) => id === "phase253-page-slice");
  const manifestSourcePaths = [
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
    "storybook/pages/subscription.story.exs",
  ];
  assert.ok(manifestSourcePaths.every((source) => browser.sources.includes(source)));
  for (const source of wholePageSources) {
    assert.ok(pageSlice.sources.includes(source), `page-slice source identity includes ${source}`);
    assert.ok(browser.sources.includes(source), `browser source identity includes ${source}`);
  }
  for (const commandId of ["phase253-page-slice", "phase253-compositions-browser"]) {
    for (const source of wholePageSources) {
      const withoutSource = plan.map((row) => row.id !== commandId
        ? row
        : { ...row, sources: row.sources.filter((entry) => entry !== source) });
      assert.throws(
        () => runner.assertRequiredCommandPlan(withoutSource),
        new RegExp(source.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")),
        `${commandId} must reject removal of ${source}`,
      );
    }
  }
  assert.ok(runner.sourceInventory([browser]).includes("accrue_admin/lib/accrue_admin/live/subscription_live.ex"),
    "common aggregate source inventory includes the production whole-page renderer");
  for (const source of [
    "accrue_admin/storybook/_support/subscription_manifest.ex",
    "accrue_admin/test/accrue_admin/dev/subscription_manifest_test.exs",
    "guides/subscription-story-coverage.md",
  ]) {
    assert.ok(runner.sourceInventory([browser]).includes(source), `aggregate source identity includes generated guide dependency ${source}`);
  }
  for (const source of [historicalSummarySource, ...phase253MetadataSources]) {
    assert.ok(runner.sourceInventory([browser]).includes(source),
      `aggregate source identity includes currently resolved phase evidence ${source}`);
  }
  const manifest = compiledManifestFixture();
  const definitions = browser.browser_contract.expected_cell_definitions(manifest);
  assert.equal(definitions.length, 161, "finite browser inventory retains every one of the 161 cells");
  assert.equal(new Set(definitions.map(({ key }) => key)).size, 161);
  assert.equal(new Set(definitions.map(({ executed_test }) => executed_test)).size, 161);
  assert.ok(definitions.every((definition) => definition.executed_test && definition.variation_id && definition.scenario_id &&
    definition.url && definition.source_identity?.renderer && definition.source_identity?.fact_source &&
    definition.source_identity?.proof_lane && definition.source_identity?.expected_facts),
  "every browser cell has an explicit title, route, and manifest-derived attribution");
  assert.equal(definitions.filter(({ case_kind }) => case_kind === "synthetic_text_stress").length, 2);
  assert.equal(definitions.filter(({ case_kind }) => case_kind === "page_synthetic_text_stress").length, 6);
  const oneRowIdentity = definitions.find(({ key }) => key === "one_row::viewport::320::light").source_identity;
  assert.deepEqual(definitions.find(({ case_kind }) => case_kind === "geometry_negative_controls").source_identity, oneRowIdentity,
    "geometry control borrows explicit one_row identity without inventing a manifest variation");
  assert.deepEqual(Object.keys(browser.browser_contract.assertion_ids.breakpoint).sort(), ["filtered_empty", "one_row"]);
  assert.deepEqual([...browser.browser_contract.assertion_ids.breakpoint.one_row].sort(), [
    "actual_767_768_card_table_transition",
    "compiled_direct_route",
    "no_hidden_essential_or_page_overflow",
    "ordered_collection_content",
    "source_facts_and_state_controls",
    "table_local_scroll_is_separate",
    "theme_and_served_asset_identity",
  ].sort());
  assert.deepEqual([...browser.browser_contract.assertion_ids.breakpoint.filtered_empty].sort(), [
    "compiled_direct_route",
    "filtered_empty_is_visible_without_inventing_empty_table_or_cards",
    "no_hidden_essential_or_page_overflow",
    "ordered_collection_content",
    "source_facts_and_state_controls",
    "theme_and_served_asset_identity",
  ].sort());
  assert.deepEqual([...browser.browser_contract.assertion_ids.page_synthetic_text_stress].sort(), [
    "compiled_direct_whole_page_route",
    "exact_ids_amount_caveats_state_and_destinations",
    "long_source_preserving_synthetic_stress_is_visible_and_unclipped",
    "native_disclosures_activity_and_related_links",
    "no_hidden_essential_content_or_page_overflow",
    "production_source_identity_and_fact_content",
    "theme_and_served_asset_identity",
  ].sort());
});

test("CI and acceptance contracts include imported main-module test identities", async () => {
  const runner = await loadRunner();
  const ciContract = runner.buildCommandPlan({
    id: runId,
    adminBuildPath: "/tmp/phase253-contract/admin",
    outputDirectory: "/tmp/phase253-contract/output",
  }).find(({ id }) => id === "phase253-ci-contract");
  assert.deepEqual(ciContract.reporter.testFiles, [
    "scripts/ci/verify_phase252_ci_contract.test.mjs",
    "scripts/ci/main_module.mjs",
  ]);
  assert.ok(ciContract.sources.includes("scripts/ci/main_module.mjs"));

  const acceptanceContract = runner.buildCommandPlan({
    id: runId,
    adminBuildPath: "/tmp/phase253-contract/admin",
    outputDirectory: "/tmp/phase253-contract/output",
  }).find(({ id }) => id === "phase253-acceptance-contract");
  assert.deepEqual(acceptanceContract.reporter.testFiles, [
    "scripts/ci/generate_phase253_acceptance.test.mjs",
    "scripts/ci/main_module.mjs",
  ]);
  assert.ok(acceptanceContract.sources.includes("scripts/ci/main_module.mjs"));
});

// Phase 254 UXQ-04 (D-35): the correction batch's design spec and DR-254-05 copy test run as lanes of
// this required owner. Each rejection below is paired with the accepted control built from the same fixture.
function designReport(runner, { project = runner.DESIGN_PROJECT, mutate } = {}) {
  const specs = [];
  for (const [key, count] of Object.entries(runner.DESIGN_SPEC_TEST_COUNTS)) {
    for (let index = 0; index < count; index += 1) {
      specs.push({
        title: key + " fixture title " + (index + 1),
        ok: true,
        tests: [{ projectName: project, expectedStatus: "passed", results: [{ status: "passed", retry: 0, duration: 5 }] }],
      });
    }
  }
  const report = {
    suites: [{ specs, suites: [] }],
    stats: { expected: specs.length, unexpected: 0, skipped: 0, flaky: 0, duration: 100 },
    errors: [],
  };
  if (mutate) mutate(report);
  return report;
}

test("the correction batch lanes are required, appended after the Phase 253 lanes, and bounded to their own sources", async () => {
  const runner = await loadRunner();
  const plan = runner.buildCommandPlan({ id: runId, adminBuildPath: "/tmp/phase254-contract/mix-build", outputDirectory: "/tmp/phase254-contract/output" });
  assert.deepEqual(plan.slice(-2).map(({ id }) => id), ["phase254-action-copy", "phase254-design-browser"]);
  assert.equal(plan.findIndex(({ id }) => id === "phase253-compositions-browser"), 5, "the compositions lane keeps its index");
  const copy = plan.find(({ id }) => id === "phase254-action-copy");
  assert.equal(copy.lane, "db-free");
  assert.deepEqual(copy.reporter.testFiles, ["accrue_admin/test/accrue_admin/dev/subscription_action_copy_test.exs"]);
  for (const owner of ["accrue_admin/lib/accrue_admin/copy.ex", "accrue_admin/lib/accrue_admin/live/subscription_live.ex", "accrue_admin/storybook/_support/subscription_page_scenarios.ex"]) {
    assert.ok(copy.sources.includes(owner), owner);
  }
  const design = plan.find(({ id }) => id === "phase254-design-browser");
  assert.equal(design.lane, "admin-review-browser");
  assert.ok(design.args.includes("e2e/subscription-design-phase254.spec.js"));
  assert.ok(!design.args.includes("e2e/subscription-compositions-phase253.spec.js"), "the design spec never joins the cell universe lane");
  const mutable = plan.filter(({ lane }) => lane === "admin-test" || lane === "admin-review-browser");
  assert.equal(new Set(mutable.map(({ partition }) => partition)).size, mutable.length, "the design lane has its own partition");
  assert.ok(fs.existsSync(path.join(root, "accrue_admin/e2e/subscription-design-phase254.spec.js")));
  // Dropping either lane is a mismatch of the finite inventory.
  assert.throws(() => runner.assertRequiredCommandPlan(plan.slice(0, -1)), /finite Phase 253 lane inventory/);
});

test("the design lane accepts only a complete passing report whose per-key counts equal the source-bound inventory", async () => {
  const runner = await loadRunner();
  const plan = runner.buildCommandPlan({ id: runId, adminBuildPath: "/tmp/phase254-contract/mix-build", outputDirectory: "/tmp/phase254-contract/output" });
  const spec = plan.find(({ id }) => id === "phase254-design-browser");
  const execute = (report) => runner.validateLaneEvidence(spec, { run_id: runId, exitCode: 0, stdout: JSON.stringify(report) }, { root, expectedRunId: runId });
  // Control: the accepted report binds every assertion to executed titles.
  const accepted = execute(designReport(runner));
  assert.equal(accepted.test_count, 13);
  assert.deepEqual(accepted.assertion_refs, Object.keys(spec.assertion_bindings).sort());
  // A test that ran in another project, a missing key, an extra test, an unkeyed title and a skip are each refused.
  assert.throws(() => execute(designReport(runner, { project: "phase252-owned-review" })), /did not execute in the phase254-design project/);
  assert.throws(() => execute(designReport(runner, { mutate: (report) => { report.suites[0].specs.pop(); report.stats.expected -= 1; } })), /per-key test counts differ/);
  assert.throws(() => execute(designReport(runner, { mutate: (report) => {
    report.suites[0].specs.push({ ...report.suites[0].specs[0], title: "DR-254-01:computed one more title" });
    report.stats.expected += 1;
  } })), /per-key test counts differ/);
  assert.throws(() => execute(designReport(runner, { mutate: (report) => { report.suites[0].specs[0].title = "no key prefix here"; } })), /no DR-NNN-NN:kind key prefix/);
  assert.throws(() => execute(designReport(runner, { mutate: (report) => { report.stats.skipped = 1; } })), /empty, failed, skipped, flaky/);
  assert.throws(() => execute(designReport(runner, { mutate: (report) => { report.suites[0].specs[0].tests[0].results[0].status = "failed"; report.stats.unexpected = 1; report.stats.expected -= 1; } })), /empty, failed, skipped, flaky/);
});
