#!/usr/bin/env node

import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import test from "node:test";
import { executeCommandSequence, manifestFreshnessCode, REQUIRED_COMMAND_IDS } from "./verify_phase252_stories.mjs";
import { PHASE252_REPORTER_SPECS, requiredAssertionIds } from "./phase252_reporters.mjs";
import {
  assertCiContract,
  assertOwnerMap,
  classifyPath,
  CONSUMED_ROOTS,
  matchesRule,
  REQUIRED_OWNER,
} from "./phase252_paths.mjs";
import * as phase253Runner from "./verify_phase253_compositions.mjs";

const root = path.resolve(process.env.PHASE253_REPO_ROOT || path.resolve(path.dirname(new URL(import.meta.url).pathname), "../.."));
const workflow = fs.readFileSync(path.join(root, ".github/workflows/ci.yml"), "utf8");
const ownerRunner = fs.readFileSync(path.join(root, "scripts/ci/verify_phase200_admin_guardrails.sh"), "utf8");
const manifest = JSON.parse(fs.readFileSync(path.join(root, "storybook/phase252-manifest.json"), "utf8"));

const positivePaths = [
  "storybook/groups/subscription_detail.story.exs",
  "storybook/phase252-manifest.json",
  "dev_support/ui_scenarios/cadence_subscriptions.exs",
  "accrue_admin/storybook/_support/subscription_scenarios.ex",
  "accrue_admin/lib/accrue_admin/components/detail.ex",
  "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
  "accrue_admin/lib/accrue_admin/copy.ex",
  "accrue_admin/lib/accrue_admin/copy/subscription.ex",
  "accrue_admin/lib/accrue_admin/scoped_path.ex",
  "accrue_admin/lib/accrue_admin/dev/component_registry.ex",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/assets/css/app.css",
  "accrue_admin/priv/static/accrue_admin.css",
  "accrue_admin/priv/static/storybook.css",
  "brandbook/tokens/tokens.css",
  "accrue_admin/e2e/subscription-stories-phase252.spec.js",
  "accrue_admin/playwright.phase252.config.js",
  ".github/workflows/accrue_admin_browser.yml",
  "accrue_admin/test/accrue_admin/dev/component_registry_test.exs",
  "accrue_admin/test/accrue_admin/live/subscription_live_test.exs",
  "scripts/dev/phase252_lab.mjs",
  "scripts/dev/phase252_isolation.test.mjs",
  "scripts/ci/generate_phase252_acceptance.mjs",
  "scripts/ci/verify_phase252_production_boundary.mjs",
  "scripts/ci/verify_phase252_stories.mjs",
  "scripts/ci/verify_phase200_guardrail_contract.sh",
];

const storyCoverageSources = [
  "accrue_admin/lib/accrue_admin/live/customer_live.ex",
  "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
  "accrue_admin/lib/accrue_admin/live/charge_live.ex",
  "accrue_admin/lib/accrue_admin/billing_presentation.ex",
  "accrue_admin/lib/accrue_admin/tax_ownership_row.ex",
  "accrue_admin/lib/accrue_admin/copy.ex",
  "accrue_admin/lib/accrue_admin/copy/locked.ex",
  "accrue_admin/lib/accrue_admin/copy/subscription.ex",
  "accrue_admin/lib/accrue_admin/components/app_shell.ex",
  "accrue_admin/lib/accrue_admin/components/breadcrumbs.ex",
  "accrue_admin/lib/accrue_admin/components/detail.ex",
  "accrue_admin/lib/accrue_admin/components/detail_drawer.ex",
  "accrue_admin/lib/accrue_admin/components/dropdown_menu.ex",
  "accrue_admin/lib/accrue_admin/components/flash_group.ex",
  "accrue_admin/lib/accrue_admin/components/id_badge.ex",
  "accrue_admin/lib/accrue_admin/components/json_viewer.ex",
  "accrue_admin/lib/accrue_admin/components/money_formatter.ex",
  "accrue_admin/lib/accrue_admin/components/related_resources.ex",
  "accrue_admin/lib/accrue_admin/components/status_badge.ex",
  "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex",
  "accrue_admin/lib/accrue_admin/components/timeline.ex",
  "accrue_admin/lib/accrue_admin/components/timestamp.ex",
  "accrue_admin/storybook/_support/customer_page_scenarios.ex",
  "accrue_admin/storybook/_support/payment_page_scenarios.ex",
  "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
  "storybook/pages/customer.story.exs",
  "storybook/pages/payment.story.exs",
  "storybook/pages/subscription.story.exs",
  "accrue_admin/assets/css/app.css",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/priv/static/accrue_admin.css",
  "accrue_admin/priv/static/storybook.css",
  "accrue_admin/priv/static/storybook.js",
];

test("every consumed source root maps to the named required CI owner", () => {
  assertOwnerMap(CONSUMED_ROOTS, manifest);
  for (const rule of CONSUMED_ROOTS) {
    const representative = rule.mode === "prefix" && rule.path.endsWith("/")
      ? `${rule.path}representative`
      : rule.path;
    assert.equal(classifyPath(representative, { manifest }), REQUIRED_OWNER, rule.id);
  }
  for (const sourcePath of positivePaths) {
    assert.equal(classifyPath(sourcePath, { manifest }), REQUIRED_OWNER, sourcePath);
  }
  for (const sourcePath of Object.keys(manifest.source_digests)) {
    assert.equal(classifyPath(sourcePath, { manifest }), REQUIRED_OWNER, sourcePath);
  }
});

