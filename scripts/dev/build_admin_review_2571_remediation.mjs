import { createHash } from "node:crypto";
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const PHASE = path.join(ROOT, ".planning/phases/257.1-admin-scenario-design-review-and-coverage");
const AGGREGATE_PATH = path.join(PHASE, "257.1-REVIEW-LEDGER.json");
const CATALOG_PATH = path.join(PHASE, "257.1-CATALOG.json");
const OWNER_INDEX_PATH = path.join(ROOT, ".planning/todos/evidence/2026-11-11-admin-collection-feedback/INDEX.json");
const OUTPUT_PATH = path.join(PHASE, "257.1-REMEDIATION.json");

const groups = [
  {
    id: "money-action-truth-context",
    rank: 1,
    title: "Money-action confirmation and result truth",
    task_consequence: "A pending payment result currently uses the same image and completion wording as a confirmed refund; confirmation context and distinct result semantics affect high-impact billing actions.",
    accountable_role: "Phase 257.2 lifecycle owner with invoice, charge, subscription, and shared overlay source owners",
    target: "Proposed primary bounded Phase 257.2 batch; not activated",
  },
  {
    id: "shared-collection-controls-identity-empty",
    rank: 2,
    title: "Shared collection filters, identity, summaries, and empty states",
    task_consequence: "Repeated controls and summaries affect task finding, record identification, result interpretation, and empty-state recovery across multiple collections.",
    accountable_role: "Phase 257.2 lifecycle owner with DataTable, navigation, copy, and collection source owners",
    target: "Phase 257.2 disposition; split into a bounded follow-up before Phase 258 if outside the selected first batch",
  },
  {
    id: "recovery-queue-outcome-truth",
    rank: 3,
    title: "Recovery queue and recorded-outcome truth",
    task_consequence: "An active retry queue, recorded campaign outcomes, unknown amounts, and reporting-window summaries must not be presented as one zero or completion state.",
    accountable_role: "Recovery flow source owner and Phase 257.2 lifecycle owner",
    target: "Ranked bounded recovery follow-up before Phase 258; phase slot is not assigned",
  },
  {
    id: "activity-actor-return-context",
    rank: 4,
    title: "Activity, actor identity, and return context",
    task_consequence: "Operators need to connect an event to the billing question without treating record IDs as people or losing the scoped destination and return path.",
    accountable_role: "Activity and event source owners with Phase 257.2 lifecycle owner",
    target: "Ranked bounded activity follow-up before Phase 258; phase slot is not assigned",
  },
  {
    id: "integration-failure-reachability",
    rank: 5,
    title: "Reachable Webhook, Connect, and Commercial failure/recovery states",
    task_consequence: "Source-known failure and partial outcomes need reachable, distinguishable review states before an operator can choose a safe next step.",
    accountable_role: "Webhook, Connect, and Commercial source owners with Phase 257.2 lifecycle owner",
    target: "Ranked bounded flow follow-ups before Phase 258; each flow keeps its own authority and provider boundary",
  },
  {
    id: "customer-job-coherence",
    rank: 6,
    title: "Customer-to-subscription job coherence and result composition",
    task_consequence: "Mismatched fixtures and static first-step flow previews do not support one coherent customer investigation from lookup through safe next step and scoped return.",
    accountable_role: "Customer/subscription source and Storybook owners with Phase 257.2 lifecycle owner",
    target: "Ranked bounded customer-job follow-up before Phase 258; phase slot is not assigned",
  },
  {
    id: "storybook-specimen-and-contract-gaps",
    rank: 7,
    title: "Storybook specimen visibility and registry/contract documentation quality",
    task_consequence: "Static registries and contract cards document names, not rendered controls or composed product states; narrow host documentation issues remain scoped to the workbench.",
    accountable_role: "Phoenix Storybook source owner with Phase 257.2 lifecycle owner",
    target: "Ranked source-backed specimen or documentation follow-up before Phase 258; phase slot is not assigned",
  },
  {
    id: "billing-detail-evidence-and-legibility",
    rank: 8,
    title: "Remaining billing detail evidence and legibility",
    task_consequence: "Other billing detail findings need exact affected state evidence and a bounded owner even where the highest-risk action-result group does not apply.",
    accountable_role: "Billing detail source owner with Phase 257.2 lifecycle owner",
    target: "Ranked bounded billing-detail follow-up before Phase 258; phase slot is not assigned",
  },
];

