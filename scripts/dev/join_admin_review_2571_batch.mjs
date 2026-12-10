import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const PHASE_DIR = path.join(ROOT, ".planning/phases/257.1-admin-scenario-design-review-and-coverage");

function fail(message) {
  throw new Error(message);
}

function readJson(relativePath, label) {
  const fullPath = path.resolve(ROOT, relativePath);
  try {
    return { value: JSON.parse(readFileSync(fullPath, "utf8")), fullPath };
  } catch (error) {
    fail(`${label}: ${error.message}`);
  }
}

function digest(bytes) {
  return createHash("sha256").update(bytes).digest("hex");
}

function relativePhasePath(fullPath) {
  const relative = path.relative(PHASE_DIR, fullPath).split(path.sep).join("/");
  if (!relative || relative === ".." || relative.startsWith("../") || path.isAbsolute(relative)) {
    fail(`evidence path is outside the Phase 257.1 directory: ${fullPath}`);
  }
  return relative;
}

function technicalMatrix(row, receipt) {
  const geometry = row.measured_property?.geometry || {};
  const axe = row.measured_property?.axe || {};
  return {
    result: row.result,
    owner: "admin-storybook-a11y-phase200.spec.js",
    case_open_findings: row.case_open_findings ?? 0,
    missing_control_name_count: row.measured_property?.missingControlNames?.length ?? 0,
    measured_overflow_count: geometry.overflowing_elements?.length ?? 0,
    critical_or_serious_axe_count: axe.critical_or_serious_count ?? 0,
    page_errors: receipt.browser_diagnostics?.page_errors?.length ?? 0,
    failed_requests: receipt.browser_diagnostics?.failed_requests?.length ?? 0,
    failed_responses: receipt.browser_diagnostics?.failed_responses?.length ?? 0,
    note: "Technical measurement completed; this is not a design acceptance.",
  };
}