test("unrelated docs are not focused while unconditional required CI still admits them", () => {
  assert.equal(classifyPath("docs/architecture/unrelated.md", { manifest }), null);
  assert.doesNotThrow(() => assertCiContract({ workflow, ownerRunner, manifest }));
});

test("pull_request admission rejects path filters and exclusions", () => {
  const filtered = workflow.replace(
    "  pull_request:\n    branches: [main]",
    "  pull_request:\n    branches: [main]\n    paths-ignore:\n      - 'docs/**'",
  );
  assert.throws(() => assertCiContract({ workflow: filtered, ownerRunner, manifest }), /path/i);

  const pathLimited = workflow.replace(
    "  pull_request:\n    branches: [main]",
    "  pull_request:\n    branches: [main]\n    paths:\n      - 'accrue_admin/**'",
  );
  assert.throws(() => assertCiContract({ workflow: pathLimited, ownerRunner, manifest }), /path/i);
});

test("the named required job cannot be skipped or made optional", () => {
  const skipped = workflow.replace(
    "  admin-phase200-guardrails:\n    name: Admin Phase 200 deterministic guardrails\n    if: github.event_name != 'schedule'",
    "  admin-phase200-guardrails:\n    name: Admin Phase 200 deterministic guardrails\n    if: false",
  );
  assert.throws(() => assertCiContract({ workflow: skipped, ownerRunner, manifest }), /skip|if/i);

  const optional = workflow.replace(
    "  admin-phase200-guardrails:\n    name: Admin Phase 200 deterministic guardrails\n    if: github.event_name != 'schedule'",
    "  admin-phase200-guardrails:\n    name: Admin Phase 200 deterministic guardrails\n    if: github.event_name != 'schedule'\n    continue-on-error: true",
  );
  assert.throws(() => assertCiContract({ workflow: optional, ownerRunner, manifest }), /optional|continue-on-error/i);
});

test("the workflow and runner chain must retain the named owner invocation", () => {
  const missingOwner = workflow.replace("bash scripts/ci/verify_phase200_admin_guardrails.sh", "bash scripts/ci/other-check.sh");
  assert.throws(() => assertCiContract({ workflow: missingOwner, ownerRunner, manifest }), /owner|runner|verify_phase200_admin_guardrails/i);
});

test("a phase252 invocation fixture is required when the focused leaf is enabled", () => {
  const runnerFixture = `${ownerRunner}\nrun_step "Phase 252" npm --prefix accrue_admin run phase252:check\n`;
  const missingRunner = ownerRunner.replace(/^run_step "Phase 252 complete subscription story acceptance".*\n/m, "");
  assert.doesNotThrow(() => assertCiContract({ workflow, ownerRunner: runnerFixture, manifest, requirePhase252: true }));
  assert.throws(() => assertCiContract({ workflow, ownerRunner: missingRunner, manifest, requirePhase252: true }), /phase252:check/i);
});

test("the real required owner invokes the complete phase252 leaf", () => {
  assert.equal(ownerRunner.includes("npm --prefix accrue_admin run phase252:check"), true);
  assert.doesNotThrow(() => assertCiContract({ workflow, ownerRunner, manifest, requirePhase252: true }));
  assert.doesNotThrow(() => assertCiContract({ workflow, ownerRunner, manifest, requirePhase252: true, requirePhase253: true, requirePhase254Selection: true }));
  const packageJson = JSON.parse(fs.readFileSync(path.join(root, "accrue_admin/package.json"), "utf8"));
  assert.equal(packageJson.scripts["phase252:check"], "node ../scripts/ci/verify_phase252_stories.mjs");
});

test("every newly consumed Phase 253 source class maps to the named required CI owner", () => {
  const phase253Roots = [
    ["phase253-collection-renderer", "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"],
    ["phase253-focused-runner", "scripts/ci/verify_phase253_compositions.mjs"],
    ["phase253-focused-runner-tests", "scripts/ci/verify_phase253_compositions.test.mjs"],
    ["phase253-acceptance-generator", "scripts/ci/generate_phase253_acceptance.mjs"],
    ["phase253-ci-imported-module", "scripts/ci/main_module.mjs"],
    ["phase253-historical-unclassified-summary", ".planning/milestones/v1.68-phases/252-production-backed-subscription-stories/252-08-SUMMARY.md"],
    ["phase253-transparency-fixtures", "scripts/ci/fixtures/phase253-transparency/presentation-violation.json"],
    ["phase253-prohibition-plan", ".planning/milestones/v1.68-phases/253-real-groups-and-a-whole-subscription-job/253-05-PLAN.md"],
    ["phase253-validation", ".planning/milestones/v1.68-phases/253-real-groups-and-a-whole-subscription-job/253-VALIDATION.md"],
    ["phase253-collection-story", "storybook/groups/subscriptions_collection.story.exs"],
    ["phase253-whole-page-story", "storybook/pages/subscription.story.exs"],
    ["phase253-admin-adapters", "accrue_admin/storybook/_support/subscription_collection.ex"],
    ["phase253-admin-tests", "accrue_admin/test/accrue_admin/dev/subscription_collection_transport_test.exs"],
    ["phase253-browser-spec", "accrue_admin/e2e/subscription-compositions-phase253.spec.js"],
    ["phase253-browser-helper", "accrue_admin/e2e/phase253-composition-helpers.js"],
    ["phase253-presentation-controls", "scripts/ci/verify_phase253_presentation.test.mjs"],
  ];
  assertOwnerMap(CONSUMED_ROOTS, manifest);
  for (const [id, sourcePath] of phase253Roots) {
    assert.equal(CONSUMED_ROOTS.some((row) => row.id === id), true, `${id} must be required`);
    assert.equal(classifyPath(sourcePath, { manifest }), REQUIRED_OWNER, `${sourcePath} must be admitted`);
  }
  for (const [id, sourcePath] of phase253Roots.slice(0, 7)) {
    const manifestWithoutSource = {
      ...manifest,
      source_digests: Object.fromEntries(Object.entries(manifest.source_digests).filter(([source]) => source !== sourcePath)),
    };
    const withoutRule = CONSUMED_ROOTS.filter((row) => row.id !== id);
    assert.throws(() => assertOwnerMap(withoutRule, manifestWithoutSource), new RegExp(id), `${id} removal must fail the owner contract`);
    assert.equal(classifyPath(sourcePath, { roots: withoutRule, manifest: manifestWithoutSource }), null, `${sourcePath} must become unowned when ${id} is removed`);
  }
  assert.equal(classifyPath("docs/architecture/unrelated-phase253.md", { manifest }), null);
});