const observationMap = [
  { ref: "F01", text: "Clarify the Customer billing attention count, its purpose, and its association.", imageFiles: ["customer-billing-count.png"], entries: ["area.customer-billing", "screen.invoice.collection"], jobs: ["flow.activity-development-review", "flow.invoice-investigation"], sources: ["accrue_admin/lib/accrue_admin/nav.ex", "accrue_admin/lib/accrue_admin/components/sidebar.ex", "accrue_admin/lib/accrue_admin/nav_badge_hook.ex"], group: "shared-collection-controls-identity-empty", remedy: "Name the badge predicate, scope, and job before retaining or removing it; compare the actual activity and invoice consumer. The screenshot alone does not establish the predicate." },
  { ref: "F02", text: "Make customer name, email, and identifier hierarchy deliberate; label what the ID identifies.", imageFiles: ["customer-collection.png", "customer-identity-crop.png"], entries: ["screen.customer.collection", "screen.customer.detail", "primitive.id-badge"], jobs: ["flow.customer-subscription-investigation"], sources: ["accrue_admin/lib/accrue_admin/live/customers_live.ex", "accrue_admin/lib/accrue_admin/components/data_table.ex"], group: "shared-collection-controls-identity-empty", remedy: "Use an explicit processor ID versus local UUID label, with purposeful name/email grouping and a clear destination; preserve actual identifier values and owner/customer distinctions." },
  { ref: "F03", text: "Keep results and table geometry stable when selecting On file with unchanged one-row results and reset.", imageFiles: ["customer-filter-all.png", "customer-filter-on-file.png"], entries: ["screen.customer.collection", "pattern.group.toolbar-search-filter-sort"], jobs: ["flow.customer-subscription-investigation"], sources: ["accrue_admin/lib/accrue_admin/components/data_table.ex", "accrue_admin/lib/accrue_admin/live/customers_live.ex"], group: "shared-collection-controls-identity-empty", remedy: "Compare same-result All → On file → Reset using identical viewport, theme, zoom, records, and control/table anchors; preserve URL/history and accessible feedback." },
  { ref: "F04", text: "Use one intentional invoice navigation and page name; owner delegated the selection.", imageFiles: [], entries: ["area.billing-records", "screen.invoice.collection", "flow.invoice-investigation"], jobs: ["flow.invoice-investigation"], sources: ["accrue_admin/lib/accrue_admin/nav.ex", "accrue_admin/lib/accrue_admin/live/invoices_live.ex"], group: "shared-collection-controls-identity-empty", remedy: "Carry the delegated recommendation **Invoices** for navigation and H1, then verify source-rendered text while preserving the existing route and status semantics. This is a recommendation, not a verbatim owner-selected string." },
  { ref: "F05", text: "Unify collection filters and use variants only where job or interaction requires them.", imageFiles: [], entries: ["pattern.group.toolbar-search-filter-sort", "pattern.group.table-empty-loading-error-pagination", "screen.customer.collection", "screen.invoice.collection", "screen.subscription.collection", "screen.connected-account.collection", "screen.webhook.collection", "screen.coupon.collection"], jobs: ["flow.customer-subscription-investigation", "flow.invoice-investigation", "flow.connected-account-investigation", "flow.webhook-recovery", "flow.coupon-review"], sources: ["accrue_admin/lib/accrue_admin/components/data_table.ex"], group: "shared-collection-controls-identity-empty", remedy: "Review the shared search/filter/reset/results contract across consumers; retain justified multi-status/payment-method variants and route/history/accessibility behavior." },
  { ref: "F06", text: "Apply intentional off-white input surfaces consistently where appropriate, including search and customer ID.", imageFiles: ["subscription-input-surfaces.png"], entries: ["screen.subscription.collection", "pattern.group.toolbar-search-filter-sort"], jobs: ["flow.customer-subscription-investigation"], sources: ["accrue_admin/lib/accrue_admin/components/data_table.ex", "accrue_admin/assets/css/theme.css", "accrue_admin/assets/css/app.css"], group: "shared-collection-controls-identity-empty", remedy: "Align semantic input/select variants in light and dark themes while preserving focus, disabled, and host-compatible states." },
  { ref: "F07", text: "Keep primary search/status controls stable when secondary filters expand.", imageFiles: ["subscription-filters-expanded.png"], entries: ["screen.subscription.collection", "pattern.group.toolbar-search-filter-sort"], jobs: ["flow.customer-subscription-investigation"], sources: ["accrue_admin/lib/accrue_admin/components/data_table.ex", "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex"], group: "shared-collection-controls-identity-empty", remedy: "Make secondary controls disclose in a deliberate region; verify closed/open, keyboard/focus, narrow/desktop, and unchanged primary-row anchors." },
  { ref: "F08", text: "Make the Past due or ending and All subscriptions preset purpose and selection unambiguous.", imageFiles: ["subscription-filtered-empty.png"], entries: ["screen.subscription.collection", "screen.webhook.collection", "screen.connected-account.collection", "pattern.group.toolbar-search-filter-sort"], jobs: ["flow.customer-subscription-investigation", "flow.webhook-recovery", "flow.connected-account-investigation"], sources: ["accrue_admin/lib/accrue_admin/live/subscriptions_live.ex", "accrue_admin/lib/accrue_admin/components/data_table.ex"], group: "shared-collection-controls-identity-empty", remedy: "State preset purpose and selected URL/status consistently; compare the distinct Connect/Webhook preset jobs instead of applying one unrelated visual variant." },
  { ref: "F09", text: "Avoid repeating zero counts when an empty-state hero already communicates no results; retain distinct empty/error/access states.", imageFiles: ["subscription-filtered-empty.png", "coupon-filtered-empty.png", "connect-attention-empty.png", "recovery-retry-empty.png"], entries: ["primitive.empty-state", "pattern.group.table-empty-loading-error-pagination", "screen.subscription.collection", "screen.coupon.collection", "screen.connected-account.collection", "screen.recovery.overview"], jobs: ["flow.coupon-review", "flow.connected-account-investigation", "flow.recovery-campaign-investigation"], sources: ["accrue_admin/lib/accrue_admin/components/data_table.ex", "accrue_admin/lib/accrue_admin/copy.ex"], group: "shared-collection-controls-identity-empty", remedy: "Use one visible results summary for populated lists and purposeful empty content for first-use, quiet, filtered-empty, error, retry, and missing-access cases." },
  { ref: "F10", text: "Clarify subscription and customer identity hierarchy and preserve the distinct destinations.", imageFiles: ["subscription-identity-and-links.png"], entries: ["screen.subscription.collection", "screen.subscription.detail", "screen.customer.detail", "primitive.id-badge"], jobs: ["flow.customer-subscription-investigation"], sources: ["accrue_admin/lib/accrue_admin/live/subscriptions_live.ex", "accrue_admin/lib/accrue_admin/components/data_table.ex"], group: "shared-collection-controls-identity-empty", remedy: "Label IDs and distinguish the existing subscription primary link from the customer-detail link; do not redirect the current primary destination." },
  { ref: "F11", text: "Remove redundant loaded/end-of-list labels for completed small lists while preserving real pagination and announcements.", imageFiles: ["webhook-collection.png"], entries: ["pattern.group.table-empty-loading-error-pagination", "screen.subscription.collection", "screen.webhook.collection", "screen.invoice.collection"], jobs: ["flow.webhook-recovery", "flow.customer-subscription-investigation", "flow.invoice-investigation"], sources: ["accrue_admin/lib/accrue_admin/components/data_table.ex"], group: "shared-collection-controls-identity-empty", remedy: "Review shared summary defaults against one-page and truly paginated lists; keep load-more, retry, failures, and useful screen-reader announcements." },
  { ref: "F12", text: "Recompose Recent activity so event, record, actor, time, link purpose, and relevant return scope read clearly.", imageFiles: ["recent-activity.png"], entries: ["screen.activity-development.dashboard", "screen.event.collection", "screen.event.detail", "flow.activity-development-review", "flow.event-investigation"], jobs: ["flow.activity-development-review", "flow.event-investigation"], sources: ["accrue_admin/lib/accrue_admin/live/dashboard_live.ex", "accrue_admin/lib/accrue_admin/live/events_live.ex", "accrue_admin/lib/accrue_admin/live/event_live.ex"], group: "activity-actor-return-context", remedy: "Make the event destination and return context explicit; keep unknown actor distinct from invoice ID, billed customer, owner, and Admin." },
  { ref: "F13", text: "Recompose recovery controls, funnel, MRR definition, retry queue, and empty states as one job.", imageFiles: ["recovery-overview.png", "recovery-funnel-empty.png", "recovery-retry-empty.png"], entries: ["screen.recovery.overview", "screen.recovery.campaign", "primitive.empty-state", "pattern.group.kpi-chart-table"], jobs: ["flow.recovery-campaign-investigation"], sources: ["accrue_admin/lib/accrue_admin/live/analytics/recovery_live.ex", "accrue_admin/lib/accrue_admin/live/analytics/campaign_live.ex"], group: "recovery-queue-outcome-truth", remedy: "Separate current retry queue from recorded campaign outcomes and unknown from zero; keep reporting window/UTC and annual MRR conversion explicit. Do not imply a measured zero funnel when source outcomes are absent." },
  { ref: "F14", text: "Make the webhook ID itself copyable without an icon and show success only after clipboard write succeeds.", imageFiles: ["webhook-collection.png"], entries: ["screen.webhook.collection", "screen.webhook.detail", "primitive.id-badge", "pattern.group.table-empty-loading-error-pagination"], jobs: ["flow.webhook-recovery"], sources: ["accrue_admin/lib/accrue_admin/components/data_table.ex", "accrue_admin/lib/accrue_admin/live/webhooks_live.ex", "accrue_admin/lib/accrue_admin/live/webhook_live.ex"], group: "shared-collection-controls-identity-empty", remedy: "Preserve owner request for click/keyboard ID copy without a small copy icon; announce “Copied to clipboard” only on success, provide denied/unavailable feedback, and retain a separate clear detail destination and replay authorization." },
  { ref: "F15", text: "Give coupon, validity, promotion-code, and zero-result summaries deliberate shared hierarchy without redundant empty counts.", imageFiles: ["coupon-filtered-empty.png"], entries: ["screen.coupon.collection", "pattern.group.kpi-chart-table", "primitive.empty-state"], jobs: ["flow.coupon-review"], sources: ["accrue_admin/lib/accrue_admin/live/coupons_live.ex", "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex", "accrue_admin/lib/accrue_admin/components/data_table.ex"], group: "shared-collection-controls-identity-empty", remedy: "Name what each metric helps decide and whether a zero value matters; use one summary and consistent empty-state hierarchy rather than adding KPI-card decoration by default." },
  { ref: "F16", text: "Group Connect filters deliberately; the supplied capture shows a wrapped long label, separated reset, presets, and redundant zero summary.", imageFiles: ["connect-attention-empty.png"], entries: ["screen.connected-account.collection", "pattern.group.toolbar-search-filter-sort", "pattern.group.table-empty-loading-error-pagination"], jobs: ["flow.connected-account-investigation"], sources: ["accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex", "accrue_admin/lib/accrue_admin/components/data_table.ex", "accrue_admin/assets/css/theme.css"], group: "shared-collection-controls-identity-empty", remedy: "Use primary/secondary control groups, aligned labels and enough text/padding space while preserving readiness/authorization meaning. The reported select-arrow clipping is not established by the inspected image; exact CSS viewport and zoom remain unknown." },
];

