import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";
import * as transparency from "./verify_phase252_transparency.mjs";

const CLEAN = "scripts/ci/fixtures/phase253-transparency/clean.json";
const PAGE_RENDERER_SOURCE = "accrue_admin/lib/accrue_admin/live/subscription_live.ex";
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const MANIFEST_PATH = "accrue_admin/tmp/phase253/manifest.json";
const GUIDE_PATH = "guides/ui-story-lab.md";
const COLLECTION_STORY_PATH = "storybook/groups/subscriptions_collection.story.exs";
const PAGE_STORY_PATH = "storybook/pages/subscription.story.exs";
const BROWSER_HELPERS_PATH = "accrue_admin/e2e/phase253-composition-helpers.js";
const BROWSER_SPEC_PATH = "accrue_admin/e2e/subscription-compositions-phase253.spec.js";
const COMPILED_SOURCES = Object.freeze([
  "accrue_admin/lib/accrue_admin/dev/storybook.ex",
  "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
  "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
  "accrue_admin/lib/accrue_admin/queries/subscriptions.ex",
  "accrue_admin/lib/accrue_admin/router.ex",
  "accrue_admin/storybook/_support/subscription_collection.ex",
  "accrue_admin/storybook/_support/subscription_compositions_manifest.ex",
  "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
  "dev_support/ui_scenarios/cadence_subscriptions.exs",
  COLLECTION_STORY_PATH,
  PAGE_STORY_PATH,
]);
const COLLECTION_IDS = Object.freeze([
  "new_host_empty", "filtered_empty", "queue_empty", "one_row", "multiple_rows",
  "page_boundary", "loading", "unavailable", "partial_cursor_error", "incomplete_projection",
]);
const PAGE_IDS = Object.freeze([
  "active", "scheduled_cancellation", "incomplete_evidence", "review_cancel_now",
  "awaiting_step_up", "dispatching", "result_confirmed", "result_pending",
  "result_failed", "result_unconfirmed",
]);

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function writeCompiledManifestFixture(root) {
  const sources = [...COMPILED_SOURCES, GUIDE_PATH, BROWSER_HELPERS_PATH, BROWSER_SPEC_PATH];
  const sourceDigests = {};
  for (const relative of sources) {
    const destination = path.join(root, relative);
    fs.mkdirSync(path.dirname(destination), { recursive: true });
    fs.copyFileSync(path.join(ROOT, relative), destination);
    if (COMPILED_SOURCES.includes(relative)) sourceDigests[relative] = sha256(fs.readFileSync(destination));
  }

  const collectionVariations = COLLECTION_IDS.map((variationId) => ({
    variation_id: variationId,
    fact_source: `CadenceSubscriptionFacts.fetch!(:${variationId === "one_row" ? "launch" : variationId})`,
    production_renderer: "AccrueAdmin.Live.SubscriptionsLive.subscriptions_collection/1",
    proof_lane: "presentation-only",
    transport_kind: "live_component",
  }));
  const pageEntries = PAGE_IDS.map((variationId) => ({
    variation_id: variationId,
    fact_source: `CadenceSubscriptionFacts.fetch!(:${variationId})`,
    production_renderer: "AccrueAdmin.Live.SubscriptionLive.subscription_page/1",
    proof_lane: "presentation-only",
    transport_kind: "page_story",
  }));
  const manifest = {
    schema_version: 1,
    human_judgment: false,
    entries: [...collectionVariations, ...pageEntries],
    collection_variations: collectionVariations,
    page_entries: pageEntries,
    source_digests: sourceDigests,
  };
  const manifestBytes = Buffer.from(`${JSON.stringify(manifest, null, 2)}\n`);
  const manifestPath = path.join(root, MANIFEST_PATH);
  fs.mkdirSync(path.dirname(manifestPath), { recursive: true });
  fs.writeFileSync(manifestPath, manifestBytes);
  return { manifest, manifestBytes };
}