test("every new Phase 254 CI-read path maps to the named required owner and fails when its root is removed", () => {
  const phase254Roots = [
    ["phase254-ci-scripts", "scripts/ci/phase254_selection.mjs"],
    ["phase254-ci-scripts", "scripts/ci/phase254_selection.test.mjs"],
    ["phase254-verifiers", "scripts/ci/verify_phase254_curation.mjs"],
    ["phase254-verifiers", "scripts/ci/verify_phase254_curation.test.mjs"],
    ["phase254-budget", "accrue_admin/storybook/phase254-budget.json"],
    ["phase254-selection-projection", "accrue_admin/storybook/phase254-selection.json"],
    ["phase254-verifiers", "scripts/ci/verify_phase254_quality.mjs"],
    ["phase254-generators", "scripts/ci/generate_phase254_next_record.mjs"],
    ["storybook-css-recompose", "scripts/ci/recompose_storybook_css.mjs"],
    ["a11y-dispositions-validator", "scripts/ci/verify_a11y_dispositions.mjs"],
    ["visual-desktop-baselines", "accrue_admin/e2e/__screenshots__/phase254/representative.png"],
    ["phase254-visual-cases", "accrue_admin/storybook/phase254-visual-cases.json"],
    ["subscription-coverage-guide", "guides/subscription-story-coverage.md"],
    ["phase254-fixtures", "scripts/ci/fixtures/phase254-transparency/clean.json"],
    ["subscription-curation-ledger", "accrue_admin/storybook/subscription-curation.json"],
    ["phase254-selection-fixtures", "scripts/ci/fixtures/phase254-selection/collection-only.txt"],
    ["playwright-default-config", "accrue_admin/playwright.config.js"],
  ];
  assertOwnerMap(CONSUMED_ROOTS, manifest);
  for (const [id, sourcePath] of phase254Roots) {
    assert.equal(CONSUMED_ROOTS.some((row) => row.id === id), true, `${id} must be required`);
    assert.equal(classifyPath(sourcePath, { manifest }), REQUIRED_OWNER, `${sourcePath} must be admitted`);
    const withoutRule = CONSUMED_ROOTS.filter((row) => row.id !== id);
    assert.throws(() => assertOwnerMap(withoutRule, manifest), new RegExp(id), `${id} removal must fail the owner contract`);
    const declaredRoot = CONSUMED_ROOTS.find((row) => row.id === id);
    assert.equal(matchesRule(sourcePath, declaredRoot), true, `${sourcePath} must positively exercise ${id}`);
    // Desktop baselines and Phase 254 fixtures are also covered by broader roots. Remove those
    // overlapping rules for the classifier negative control; omission of the required new id is
    // tested independently by assertOwnerMap above.
    const overlappingRoots = {
      "visual-desktop-baselines": ["browser-specs"],
      "phase254-selection-fixtures": ["phase254-fixtures"],
    }[id] ?? [];
    const classifierWithoutRule = withoutRule.filter((row) => !overlappingRoots.includes(row.id));
    assert.equal(classifyPath(sourcePath, { roots: classifierWithoutRule, manifest }), null, `${sourcePath} must become unowned when ${id} is removed`);
  }
  // The new e2e and admin test files are already covered by the existing prefixes.
  for (const sourcePath of [
    "accrue_admin/e2e/phase254-result-ledger.js",
    "accrue_admin/e2e/phase254-selection-invariants.js",
    "accrue_admin/e2e/phase253-cell-universe.js",
    "accrue_admin/test/accrue_admin/e2e_plug_isolation_test.exs",
  ]) {
    assert.equal(classifyPath(sourcePath, { manifest }), REQUIRED_OWNER, `${sourcePath} is admitted by an existing prefix`);
  }
  // The three storybook JSON roots are exact: no accrue_admin/storybook/ prefix exists.
  assert.equal(classifyPath("accrue_admin/storybook/unrelated.json", { manifest }), null);
  assert.equal(classifyPath("docs/architecture/unrelated.md", { manifest }), null);
  assert.equal(CONSUMED_ROOTS.some((row) => row.path === "accrue_admin/storybook/"), false);
});