function main(configPath) {
  const { value: config } = readJson(configPath, "join config");
  const { value: assignments } = readJson(".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-BATCHES.json", "batch manifest");
  const { value: catalog } = readJson(".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json", "catalog");
  const batch = assignments.batches.find((item) => item.name === config.batch);
  if (!batch) fail(`unknown batch: ${config.batch}`);
  if (!["ordinary", "all"].includes(config.slice)) fail("slice must be ordinary or all");

  const expectedCaseIds = config.slice === "ordinary" ? batch.ordinary_case_ids : batch.case_ids;
  const casesById = new Map();
  const runRecords = [];
  const runDataById = new Map();

  for (const runConfig of config.runs || []) {
    const runRoot = path.resolve(ROOT, runConfig.path);
    const { value: manifest } = readJson(path.relative(ROOT, path.join(runRoot, "run-manifest.json")), "run manifest");
    const { value: receipt } = readJson(path.relative(ROOT, path.join(runRoot, "257.1-capture-receipt.json")), "capture receipt");
    const { value: rendered } = readJson(path.relative(ROOT, path.join(runRoot, "257.1-rendered-cases.json")), "rendered cases");
    const manifestPath = path.join(runRoot, "run-manifest.json");
    const receiptPath = path.join(runRoot, "257.1-capture-receipt.json");
    const renderedPath = path.join(runRoot, "257.1-rendered-cases.json");
    runRecords.push({
      id: manifest.run_id,
      producer: manifest.producer,
      manifest_status: manifest.status,
      receipt_status: receipt.run_status,
      selected_case_count: manifest.selected_case_ids?.length ?? 0,
      actual_capture_count: manifest.captures?.length ?? 0,
      manifest_path: relativePhasePath(manifestPath),
      manifest_sha256: digest(readFileSync(manifestPath)),
      receipt_path: relativePhasePath(receiptPath),
      receipt_sha256: digest(readFileSync(receiptPath)),
      rendered_cases_path: relativePhasePath(renderedPath),
      rendered_cases_sha256: digest(readFileSync(renderedPath)),
      ...(runConfig.disposition_path ? { disposition_path: runConfig.disposition_path } : {}),
    });
    runDataById.set(manifest.run_id, { manifest, receipt, rendered });
    if (runConfig.include_cases === false) continue;

    const receiptRows = new Map((receipt.rows || []).map((row) => [
      `${row.entry_id}::${row.state}::${row.theme}::${row.width}`,
      row,
    ]));
    const renderedRows = new Map((rendered.rows || []).map((row) => [
      `${row.entry_id}::${row.state}::${row.theme}::${row.width}`,
      row,
    ]));
    const captures = new Map((manifest.captures || [])
      .filter((item) => !String(item.id).includes("::supplemental::"))
      .map((item) => [item.case_id, item]));

    // A partial attempt can list the full intended selection while retaining
    // only the exact captures that completed. Join those immutable rows and
    // let the consumer's exact-set gate reject any uncovered case after the
    // matching resumption runs have been assembled.
    for (const [caseId, manifestCapture] of captures) {
      if (!expectedCaseIds.includes(caseId)) continue;
      const [entryId, state, theme, width] = caseId.split("::");
      const receiptRow = receiptRows.get(caseId);
      const renderedRow = renderedRows.get(caseId);
      const capture = receiptRow?.review_capture;
      const entry = catalog.entries.find((item) => item.id === entryId);
      if (!entry || !capture || !renderedRow?.review_capture || !manifestCapture) {
        fail(`${caseId} is missing exact capture metadata from the run receipt, rendered rows, or manifest`);
      }
      if (capture.sha256 !== manifestCapture.sha256 || capture.path !== manifestCapture.path) {
        fail(`${caseId} receipt capture differs from its immutable run-manifest record`);
      }
      const indexCardScope = capture.profile?.name === "storybook-accrue-admin-sandbox"
        ? {
            claim_scope: "state_identity_only",
            claim_scope_provenance: {
              source_profile: capture.profile.name,
              source_field: "profile.host_context.specimen_scope",
              specimen_scope: capture.profile.host_context?.specimen_scope,
              rendered_control_count: capture.profile.host_context?.rendered_control_count,
              source_bindings: capture.profile.host_context?.source_bindings,
              visible_state_evidence: "family_and_applicable_state_taxonomy_only",
              requested_state_identity_basis: "case_id/source/receipt metadata; not a visually selected state",
              resolution: "Pixels establish the family and listed applicable-state taxonomy; requested case/state identity comes from source/receipt metadata, not a visually selected state; no component control or state change is rendered.",
            },
          }
        : capture.profile?.name === "storybook-pattern-contract-documentation"
          ? {
              claim_scope: "state_identity_only",
              claim_scope_provenance: {
                source_profile: capture.profile.name,
                source_field: "profile.host_context.specimen_scope",
                specimen_scope: capture.profile.host_context?.specimen_scope,
                rendered_control_count: capture.profile.host_context?.rendered_control_count,
                source_bindings: capture.profile.host_context?.source_bindings,
                visible_state_evidence: "group_contract_state_taxonomy_only",
                requested_state_identity_basis: "case_id/source/receipt metadata; not a visually selected state",
                resolution: "Pixels establish the static group contract and listed state taxonomy only; requested case/state identity comes from source/receipt metadata; no product control, outcome, or state change is rendered.",
              },
            }
        : {};
      casesById.set(caseId, {
        case_id: caseId,
        entry_id: entryId,
        state,
        theme,
        width,
        source_sha256: capture.source_sha256,
        source_paths: entry.source_refs.map((item) => item.path).filter(Boolean),
        source_refs: entry.source_refs,
        story_refs: entry.story_refs,
        status: "reviewed",
        finding_ids: [],
        technical_matrix: technicalMatrix(receiptRow, receipt),
        capture_id: capture.id,
        capture,
        ...indexCardScope,
      });
    }
  }

  const artifactsByCase = new Map();
  const artifacts = [];
  const reviewerArtifacts = [];
  for (const artifactPath of config.reviewer_artifacts || []) {
    const { value: artifact, fullPath } = readJson(artifactPath, "reviewer artifact");
    const artifactSha256 = digest(readFileSync(fullPath));
    artifacts.push({
      path: relativePhasePath(fullPath),
      sha256: artifactSha256,
      reviewer: artifact.reviewer,
      reviewed_case_count: artifact.reviewed_cases?.length ?? 0,
      finding_count: artifact.findings?.length ?? 0,
    });
    reviewerArtifacts.push({ artifact, artifactPath: relativePhasePath(fullPath), artifactSha256 });
    for (const reviewed of artifact.reviewed_cases || []) {
      const existing = artifactsByCase.get(reviewed.case_id) || [];
      existing.push({ artifact, artifactSha256, artifactPath: relativePhasePath(fullPath), reviewed });
      artifactsByCase.set(reviewed.case_id, existing);
    }
  }

  for (const [caseId, row] of casesById) {
    const matches = (artifactsByCase.get(caseId) || []).filter((match) => match.reviewed.sha256 === row.capture.sha256);
    if (matches.length !== 1) fail(`${caseId} requires one reviewer record bound to its exact image hash; found ${matches.length}`);
    const { artifact, artifactSha256, artifactPath, reviewed } = matches[0];
    if (row.claim_scope && reviewed.claim_scope !== row.claim_scope) {
      fail(`${caseId} reviewer claim scope differs from its source-bound index-card disposition`);
    }
    row.review = {
      independent_reviewer: {
        identity: artifact.reviewer,
        role: artifact.reviewer_role || artifact.role || "Independent visual and product-design reviewer; direct image inspection.",
      },
      verdict: artifact.verdict || "accepted_with_findings",
      inspected_captures: [{
        capture_id: row.capture.id,
        sha256: row.capture.sha256,
        content_specific_reason: reviewed.content_specific_reason,
        ...(reviewed.claim_scope ? { claim_scope: reviewed.claim_scope } : {}),
      }],
      assessment: artifact.assessment,
      ownership: artifact.ownership,
      evidence_labels: artifact.evidence_labels,
      claim_limits: artifact.claim_limits,
      reviewer_artifact_path: artifactPath,
      reviewer_artifact_sha256: artifactSha256,
    };
  }

  const supplementalArtifacts = [];
  const supplementalRecords = [];
  const rawSupplementalDispositions = [];
  const rawSupplementalCoverageGaps = [];
  const supplementalByArtifactAndCase = new Map();
  for (const artifactPath of config.supplemental_reviewer_artifacts || []) {
    const { value: artifact, fullPath } = readJson(artifactPath, "supplemental reviewer artifact");
    const relative = relativePhasePath(fullPath);
    const artifactSha256 = digest(readFileSync(fullPath));
    supplementalArtifacts.push({
      path: relative,
      readPath: path.relative(ROOT, fullPath).split(path.sep).join("/"),
      sha256: artifactSha256,
      reviewer: artifact.reviewer,
    });
    for (const reviewed of artifact.reviewed_cases || []) {
      if (!reviewed.supplemental_capture_id) fail(`${relative} reviewer row has no exact supplemental capture ID`);
      const baseCase = casesById.get(reviewed.case_id);
      if (!baseCase) fail(`${relative} reviewer row references an unassembled base case: ${reviewed.case_id}`);
      const matchingRuns = [];
      for (const [runId, runData] of runDataById) {
        const [entryId, state, theme, width] = reviewed.case_id.split("::");
        const receiptRow = (runData.receipt.rows || []).find((row) =>
          `${row.entry_id}::${row.state}::${row.theme}::${row.width}` === `${entryId}::${state}::${theme}::${width}`
        );
        const capture = receiptRow?.supplemental_capture;
        const manifestCapture = (runData.manifest.captures || []).find((item) => item.id === reviewed.supplemental_capture_id);
        const renderedRow = (runData.rendered.rows || []).find((row) =>
          `${row.entry_id}::${row.state}::${row.theme}::${row.width}` === reviewed.case_id
        );
        if (
          capture?.id === reviewed.supplemental_capture_id &&
          capture.sha256 === reviewed.sha256 &&
          manifestCapture?.sha256 === capture.sha256 &&
          manifestCapture?.path === capture.path &&
          renderedRow?.supplemental_capture?.id === capture.id &&
          renderedRow?.supplemental_capture?.sha256 === capture.sha256
        ) {
          matchingRuns.push({ runId, capture });
        }
      }
      if (matchingRuns.length !== 1) {
        fail(`${reviewed.supplemental_capture_id} must match one exact receipt/render/manifest run; found ${matchingRuns.length}`);
      }
      const { capture } = matchingRuns[0];
      const regionMarker = "::supplemental::";
      const regionIndex = capture.id.lastIndexOf(regionMarker);
      if (regionIndex < 0) fail(`${capture.id} has no supplemental region identity`);
      const regionId = capture.id.slice(regionIndex + regionMarker.length);
      const review = {
        independent_reviewer: {
          identity: artifact.reviewer,
          role: artifact.reviewer_role || artifact.role || "Independent visual and product-design reviewer; direct image inspection.",
        },
        verdict: artifact.verdict || (artifact.findings?.length ? "accepted_with_findings" : "accepted"),
        verdict_basis: "Ledger synthesis from the retained supplemental image assessment and image-specific reasons.",
        inspected_captures: [{
          capture_id: capture.id,
          sha256: capture.sha256,
          content_specific_reason: reviewed.content_specific_reason,
        }],
        assessment: artifact.assessment,
        ownership: artifact.ownership,
        evidence_labels: artifact.evidence_labels,
        claim_limits: artifact.claim_limits,
        reviewer_artifact_path: relative,
        reviewer_artifact_sha256: artifactSha256,
      };
      const record = {
        case_id: reviewed.case_id,
        capture,
        region_id: regionId,
        reviewer_artifact_path: relative,
        reviewer_artifact_sha256: artifactSha256,
        review,
      };
      supplementalRecords.push(record);
      supplementalByArtifactAndCase.set(`${relative}::${reviewed.case_id}`, record);
    }
    for (const disposition of artifact.capture_dispositions || []) {
      rawSupplementalDispositions.push({ artifact, relative, artifactSha256, disposition });
    }
    for (const gap of artifact.coverage_gaps || []) {
      rawSupplementalCoverageGaps.push({ artifact, relative, artifactSha256, gap });
    }
  }

  const supplementalCaptureDispositions = [];
  const dispositionIds = new Set();
  for (const { artifact, relative, artifactSha256, disposition } of rawSupplementalDispositions) {
    const captureId = disposition.supplemental_capture_id;
    if (!captureId || disposition.status !== "duplicate_unaccepted") {
      fail(`${relative} capture disposition must identify a duplicate_unaccepted supplemental capture`);
    }
    if (dispositionIds.has(captureId)) fail(`${captureId} has more than one capture disposition`);
    dispositionIds.add(captureId);
    if (supplementalRecords.some((record) => record.capture.id === captureId)) {
      fail(`${captureId} cannot be both independently reviewed and dispositioned`);
    }
    const baseCase = casesById.get(disposition.case_id);
    if (!baseCase) fail(`${relative} capture disposition references an unassembled base case: ${disposition.case_id}`);
    if (!disposition.reason) fail(`${captureId} capture disposition has no reason`);
    const matchingRuns = [];
    for (const [runId, runData] of runDataById) {
      const [entryId, state, theme, width] = disposition.case_id.split("::");
      const receiptRow = (runData.receipt.rows || []).find((row) =>
        `${row.entry_id}::${row.state}::${row.theme}::${row.width}` === `${entryId}::${state}::${theme}::${width}`
      );
      const capture = receiptRow?.supplemental_capture;
      const manifestCapture = (runData.manifest.captures || []).find((item) => item.id === captureId);
      const renderedRow = (runData.rendered.rows || []).find((row) =>
        `${row.entry_id}::${row.state}::${row.theme}::${row.width}` === disposition.case_id
      );
      if (
        capture?.id === captureId &&
        capture.case_id === disposition.case_id &&
        capture.path === disposition.path &&
        capture.sha256 === disposition.sha256 &&
        manifestCapture?.case_id === disposition.case_id &&
        manifestCapture?.path === capture.path &&
        manifestCapture?.sha256 === capture.sha256 &&
        renderedRow?.supplemental_capture?.id === capture.id &&
        renderedRow?.supplemental_capture?.path === capture.path &&
        renderedRow?.supplemental_capture?.sha256 === capture.sha256
      ) {
        matchingRuns.push({ runId, capture });
      }
    }
    if (matchingRuns.length !== 1) fail(`${captureId} disposition must match one exact receipt/render/manifest run; found ${matchingRuns.length}`);
    const { runId, capture } = matchingRuns[0];
    const captureFullPath = path.resolve(PHASE_DIR, capture.path);
    const captureRelativePath = path.relative(PHASE_DIR, captureFullPath);
    if (captureRelativePath === ".." || captureRelativePath.startsWith(`..${path.sep}`) || path.isAbsolute(captureRelativePath)) {
      fail(`${captureId} disposition path escapes the Phase 257.1 evidence root`);
    }
    if (digest(readFileSync(captureFullPath)) !== capture.sha256) fail(`${captureId} disposition image hash differs from its retained bytes`);
    const representativeId = disposition.duplicate_of?.supplemental_capture_id;
    const representative = supplementalRecords.find((record) => record.capture.id === representativeId);
    const captureIdentity = disposition.case_id.split("::");
    const representativeIdentity = representative?.case_id.split("::") || [];
    if (
      !representative ||
      representative.capture.path !== disposition.duplicate_of?.path ||
      representative.capture.sha256 !== disposition.duplicate_of?.sha256 ||
      representative.capture.sha256 !== capture.sha256 ||
      captureIdentity[0] !== representativeIdentity[0] ||
      captureIdentity[2] !== representativeIdentity[2] ||
      captureIdentity[3] !== representativeIdentity[3]
    ) {
      fail(`${captureId} duplicate disposition has no exact independently reviewed image representative`);
    }
    supplementalCaptureDispositions.push({
      case_id: disposition.case_id,
      capture,
      status: "duplicate_unaccepted",
      reason: disposition.reason,
      duplicate_of: {
        capture_id: representative.capture.id,
        path: representative.capture.path,
        sha256: representative.capture.sha256,
      },
      reviewer_artifact_path: relative,
      reviewer_artifact_sha256: artifactSha256,
      disposition_reviewer: artifact.reviewer,
    });
    if (supplementalCaptureDispositions.at(-1).capture.run_id !== runId) fail(`${captureId} disposition run identity differs`);
  }

  const supplementalCoverageGaps = [];
  for (const { artifact, relative, artifactSha256, gap } of rawSupplementalCoverageGaps) {
    const disposition = supplementalCaptureDispositions.find((item) => item.capture.id === gap.supplemental_capture_id);
    const relatedSupplemental = supplementalRecords.find((item) => item.capture.id === gap.related_reviewed_region?.supplemental_capture_id);
    const relatedBase = gap.related_reviewed_region?.capture_id
      ? casesById.get(gap.related_reviewed_region.case_id)
      : undefined;
    const related = relatedSupplemental || relatedBase;
    if (
      !disposition ||
      disposition.case_id !== gap.case_id ||
      disposition.capture.path !== gap.path ||
      disposition.capture.sha256 !== gap.sha256 ||
      gap.status !== "state_specific_projection_region_unverified" ||
      gap.duplicate_of?.supplemental_capture_id !== disposition.duplicate_of.capture_id ||
      gap.duplicate_of?.path !== disposition.duplicate_of.path ||
      gap.duplicate_of?.sha256 !== disposition.duplicate_of.sha256 ||
      !related ||
      related.case_id !== gap.related_reviewed_region.case_id ||
      related.case_id !== gap.case_id ||
      related.capture.path !== gap.related_reviewed_region.path ||
      related.capture.sha256 !== gap.related_reviewed_region.sha256 ||
      (relatedSupplemental
        ? relatedSupplemental.capture.id !== gap.related_reviewed_region.supplemental_capture_id
        : relatedBase.capture_id !== gap.related_reviewed_region.capture_id || gap.related_reviewed_region.claim_scope !== "state_identity_only")
    ) {
      fail(`${gap.supplemental_capture_id || "supplemental coverage gap"} is not tied to its exact unaccepted image and reviewed same-state evidence`);
    }
    supplementalCoverageGaps.push({
      ...gap,
      reviewer: artifact.reviewer,
      reviewer_artifact_path: relative,
      reviewer_artifact_sha256: artifactSha256,
    });
  }

  const supplementalCaptureIds = [];
  for (const runData of runDataById.values()) {
    for (const capture of runData.manifest.captures || []) {
      if (String(capture.id).includes("::supplemental::")) supplementalCaptureIds.push(capture.id);
    }
  }
  const accountedSupplementalIds = [
    ...supplementalRecords.map((record) => record.capture.id),
    ...supplementalCaptureDispositions.map((record) => record.capture.id),
  ];
  const sortIds = (values) => [...values].sort();
  if (new Set(supplementalCaptureIds).size !== supplementalCaptureIds.length) {
    fail("supplemental capture runs contain duplicate exact capture IDs");
  }
  if (JSON.stringify(sortIds(supplementalCaptureIds)) !== JSON.stringify(sortIds(accountedSupplementalIds))) {
    fail("supplemental capture runs are not fully reconciled to independent reviews or explicit dispositions");
  }

  const assembledFindings = [];
  const findingIdsByCase = new Map();
  const supplementalCapturesById = new Map(supplementalRecords.map((record) => [record.capture.id, record.capture]));
  const reviewerFindingSources = [
    ...reviewerArtifacts.map((item) => ({ ...item, supplemental: false })),
    ...supplementalArtifacts.map((item) => ({ ...item, supplemental: true })),
  ];
  for (const source of reviewerFindingSources) {
    const artifact = source.artifact || readJson(source.readPath, "supplemental reviewer artifact").value;
    const sourcePath = source.artifactPath || source.path;
    for (const [index, finding] of (artifact.findings || []).entries()) {
      const sourceId = finding.id || `finding-${index + 1}`;
      const findingId = `BR-${sourcePath.split("/").pop().replace(/\.json$/, "").toUpperCase().replace(/[^A-Z0-9]+/g, "-")}-${String(index + 1).padStart(2, "0")}`;
      const evidence = (finding.evidence || []).map((item) => {
        const suppliedCaptureId = item.capture_id || item.supplemental_capture_id;
        const artifactSupplement = item.case_id
          ? supplementalByArtifactAndCase.get(`${sourcePath}::${item.case_id}`)
          : undefined;
        const matchingSupplement = artifactSupplement &&
          artifactSupplement.capture.path === item.path &&
          artifactSupplement.capture.sha256 === item.sha256
          ? artifactSupplement.capture
          : undefined;
        const supplementalCapture = suppliedCaptureId
          ? supplementalCapturesById.get(suppliedCaptureId)
          : matchingSupplement;
        const captureId = suppliedCaptureId || supplementalCapture?.id;
        const baseCase = item.case_id ? casesById.get(item.case_id) : undefined;
        const matchingBaseCapture =
          baseCase?.capture_id === captureId &&
          baseCase.capture.sha256 === item.sha256
            ? baseCase.capture
            : undefined;
        return {
          ...(item.case_id ? { case_id: item.case_id } : {}),
          ...(captureId ? { capture_id: captureId } : {}),
          path: matchingBaseCapture?.path || item.path || supplementalCapture?.path,
          sha256: item.sha256,
        };
      });
      const caseIds = [...new Set([
        ...(Array.isArray(finding.affected_cases) ? finding.affected_cases : []),
        ...(Array.isArray(finding.case_ids) ? finding.case_ids : []),
        ...(Array.isArray(finding.reach) ? finding.reach : []),
        ...(Array.isArray(finding.comparison_case_ids) ? finding.comparison_case_ids : []),
        ...evidence.map((item) => item.case_id).filter(Boolean),
      ].filter((caseId) => casesById.has(caseId)))];
      if (!evidence.length) {
        for (const caseId of caseIds) {
          const supplemental = supplementalByArtifactAndCase.get(`${sourcePath}::${caseId}`);
          const caseRow = casesById.get(caseId);
          if (supplemental) {
            evidence.push({ case_id: caseId, capture_id: supplemental.capture.id, path: supplemental.capture.path, sha256: supplemental.capture.sha256 });
          } else if (caseRow) {
            evidence.push({ case_id: caseId, path: caseRow.capture.path, sha256: caseRow.capture.sha256 });
          }
        }
      }
      if (!finding.title || !finding.source || !finding.task_consequence || !finding.disposition || !finding.severity || evidence.length === 0) {
        fail(`${sourcePath} ${sourceId} is missing a source-bound finding field or exact image evidence`);
      }
      assembledFindings.push({
        id: findingId,
        source_finding_id: sourceId,
        status: "open",
        title: finding.title,
        severity: finding.severity,
        source: finding.source,
        reach: finding.reach,
        task_consequence: finding.task_consequence,
        disposition: finding.disposition,
        evidence,
      });
      for (const caseId of caseIds) {
        const ids = findingIdsByCase.get(caseId) || [];
        ids.push(findingId);
        findingIdsByCase.set(caseId, ids);
      }
    }
  }
  for (const [caseId, ids] of findingIdsByCase) {
    const row = casesById.get(caseId);
    row.finding_ids = [...new Set(ids)];
    row.status = "finding";
  }

  for (const [caseId, findingIds] of Object.entries(config.case_finding_ids || {})) {
    const row = casesById.get(caseId);
    if (!row) fail(`finding assignment references a case outside the assembled slice: ${caseId}`);
    row.finding_ids = [...new Set(findingIds)];
    if (row.finding_ids.length) row.status = "finding";
  }

  const orderedCases = expectedCaseIds.map((caseId) => {
    const row = casesById.get(caseId);
    if (!row) fail(`missing expected capture/review row: ${caseId}`);
    return row;
  });
  const output = {
    schema_version: 1,
    batch: config.batch,
    ...(config.artifact_links ? { artifact_links: config.artifact_links } : {}),
    catalog_revision: assignments.catalog_revision,
    catalog_sha256: assignments.catalog_sha256,
    task: config.task,
    ...(config.partial_attempts?.length ? { partial_attempts: config.partial_attempts } : {}),
    coverage: {
      expected_case_count: expectedCaseIds.length,
      reviewed_case_count: orderedCases.length,
      expected_transition_count: batch.transition_ids.length,
      claim_limits: config.claim_limits,
    },
    runs: runRecords,
    independent_review_outputs: artifacts,
    independent_review_summary: config.independent_review_summary,
    cases: orderedCases,
    transitions: config.transitions,
    findings: [...assembledFindings, ...(config.findings || [])],
    ...(config.supplemental_evidence
      ? { supplemental_evidence: config.supplemental_evidence }
      : supplementalRecords.length
        ? {
            supplemental_evidence: {
              expected_capture_count: supplementalRecords.length,
            captured_image_count: supplementalCaptureIds.length,
              purpose: config.supplemental_purpose || "Source-bound scrolled/disclosed regions add content visibility to exact base cases; they do not create duplicate case judgments.",
              reviewer_artifacts: supplementalArtifacts,
              records: supplementalRecords,
            capture_dispositions: supplementalCaptureDispositions,
            coverage_gaps: supplementalCoverageGaps,
            },
          }
        : {}),
  };
  const outputPath = path.resolve(ROOT, config.output);
  writeFileSync(outputPath, `${JSON.stringify(output, null, 2)}\n`, { flag: "w" });
  process.stdout.write(`${JSON.stringify({ output: path.relative(ROOT, outputPath), cases: orderedCases.length, reviewers: artifacts.length, supplemental_reviews: supplementalRecords.length, findings: assembledFindings.length, runs: runRecords.length })}\n`);
}

const configPath = process.argv[2];
if (!configPath) fail("usage: node scripts/dev/join_admin_review_2571_batch.mjs <phase-local-join-config.json>");
main(configPath);