test("truthful Phase253 composition attribution remains presentation-only", () => {
  assert.equal(typeof transparency.loadPhase253Subject, "function");
  assert.equal(typeof transparency.assertPhase253Presentation, "function");
  // The held-out controls in verify_phase252_transparency.mjs inject a violating subject through
  // GSD_PROHIB_SUBJECT and require this assertion to go RED, so an injected subject must win; the
  // committed clean fixture is only the isolated default when nothing is injected.
  const injected = process.env.GSD_PROHIB_SUBJECT;
  const subject = transparency.loadPhase253Subject({ GSD_PROHIB_SUBJECT: injected && injected.trim() !== "" ? injected : CLEAN }, ROOT, ROOT);
  assert.equal(transparency.assertPhase253Presentation(subject), true);
});

test("Phase253 subject collection binds a fixture manifest to every enumerated source digest", () => {
  const fixtureRoot = fs.mkdtempSync(path.join(os.tmpdir(), "accrue-phase253-transparency-fixture-"));
  try {
    const { manifest, manifestBytes } = writeCompiledManifestFixture(fixtureRoot);
    const subject = transparency.collectPhase253Subject(fixtureRoot);
    assert.equal(transparency.assertPhase253Presentation(subject), true);
    assert.equal(subject.source_identity.manifest_sha256, sha256(manifestBytes));
    assert.equal(subject.source_identity.files[MANIFEST_PATH], sha256(manifestBytes));
    for (const [relative, expected] of Object.entries(subject.source_identity.files)) {
      assert.match(expected, /^[a-f0-9]{64}$/);
      assert.equal(sha256(fs.readFileSync(path.join(fixtureRoot, relative))), expected, `${relative} fixture source digest`);
    }

    assert.ok(Object.hasOwn(manifest.source_digests, PAGE_RENDERER_SOURCE), "compiled manifest hashes the production whole-page renderer");
    assert.ok(Object.hasOwn(subject.source_identity.files, PAGE_RENDERER_SOURCE), "transparency evidence hashes the production whole-page renderer");
    assert.equal(manifest.collection_variations.length, 10);
    assert.equal(manifest.page_entries.length, 10);
    assert.deepEqual(subject.manifest.collection_variations.map((entry) => entry.variation_id).sort(),
      manifest.collection_variations.map((entry) => entry.variation_id).sort());
    assert.deepEqual(subject.manifest.page_entries.map((entry) => entry.variation_id).sort(),
      manifest.page_entries.map((entry) => entry.variation_id).sort());
  } finally {
    fs.rmSync(fixtureRoot, { recursive: true, force: true });
  }
});

test("Phase253 subject and enumerated sources fail closed when malformed, missing, or empty", () => {
  assert.throws(() => transparency.parseSubjectJson("{", "Phase253 test subject"), /malformed JSON/);
  assert.throws(() => transparency.loadPhase253Subject({ GSD_PROHIB_SUBJECT: "  " }), /GSD_PROHIB_SUBJECT is missing or empty/);

  const tempRoot = fs.mkdtempSync(path.join(os.tmpdir(), "phase253-transparency-"));
  try {
    assert.throws(() => transparency.collectPhase253Subject(tempRoot), /required source is missing/);
    const guidePath = path.join(tempRoot, "guides/ui-story-lab.md");
    fs.mkdirSync(path.dirname(guidePath), { recursive: true });
    fs.writeFileSync(guidePath, " \n", "utf8");
    assert.throws(() => transparency.collectPhase253Subject(tempRoot), /required source is empty/);

    const missingInjected = transparency.loadPhase253Subject(
      { GSD_PROHIB_SUBJECT: "absent.json" }, tempRoot, tempRoot,
    );
    assert.fail(`missing injected file unexpectedly loaded: ${JSON.stringify(missingInjected)}`);
  } catch (error) {
    if (!/injected subject file is missing or unreadable/.test(error.message)) throw error;
  } finally {
    fs.rmSync(tempRoot, { recursive: true, force: true });
  }

  const emptyRoot = fs.mkdtempSync(path.join(os.tmpdir(), "phase253-empty-source-"));
  try {
    const guidePath = path.join(emptyRoot, "guides/ui-story-lab.md");
    fs.mkdirSync(path.dirname(guidePath), { recursive: true });
    fs.writeFileSync(guidePath, "", "utf8");
    assert.throws(() => transparency.collectPhase253Subject(emptyRoot), /required source is empty/);
  } finally {
    fs.rmSync(emptyRoot, { recursive: true, force: true });
  }

  assert.ok(fs.existsSync(CLEAN));
});