function readJson(file) { return JSON.parse(readFileSync(file, "utf8")); }
function unique(values) { return [...new Set(values)]; }
function allStrings(value, result = []) {
  if (typeof value === "string") result.push(value);
  else if (Array.isArray(value)) for (const item of value) allStrings(item, result);
  else if (value && typeof value === "object") for (const item of Object.values(value)) allStrings(item, result);
  return result;
}
function sourcePaths(finding) {
  const direct = finding.source_record?.source_paths || [];
  const matches = (finding.source || "").match(/(?:accrue_admin|storybook)\/[A-Za-z0-9_./-]+\.(?:exs|ex|js|css)\b/g) || [];
  return unique([...direct, ...matches]).filter((candidate) =>
    existsSync(path.resolve(ROOT, candidate)) || existsSync(path.resolve(ROOT, "accrue_admin", candidate))
  );
}
function chooseGroup(finding) {
  const source = sourcePaths(finding).join(" ").toLowerCase();
  const text = `${finding.title} ${finding.source} ${finding.task_consequence}`.toLowerCase();
  if (/shared-(controls|evidence|patterns)/.test(finding.batch)) return "storybook-specimen-and-contract-gaps";
  if (/charge_live|invoice_live|subscription_live/.test(source) && /refund|void|cancel|step.?up|dispatch|result|outcome|confirm|pending|uncertain/.test(text)) return "money-action-truth-context";
  if (/recovery|campaign|retry|funnel|mrr/.test(`${source} ${text}`)) return "recovery-queue-outcome-truth";
  if (/dashboard_live|events_live|event_live|activity|actor/.test(`${source} ${text}`)) return "activity-actor-return-context";
  if (/data_table|toolbar|filter|identity|summary|empty|pagination|end.of.list|loaded|\bnav\.ex|sidebar/.test(`${source} ${text}`)) return "shared-collection-controls-identity-empty";
  if (/webhook|connect|coupon|promotion|commercial|connected_account/.test(`${source} ${text}`) || ["audit-delivery", "connected-accounts", "commercial"].includes(finding.batch)) return "integration-failure-reachability";
  if (["customer-subscription"].includes(finding.batch)) return "customer-job-coherence";
  if (["billing-records"].includes(finding.batch)) return "billing-detail-evidence-and-legibility";
  if (finding.batch === "recovery") return "recovery-queue-outcome-truth";
  if (finding.batch === "activity-development") return "activity-actor-return-context";
  return "storybook-specimen-and-contract-gaps";
}