function guardrailJob(source) {
  const start = source.indexOf("  admin-phase200-guardrails:\n");
  const next = source.slice(start + 10).search(/^  [A-Za-z0-9_-]+:\s*$/m);
  const end = next < 0 ? source.length : start + 10 + next;
  return { start, end, text: source.slice(start, end) };
}

function mutateGuardrailJob(mutate) {
  const job = guardrailJob(workflow);
  const mutated = mutate(job.text);
  assert.notEqual(mutated, job.text, "the mutation must change the required job");
  return workflow.slice(0, job.start) + mutated + workflow.slice(job.end);
}

test("the required job computes the Phase 254 selection from full history before the guardrail runner", () => {
  const contract = (candidate) => assertCiContract({ workflow: candidate, ownerRunner, manifest, requirePhase252: true, requirePhase253: true, requirePhase254Selection: true });
  assert.doesNotThrow(() => contract(workflow), "positive control: the shipped workflow satisfies the selection contract");

  const stepPattern = /      - name: Phase 254 selection\n[\s\S]*?(?=      - name: Run Phase 200 deterministic guardrails\n)/;
  const noFullHistory = mutateGuardrailJob((job) => job.replace("      - uses: actions/checkout@v6\n        with:\n          fetch-depth: 0\n", "      - uses: actions/checkout@v6\n"));
  assert.throws(() => contract(noFullHistory), /fetch-depth: 0/);

  const afterRunner = mutateGuardrailJob((job) => {
    const step = job.match(stepPattern)[0];
    const withoutStep = job.replace(stepPattern, "");
    return withoutStep.replace("      - name: Upload Phase 252 machine evidence\n", `${step}      - name: Upload Phase 252 machine evidence\n`);
  });
  assert.throws(() => contract(afterRunner), /before the guardrail runner/);

  const missing = mutateGuardrailJob((job) => job.replace(stepPattern, ""));
  assert.throws(() => contract(missing), /no Phase 254 selection step/);

  const localOnlyFlag = mutateGuardrailJob((job) => job.replace('--out "$report" --summary', '--out "$report" --summary --changed-paths-file scripts/ci/fixtures/phase254-selection/collection-only.txt'));
  assert.throws(() => contract(localOnlyFlag), /changed-paths-file is local-only/);
  // The same flag in any other job of the workflow is rejected too.
  assert.throws(() => contract(`${workflow}\n      - run: node scripts/ci/phase254_selection.mjs select --changed-paths-file x\n`), /changed-paths-file is local-only/);
  // A comment that names the flag is not a use of it.
  assert.doesNotThrow(() => contract(mutateGuardrailJob((job) => job.replace("      - name: Phase 254 selection\n", "      # never pass --changed-paths-file here\n      - name: Phase 254 selection\n"))));

  const noSummary = mutateGuardrailJob((job) => job.replace('--out "$report" --summary', '--out "$report"'));
  assert.throws(() => contract(noSummary), /--summary/);

  const interpolated = mutateGuardrailJob((job) => job.replace('--event "$PHASE254_EVENT"', '--event "${{ github.event_name }}"'));
  assert.throws(() => contract(interpolated), /through env, not interpolate/);

  const noExport = mutateGuardrailJob((job) => job.replace('          echo "PHASE254_SELECTION=$report" >> "$GITHUB_ENV"\n', ""));
  assert.throws(() => contract(noExport), /GITHUB_ENV/);

  const wrongReport = mutateGuardrailJob((job) => job.replace('report="accrue_admin/tmp/phase254/selection-${PHASE254_RUN_ID}.json"', 'report="selection.json"'));
  assert.throws(() => contract(wrongReport), /selection-<run_id>\.json/);

  const missingBaseEnv = mutateGuardrailJob((job) => job.replace("          PHASE254_BASE: ${{ github.event.pull_request.base.sha }}\n", ""));
  assert.throws(() => contract(missingBaseEnv), /PHASE254_BASE/);

  const shallowByDefault = mutateGuardrailJob((job) => job.replace("        with:\n          fetch-depth: 0\n", "        with:\n          fetch-depth: 1\n"));
  assert.throws(() => contract(shallowByDefault), /fetch-depth: 0/);
});

test("the named required owner invokes both Phase 252 and Phase 253 checks", () => {
  const missingPhase253 = ownerRunner.replace(/^run_step "Phase 253 focused composition acceptance".*\n/m, "");
  assert.throws(
    () => assertCiContract({ workflow, ownerRunner: missingPhase253, manifest, requirePhase252: true, requirePhase253: true }),
    /phase253|composition acceptance/i,
  );

  const phase253BeforePhase252 = ownerRunner.replace(
    /^run_step "Phase 252 complete subscription story acceptance".*\n/m,
    "",
  ).replace(
    "run_step \"Phase 253 focused composition acceptance\" node scripts/ci/verify_phase253_compositions.mjs\n",
    "",
  ) + "run_step \"Phase 253 focused composition acceptance\" node scripts/ci/verify_phase253_compositions.mjs\nrun_step \"Phase 252 complete subscription story acceptance\" npm --prefix accrue_admin run phase252:check\n";
  assert.throws(
    () => assertCiContract({ workflow, ownerRunner: phase253BeforePhase252, manifest, requirePhase252: true, requirePhase253: true }),
    /Phase 252|Phase 253|order/i,
  );

  const gatedPhase253 = ownerRunner.replace(
    'run_step "Phase 253 focused composition acceptance" node scripts/ci/verify_phase253_compositions.mjs',
    'if [ "${RUN_PHASE253:-false}" = true ]; then run_step "Phase 253 focused composition acceptance" node scripts/ci/verify_phase253_compositions.mjs; fi',
  );
  assert.throws(
    () => assertCiContract({ workflow, ownerRunner: gatedPhase253, manifest, requirePhase252: true, requirePhase253: true }),
    /phase253|composition acceptance/i,
  );

  assert.doesNotThrow(() => assertCiContract({ workflow, ownerRunner, manifest, requirePhase252: true, requirePhase253: true }));
});