const aggregate = readJson(AGGREGATE_PATH);
const catalog = readJson(CATALOG_PATH);
const ownerIndex = readJson(OWNER_INDEX_PATH);
const catalogById = new Map(catalog.entries.map((entry) => [entry.id, entry]));
const allCaseIds = new Set(aggregate.cases.map((record) => record.source_case_id));
const caseBySourceId = new Map(aggregate.cases.map((record) => [record.source_case_id, record]));
const groupsById = new Map(groups.map((group) => [group.id, group]));
const findings = aggregate.findings.map((record) => {
  const groupId = chooseGroup(record);
  const group = groupsById.get(groupId);
  if (!group) throw new Error(`${record.canonical_finding_id} has no reviewed follow-up group`);
  const reach = record.source_record?.reach ?? record.reach;
  const reachStrings = allStrings(reach);
  const evidenceStrings = allStrings(record.evidence || []);
  const affectedCaseIds = unique([...reachStrings, ...evidenceStrings])
    .filter((value) => allCaseIds.has(value))
    .map((value) => `${record.batch}::${value}`)
    .sort();
  const affectedEntries = unique([
    ...(Array.isArray(reach?.entry_ids) ? reach.entry_ids : []),
    ...(Array.isArray(reach?.entries) ? reach.entries : []),
    ...affectedCaseIds.map((id) => caseBySourceId.get(id.slice(record.batch.length + 2))?.entry_id),
  ].filter((value) => typeof value === "string" && catalogById.has(value))).sort();
  const affectedJobs = affectedEntries.filter((entryId) => catalogById.get(entryId)?.tier === "Flow").sort();
  const originalStatus = record.source_record?.status || "open";
  const disposition = originalStatus === "preserve" || originalStatus === "dispositioned_provenance_note"
    ? "Preserve the source-bounded evidence/provenance statement; do not recast it as a demonstrated product defect. Reopen only if a current rendered or source change contradicts the exact claim."
    : originalStatus === "not-established"
      ? `Evidence gap: retain the stated non-claim and assign the missing exact state/interaction evidence to ${group.title}; do not report it as implemented behavior.`
      : originalStatus === "evidence-qualified"
        ? `Qualified issue: retain the current capture/source limits and re-evaluate only the affected states in ${group.title}.`
        : `Open finding: preserve the original consequence and evidence, then review the affected consumers in ${group.title}. No repair is claimed.`;
  const followUpStatus = originalStatus === "preserve" || originalStatus === "dispositioned_provenance_note" ? "preserved-source-bound-limit" : originalStatus === "not-established" ? "evidence-gap-open" : "product-or-review-finding-open";
  return {
    canonical_finding_id: record.canonical_finding_id,
    batch: record.batch,
    source_finding_id: record.source_finding_id,
    source_status: originalStatus,
    source_ledger_path: record.source_ledger_path,
    source_ledger_sha256: record.source_ledger_sha256,
    source_record_pointer: record.source_record_pointer,
    source_record: record.source_record,
    title: record.title,
    source: record.source,
    source_paths: sourcePaths(record),
    severity: record.severity,
    reach: record.reach,
    affected_catalog_entries: affectedEntries,
    affected_jobs: affectedJobs,
    affected_case_ids: affectedCaseIds,
    task_consequence: record.task_consequence,
    exact_evidence: record.evidence,
    source_disposition: record.disposition,
    followup_group_id: group.id,
    followup_rank: group.rank,
    followup_accountable_role: group.accountable_role,
    followup_target: group.target,
    followup_status: followUpStatus,
    disposition,
  };
});

const observations = observationMap.map((observation) => {
  const group = groupsById.get(observation.group);
  const entries = observation.entries.map((id) => {
    if (!catalogById.has(id)) throw new Error(`${observation.ref} names an unknown catalog entry ${id}`);
    return id;
  });
  const jobs = observation.jobs.map((id) => {
    if (!catalogById.has(id) || catalogById.get(id).tier !== "Flow") throw new Error(`${observation.ref} names an unknown/non-flow job ${id}`);
    return id;
  });
  const ownerImages = observation.imageFiles.map((file) => {
    const source = ownerIndex.images.find((image) => image.file === file);
    if (!source) throw new Error(`${observation.ref} image is not in the immutable owner index: ${file}`);
    return { file: source.file, sha256: source.sha256, image_pixels: source.image_pixels, theme_observed: source.theme_observed, css_viewport: source.css_viewport, browser_zoom: source.browser_zoom, provenance: source.source };
  });
  return {
    ref: observation.ref,
    owner_observation: observation.text,
    catalog_entries: entries,
    jobs,
    shared_source_owners: observation.sources,
    owner_image_refs: ownerImages,
    source_feedback_note: ".planning/notes/2026-11-11-admin-ui-owner-feedback.md",
    proposed_followup_group_id: group.id,
    proposed_followup_rank: group.rank,
    proposed_remediation: observation.remedy,
    status: "open-for-257.2-disposition-and-source-bound-follow-up",
    comprehension_status: "unmeasured; waived manual gate remains nonblocking",
  };
});