test("the shared admin build path is derived from a validated hex id, never from a path in the environment (D-24 dedupe)", async () => {
  const { sharedAdminBuildPath } = await import("./phase252_paths.mjs");
  const base = { tempRoot: "/tmp", userId: "501" };
  assert.equal(sharedAdminBuildPath({ env: {}, ...base }), null, "unset means each aggregate keeps its own run-isolated build");
  assert.equal(sharedAdminBuildPath({ env: { PHASE254_SHARED_BUILD_ID: "" }, ...base }), null);
  assert.equal(sharedAdminBuildPath({ env: { PHASE254_SHARED_BUILD_ID: "0123456789abcdef" }, ...base }), "/tmp/accrue-phase254-501/0123456789abcdef/mix-build/accrue-admin");
  for (const hostile of ["../escape", "/etc", "ABCDEF0123456789", "abc", "0123456789abcdef/../../x", "0123456789abcdef\n"]) {
    assert.throws(() => sharedAdminBuildPath({ env: { PHASE254_SHARED_BUILD_ID: hostile }, ...base }), /PHASE254_SHARED_BUILD_ID/, hostile);
  }
  assert.match(fs.readFileSync(new URL("./verify_phase200_admin_guardrails.sh", import.meta.url), "utf8"), /^export PHASE254_SHARED_BUILD_ID$/m);
});

test("the named required owner runs the Phase 254 recurring budget check after Phase 253, unconditionally", () => {
  const contract = (runner) => assertCiContract({ workflow, ownerRunner: runner, manifest, requirePhase252: true, requirePhase253: true, requirePhase254Selection: true, requirePhase254Budget: true });
  const budgetLine = 'run_step "Phase 254 recurring budget check" node scripts/ci/phase254_budget.mjs check';
  assert.doesNotThrow(() => contract(ownerRunner), "positive control: the shipped runner satisfies the budget contract");

  const removed = ownerRunner.replace(/^run_step "Phase 254 recurring budget check".*\n?/m, "");
  assert.notEqual(removed, ownerRunner, "the mutation must change the runner");
  assert.throws(() => contract(removed), /Phase 254 recurring budget check/);

  const movedBefore = ownerRunner.replace(/^run_step "Phase 254 recurring budget check".*\n?/m, "").replace(
    /^run_step "Phase 253 focused composition acceptance".*$/m,
    `${budgetLine}\n$&`,
  );
  assert.notEqual(movedBefore, ownerRunner);
  assert.throws(() => contract(movedBefore), /must run after the Phase 253 composition acceptance/);

  const gated = ownerRunner.replace(budgetLine, `if [ "\${RUN_PHASE254:-false}" = true ]; then ${budgetLine}; fi`);
  assert.notEqual(gated, ownerRunner);
  assert.throws(() => contract(gated), /unconditional Phase 254 recurring budget check/);

  const renamed = ownerRunner.replace('"Phase 254 recurring budget check"', '"Phase 254 budget"');
  assert.throws(() => contract(renamed), /Phase 254 recurring budget check/);
});

test("the named required owner runs Phase 254 quality records after budget, unconditionally", () => {
  const contract = (runner) => assertCiContract({ workflow, ownerRunner: runner, manifest, requirePhase254Quality: true });
  const qualityLine = 'run_step "Phase 254 quality records" node scripts/ci/verify_phase254_quality.mjs';
  const budgetLine = 'run_step "Phase 254 recurring budget check" node scripts/ci/phase254_budget.mjs check';
  assert.doesNotThrow(() => contract(ownerRunner), "positive control: the shipped runner satisfies the quality contract");

  const removed = ownerRunner.replace(/^run_step "Phase 254 quality records".*\n?/m, "");
  assert.notEqual(removed, ownerRunner, "the mutation must change the runner");
  assert.throws(() => contract(removed), /Phase 254 quality records/);

  const gated = ownerRunner.replace(qualityLine, `if [ "\${RUN_PHASE254_QUALITY:-false}" = true ]; then ${qualityLine}; fi`);
  assert.notEqual(gated, ownerRunner);
  assert.throws(() => contract(gated), /Phase 254 quality records/);

  const renamed = ownerRunner.replace('"Phase 254 quality records"', '"Phase 254 records"');
  assert.throws(() => contract(renamed), /Phase 254 quality records/);

  const beforeBudget = ownerRunner.replace(`${budgetLine}\n${qualityLine}`, `${qualityLine}\n${budgetLine}`);
  assert.notEqual(beforeBudget, ownerRunner);
  assert.throws(() => contract(beforeBudget), /must run after the recurring budget check/);
});

test("the Phase 253 CI reporter requires every owner, path and unrelated-path assertion", () => {
  const command = phase253Runner.buildCommandPlan({
    id: "b".repeat(32),
    adminBuildPath: "/tmp/phase253-ci-contract/admin",
    outputDirectory: "/tmp/phase253-ci-contract/output",
  }).find(({ id }) => id === "phase253-ci-contract");
  assert.deepEqual(Object.keys(command.assertion_bindings).sort(), [
    "new_root_admission",
    "required_owner_execution",
    "unrelated_path_negative_control",
  ]);

  const missingAssertion = phase253Runner.buildCommandPlan({
    id: "b".repeat(32),
    adminBuildPath: "/tmp/phase253-ci-contract/admin",
    outputDirectory: "/tmp/phase253-ci-contract/output",
  }).map((row) => row.id === "phase253-ci-contract"
    ? { ...row, assertion_bindings: Object.fromEntries(Object.entries(row.assertion_bindings).filter(([id]) => id !== "new_root_admission")) }
    : row);
  assert.throws(() => phase253Runner.assertRequiredCommandPlan(missingAssertion), /assertion|binding/i);
});

test("manifest freshness compares JSON content without serializer key-order noise", () => {
  const code = manifestFreshnessCode();
  assert.match(code, /Jason\.decode!\(generated\) != Jason\.decode!\(checked_in\)/);
});

test("a failed phase command stops the gate and cannot produce passing evidence", async () => {
  const calls = [];
  const savedStatuses = [];
  const result = await executeCommandSequence(
    [{ id: "failing-lane" }, { id: "must-not-run" }],
    async (command) => {
      calls.push(command.id);
      return { exitCode: command.id === "failing-lane" ? 1 : 0 };
    },
    async (bundle) => savedStatuses.push(bundle.status),
  );
  assert.deepEqual(calls, ["failing-lane"]);
  assert.equal(result.status, "failed");
  assert.equal(savedStatuses.includes("passed"), false);
});

test("a missing owner root fails closed instead of becoming unrelated", () => {
  const omitted = CONSUMED_ROOTS.filter((entry) => entry.id !== "brandbook-tokens");
  assert.throws(
    () => assertOwnerMap(omitted, manifest),
    /brandbook-tokens|missing|consumed/i,
  );
  assert.equal(classifyPath("brandbook/tokens/tokens.css", { roots: omitted, manifest }), null);
});

const expectedCommandIds = [
  "manifest-current",
  "phase252-lab-contract",
  "scenario-domain",
  "subscription-area",
  "story-slice",
  "manifest-contract",
  "production-boundary-db-free",
  "phase248-heldout-contract",
  "phase252-ci-contract",
  "production-boundary-controls",
  "production-packages",
  "scenario-repo",
  "registry-kitchen-mount-scoped-path",
  "mounted-subscription-regressions",
  "heldout-cleanup",
  "isolation-reset",
  "subscription-render-browser",
  "lab-presentation",
  "heldout-attribution",
  "transparency-controls",
  "phase252-acceptance-contract",
];

const runner = await import("./verify_phase252_stories.mjs");

test("required phase owner admits both transparency checks and their controls before final acceptance", () => {
  assert.deepEqual(REQUIRED_COMMAND_IDS, expectedCommandIds);
  assert.equal(typeof runner.buildCommandPlan, "function");
  assert.equal(typeof runner.assertRequiredCommandPlan, "function");

  const plan = runner.buildCommandPlan({
    id: "25210-contract-test",
    adminBuildPath: "/tmp/phase252-contract/admin",
    hostBuildPath: "/tmp/phase252-contract/host",
    outputDirectory: "/tmp/phase252-contract/output",
  });
  assert.deepEqual(plan.map(({ id }) => id), expectedCommandIds);
  assert.deepEqual(plan.find(({ id }) => id === "lab-presentation").args.slice(-1), ["scripts/ci/verify_phase252_lab_presentation.test.mjs"]);
  assert.deepEqual(plan.find(({ id }) => id === "heldout-attribution").args.slice(-1), ["scripts/ci/verify_phase252_heldout_attribution.test.mjs"]);
  assert.deepEqual(plan.find(({ id }) => id === "transparency-controls").args, ["scripts/ci/verify_phase252_transparency.mjs", "--self-test"]);
  assert.doesNotThrow(() => runner.assertRequiredCommandPlan(plan));

  for (const id of ["lab-presentation", "heldout-attribution", "transparency-controls"]) {
    assert.throws(() => runner.assertRequiredCommandPlan(plan.filter((row) => row.id !== id)), /required command|lane/i, `removing ${id} must fail closed`);
  }
});