const primaryCases = aggregate.cases.filter((record) =>
  ["screen.invoice.detail", "screen.payment.detail", "screen.subscription.detail"].includes(record.entry_id) &&
  /^(review_|awaiting_step_up|dispatching|result_|void|refund|confirmed|pending|failed|unconfirmed|uncertain)/i.test(record.state));
const primaryBindings = unique(primaryCases.map((record) => JSON.stringify({
  entry_id: record.entry_id,
  state: record.state,
  route: record.capture.route,
  scenario: record.capture.scenario,
  theme: record.capture.theme,
  viewport_css_px: record.capture.viewport_css_px,
  container_css_px: record.capture.container_css_px,
  zoom: record.capture.zoom,
}))).map((value) => JSON.parse(value)).sort((a, b) => JSON.stringify(a).localeCompare(JSON.stringify(b)));

const proposal = {
  schema_version: 1,
  artifact_kind: "source-qualified-admin-remediation-proposals",
  status: "proposal-only-not-activated",
  source_aggregate_path: "257.1-REVIEW-LEDGER.json",
  source_aggregate_sha256: createHash("sha256").update(readFileSync(AGGREGATE_PATH)).digest("hex"),
  design_review_path: "257.1-DESIGN-REVIEW.md",
  phase_boundary: "Do not activate Phase 257.2 or Phase 258 here. Phase numbers/slots for follow-up flows remain lifecycle-owner decisions.",
  recommendation: "Prioritize truthful money-action result and confirmation context before treating pending billing outcomes as successful or starting Phase 258. Keep the proposal bounded to existing invoice, payment, and subscription detail result/review states.",
  priority_groups: groups,
  primary_257_2_batch: {
    proposal_id: "money-action-truth-context",
    title: "Money-action confirmation and result truth across invoice, payment, and subscription review",
    status: "proposed-not-activated",
    why_first: "A payment pending and confirmed pair is byte-identical and uses copy that says a refund was created. This is a result-truth risk on a consequential billing task, not an inventory-count issue.",
    jobs: ["flow.invoice-investigation", "flow.payment-investigation", "flow.customer-subscription-investigation"],
    catalog_entries: ["screen.invoice.detail", "screen.payment.detail", "screen.subscription.detail"],
    story_sources: ["storybook/pages/billing_records.story.exs", "storybook/pages/payment.story.exs", "storybook/pages/customer_billing.story.exs"],
    production_source_owners: [
      "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
      "accrue_admin/lib/accrue_admin/live/charge_live.ex",
      "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
      "accrue_admin/lib/accrue_admin/components/overlay.ex",
      "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex",
      "accrue_admin/lib/accrue_admin/copy.ex",
      "accrue_admin/assets/css/theme.css",
      "accrue_admin/assets/css/app.css",
    ],
    source_case_ids: primaryCases.map((record) => record.canonical_case_id).sort(),
    distinct_states: unique(primaryCases.map((record) => record.state)).sort(),
    route_scenario_state_bindings: primaryBindings,
    inspected_payment_result_evidence: [
      { case_id: "screen.payment.detail::result_confirmed::light::viewport-1280", path: "evidence/billing-records/supplemental-outcome-feedback/run-a9c94283-82e2-46e9-a47d-695ce80b8dd2/captures/screen.payment.detail_result_confirmed_light_viewport-1280__supplemental-billing-records-outcome-feedback.png", sha256: "fd0fb9bda55ea7054138d8dc66088edad4302bd0c014aa6683c081e705867bde" },
      { case_id: "screen.payment.detail::result_pending::light::viewport-1280", path: "evidence/billing-records/supplemental-outcome-feedback/run-a9c94283-82e2-46e9-a47d-695ce80b8dd2/captures/screen.payment.detail_result_pending_light_viewport-1280__supplemental-billing-records-outcome-feedback.png", sha256: "fd0fb9bda55ea7054138d8dc66088edad4302bd0c014aa6683c081e705867bde" },
    ],
    preserve: [
      "Keep each billed customer, billed owner, event actor, connected account, and current Admin distinct.",
      "Keep exact action target, amount, currency, and status visible through review and result.",
      "A pending result is not confirmed; failed means no accepted action; unconfirmed remains uncertain and must not auto-retry.",
      "Cancellation and refund confirmations remain separate, explicit authority boundaries; dismiss/back does not dispatch or mutate.",
      "Preserve mounted authorization, host-owned step-up enforcement, fresh-target checks, provider ownership, scoped activity evidence, and the user’s return route/context.",
      "Do not claim a local synthetic result as a provider outcome or persistence evidence.",
    ],
    matched_before_after_dimensions: ["route", "source story/scenario", "exact state/case ID", "viewport CSS width", "container width", "light/dark theme", "zoom", "brand profile", "settled rendered styles", "capture region and visible result content"],
    focused_existing_test_owners: [
      "accrue_admin/test/accrue_admin/live/charge_live_test.exs",
      "accrue_admin/test/accrue_admin/live/invoice_live_test.exs",
      "accrue_admin/test/accrue_admin/live/subscription_live_test.exs",
      "accrue_admin/test/accrue_admin/live/step_up_test.exs",
      "accrue_admin/e2e/admin-page-flow-phase191.spec.js",
    ],
    independent_rendered_acceptance: "An independent reviewer sees actual Accrue product result/review content at the exact story route and state, confirms distinct confirmed/pending/failed/unconfirmed messages, readable action/target recap and contrast, and verifies dismissal/return boundaries. Static registry cards and schema presence do not count.",
    out_of_scope: ["No provider calls, email, webhooks, clock changes, new dependencies, CI expansion, fixture/auth/default edits, phase activation, or product changes in this review plan."],
  },
  remaining_ranked_followups: groups.filter((group) => group.id !== "money-action-truth-context").map((group) => ({
    proposal_id: group.id,
    rank: group.rank,
    title: group.title,
    task_consequence: group.task_consequence,
    accountable_role: group.accountable_role,
    target: group.target,
    status: "open-and-accountable; no phase slot assigned",
  })),
  findings,
  owner_feedback: observations,
  owner_feedback_source_index: ".planning/todos/evidence/2026-11-11-admin-collection-feedback/INDEX.json",
};

writeFileSync(OUTPUT_PATH, `${JSON.stringify(proposal, null, 2)}\n`);
console.log(JSON.stringify({ status: "remediation_written", findings: findings.length, owner_observations: observations.length, primary_cases: primaryCases.length, groups: groups.length, output: path.relative(ROOT, OUTPUT_PATH) }));