test("registry and Storybook coverage bind current customer/payment renderer dependencies", () => {
  const plan = runner.buildCommandPlan({
    id: "25210-story-source-contract",
    adminBuildPath: "/tmp/phase252-story-source/admin",
    hostBuildPath: "/tmp/phase252-story-source/host",
    outputDirectory: "/tmp/phase252-story-source/output",
  });
  const registry = plan.find(({ id }) => id === "registry-kitchen-mount-scoped-path");
  assert.ok(registry, "the existing registry/kitchen owner remains present");
  for (const source of storyCoverageSources) {
    assert.ok(registry.sources.includes(source), `registry/kitchen source binding includes ${source}`);
  }

  const snapshot = runner.sourceSnapshot(root, manifest, registry.sources);
  for (const source of storyCoverageSources) {
    assert.ok(snapshot.paths.includes(source), `the run-wide snapshot includes ${source}`);
    assert.match(snapshot.digests[source], /^[a-f0-9]{64}$/, `source digest is current for ${source}`);
  }

  for (const source of storyCoverageSources) {
    const withoutSource = plan.map((row) => row.id !== registry.id
      ? row
      : { ...row, sources: row.sources.filter((entry) => entry !== source) });
    assert.throws(
      () => runner.assertRequiredCommandPlan(withoutSource),
      new RegExp(source.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")),
      `removing ${source} from its consuming owner must fail closed`,
    );

    const stale = {
      ...snapshot,
      digests: { ...snapshot.digests, [source]: "0".repeat(64) },
    };
    assert.throws(
      () => runner.assertSourceSnapshotFresh(snapshot, stale),
      /source or asset bytes changed/,
      `stale digest for ${source} must fail the aggregate freshness check`,
    );
  }

  for (const source of storyCoverageSources.filter((entry) =>
    entry.startsWith("accrue_admin/storybook/_support/") ||
    entry.startsWith("accrue_admin/lib/accrue_admin/components/") ||
    entry.startsWith("accrue_admin/lib/accrue_admin/copy/") ||
    entry.startsWith("storybook/pages/") ||
    entry.startsWith("accrue_admin/assets/css/") ||
    (entry.startsWith("accrue_admin/priv/static/") && entry.endsWith(".css")))) {
    assert.equal(classifyPath(source, { manifest }), REQUIRED_OWNER, `${source} remains assigned to the required owner`);
  }
});

test("new reporter lanes bind named target assertions and six independent control markers", () => {
  assert.deepEqual(PHASE252_REPORTER_SPECS["lab-presentation"], {
    kind: "node-tap",
    testFiles: ["scripts/ci/verify_phase252_lab_presentation.test.mjs", "scripts/ci/main_module.mjs"],
  });
  assert.deepEqual(PHASE252_REPORTER_SPECS["heldout-attribution"], {
    kind: "node-tap",
    testFiles: ["scripts/ci/verify_phase252_heldout_attribution.test.mjs", "scripts/ci/main_module.mjs"],
  });
  assert.deepEqual(requiredAssertionIds("lab-presentation"), ["lab_static_limits", "lab_contradiction_controls"]);
  assert.deepEqual(requiredAssertionIds("heldout-attribution"), ["heldout_synthetic_attribution", "heldout_contradiction_controls"]);
  assert.deepEqual(requiredAssertionIds("transparency-controls"), [
    "lab_static_current_green",
    "lab_static_clean_green",
    "lab_static_violation_red",
    "heldout_synthetic_current_green",
    "heldout_synthetic_clean_green",
    "heldout_synthetic_violation_red",
  ]);

  const result = spawnSync(process.execPath, ["scripts/ci/verify_phase252_transparency.mjs", "--self-test"], {
    cwd: root,
    encoding: "utf8",
    timeout: 20_000,
  });
  assert.equal(result.status, 0, result.stderr);
  for (const marker of requiredAssertionIds("transparency-controls")) {
    assert.ok(result.stdout.split(/\r?\n/).includes(`PHASE252_ASSERTION=${marker}`), `missing executed control marker ${marker}`);
  }
});

test("all transparency and original descriptor inputs are fresh, owner-classified sources", () => {
  const sourcePaths = [
    "scripts/ci/verify_phase252_transparency.mjs",
    "scripts/ci/phase_evidence_path.mjs",
    "scripts/ci/main_module.mjs",
    "scripts/ci/verify_phase252_lab_presentation.test.mjs",
    "scripts/ci/verify_phase252_heldout_attribution.test.mjs",
    "scripts/ci/fixtures/phase252-transparency/lab-clean.json",
    "scripts/ci/fixtures/phase252-transparency/lab-violation.json",
    "scripts/ci/fixtures/phase252-transparency/heldout-clean.json",
    "scripts/ci/fixtures/phase252-transparency/heldout-violation.json",
    "guides/ui-story-lab.md",
    "storybook/groups/subscription_detail.story.exs",
    "storybook/phase252-manifest.json",
    "dev_support/ui_scenarios/cadence_subscriptions.exs",
    "accrue_admin/storybook/_support/subscription_scenarios.ex",
    "accrue_admin/e2e/phase252-story-helpers.js",
    ".planning/phases/252-production-backed-subscription-stories/252-01-PLAN.md",
    ".planning/phases/252-production-backed-subscription-stories/252-04-PLAN.md",
    ...Array.from({ length: 10 }, (_, index) => `.planning/phases/252-production-backed-subscription-stories/252-${String(index + 1).padStart(2, "0")}-PLAN.md`),
    ".planning/phases/252-production-backed-subscription-stories/252-VALIDATION.md",
  ];
  assert.equal(typeof runner.buildCommandPlan, "function");
  assert.equal(typeof runner.sourceSnapshot, "function");
  const plan = runner.buildCommandPlan({
    id: "25210-source-contract",
    adminBuildPath: "/tmp/phase252-contract/admin",
    hostBuildPath: "/tmp/phase252-contract/host",
    outputDirectory: "/tmp/phase252-contract/output",
  });
  const laneSources = new Set(plan.flatMap(({ sources }) => sources));
  const snapshot = runner.sourceSnapshot(root, manifest, [...laneSources]);
  for (const source of sourcePaths) {
    assert.ok(laneSources.has(source), `command plan must declare ${source}`);
    assert.ok(snapshot.paths.includes(source), `snapshot must fingerprint ${source}`);
    assert.equal(typeof snapshot.digests[source], "string", `source digest is missing for ${source}`);
    assert.equal(classifyPath(source, { manifest }), REQUIRED_OWNER, `source is not assigned to ${REQUIRED_OWNER}`);
  }
});

test("new consumed roots have positive paths and fail when their admission rule is removed", () => {
  const newRoots = [
    ["phase253-ci-imported-module", "scripts/ci/main_module.mjs"],
    ...[2, 3, 5, 6, 7, 8, 9, 10].map((number) => [`phase252-acceptance-plan-${number}`, `.planning/phases/252-production-backed-subscription-stories/252-${String(number).padStart(2, "0")}-PLAN.md`]),
    ["phase252-validation-accounting", ".planning/phases/252-production-backed-subscription-stories/252-VALIDATION.md"],
    ["phase252-transparency-fixtures", "scripts/ci/fixtures/phase252-transparency/lab-clean.json"],
    ["phase252-transparency-guide", "guides/ui-story-lab.md"],
    ["phase252-transparency-reporters", "scripts/ci/phase252_reporters.mjs"],
    ["phase252-evidence-resolver", "scripts/ci/phase_evidence_path.mjs"],
    ["phase252-lab-prohibition-plan", ".planning/phases/252-production-backed-subscription-stories/252-01-PLAN.md"],
    ["phase252-heldout-prohibition-plan", ".planning/phases/252-production-backed-subscription-stories/252-04-PLAN.md"],
  ];
  assertOwnerMap(CONSUMED_ROOTS, manifest);
  for (const [id, representative] of newRoots) {
    assert.equal(CONSUMED_ROOTS.some((row) => row.id === id), true, `${id} must be required`);
    assert.equal(classifyPath(representative, { manifest }), REQUIRED_OWNER, `${representative} must be admitted`);
    const withoutRule = CONSUMED_ROOTS.filter((row) => row.id !== id);
    assert.throws(() => assertOwnerMap(withoutRule, manifest), new RegExp(id), `${id} removal must fail the owner contract`);
    assert.equal(classifyPath(representative, { roots: withoutRule, manifest }), null, `${representative} must become unowned when ${id} is removed`);
  }
});

test("an omitted or failed transparency child cannot produce a passing sequence", async () => {
  assert.equal(typeof runner.assertRequiredCommandPlan, "function");
  const plan = expectedCommandIds.map((id) => ({ id }));
  assert.throws(() => runner.assertRequiredCommandPlan(plan.filter(({ id }) => id !== "heldout-attribution")), /required command|lane/i);

  const calls = [];
  const statuses = [];
  const result = await executeCommandSequence(
    plan,
    async ({ id }) => {
      calls.push(id);
      return { exitCode: id === "heldout-attribution" ? 1 : 0 };
    },
    async ({ status }) => statuses.push(status),
  );
  assert.equal(result.status, "failed");
  assert.equal(statuses.includes("passed"), false);
  assert.equal(calls.at(-1), "heldout-attribution");
  assert.equal(calls.includes("transparency-controls"), false);
});

test("Phase 252 CI reporter includes imported module-boundary tests", () => {
  assert.deepEqual(PHASE252_REPORTER_SPECS["phase252-ci-contract"].testFiles, [
    "scripts/ci/verify_phase252_ci_contract.test.mjs",
    "scripts/ci/main_module.mjs",
  ]);
  const plan = runner.buildCommandPlan({
    id: "25210-reporter-source-test",
    adminBuildPath: "/tmp/phase252-reporter/admin",
    hostBuildPath: "/tmp/phase252-reporter/host",
    outputDirectory: "/tmp/phase252-reporter/output",
  });
  assert.ok(plan.find(({ id }) => id === "phase252-ci-contract").sources.includes("scripts/ci/phase252_reporters.mjs"));
  const browser = plan.find(({ id }) => id === "subscription-render-browser");
  assert.equal(browser.env.PLAYWRIGHT_JSON_OUTPUT_FILE, path.join(browser.env.PLAYWRIGHT_OUTPUT_DIR, "..", "playwright-reports", "playwright-report.json"));
  assert.ok(!browser.env.PLAYWRIGHT_JSON_OUTPUT_FILE.startsWith(`${browser.env.PLAYWRIGHT_OUTPUT_DIR}${path.sep}`));
  assert.ok(browser.env.PLAYWRIGHT_JSON_OUTPUT_FILE.startsWith("/tmp/phase252-reporter/output/"));
});

test("Phase 252 and Phase 253 JSON reports upload from directories outside Playwright output cleanup", () => {
  assert.match(workflow, /accrue_admin\/tmp\/phase252\/ci-results\/\*\/playwright-reports\/playwright-report\.json/);
  assert.match(workflow, /accrue_admin\/tmp\/phase253\/ci-results\/\*\/playwright-reports\/\*\.json/);
  assert.doesNotMatch(workflow, /accrue_admin\/tmp\/phase253\/ci-results\/\*\/playwright-output\/\*\.json/);
});
