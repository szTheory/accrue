#!/usr/bin/env node

import crypto from "node:crypto";
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SCRIPT_PATH = fileURLToPath(import.meta.url);
const REPO_ROOT = path.resolve(path.dirname(SCRIPT_PATH), "../..");
const SCRIPT_REPO_PATH = "scripts/dev/phase25712-storybook-preflight.mjs";
const CATALOG_PATH = ".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json";
const DISPOSITIONS_PATH = ".planning/phases/257.2-admin-shared-pattern-remediation/257.2-DISPOSITIONS.json";
const FOLLOWUPS_PATH = ".planning/phases/257.2-admin-shared-pattern-remediation/257.2-FOLLOWUPS.md";
const OWNER_FEEDBACK_NOTE_PATH = ".planning/notes/2026-11-13-admin-storybook-feedback.md";
const OWNER_FEEDBACK_EVIDENCE_DIR = ".planning/todos/evidence/2026-11-13-admin-storybook-feedback";
const CONNECT_REVIEW_PATH = ".planning/phases/257.9-connected-account-readiness-and-attention/257.9-UI-REVIEW.md";
const PHASE_12_DIR = ".planning/phases/257.12-phoenix-storybook-specimens-and-contract-documentation";
const SPECIMENS_JSON_PATH = `${PHASE_12_DIR}/257.12-SPECIMENS.json`;
const SPECIMENS_MD_PATH = `${PHASE_12_DIR}/257.12-SPECIMENS.md`;
const PHASE_1_DIR = ".planning/phases/257.1-admin-scenario-design-review-and-coverage";
const PHASE_12_PROPOSAL_ID = "257.12";
const PHASE_12_OWNER_FEEDBACK_REFS = [
  "2026-11-13-SF03",
  "2026-11-13-SF04",
  "2026-11-13-SF07",
  "2026-11-13-SF08",
  "2026-11-13-SF10",
];
const CONNECT_RECEIPT_PATH = `${PHASE_12_DIR}/evidence/connect-preview-0c5d24aa0bdd488dba9ff9616768b7f85d3f/receipt-0c5d24aa0bdd488dba9ff9616768b7f85d3f.json`;
const COMMERCIAL_RECEIPT_PATH = `${PHASE_12_DIR}/evidence/commercial-ff4516336da133aa8640e517171837530d5c/receipt-ff4516336da133aa8640e517171837530d5c.json`;
const PAYMENT_RECEIPT_PATH = `${PHASE_12_DIR}/evidence/payment-after-task2-5edd60c40301d06822aefcb0ff8393b7905c/receipt-5edd60c40301d06822aefcb0ff8393b7905c.json`;
const PAYMENT_TASK1_AFTER_DIR = `${PHASE_12_DIR}/evidence/payment-after-task1-ad7c1e2d540e837f33715305b1300c17cdf0`;
const PAYMENT_TASK2_AFTER_DIR = `${PHASE_12_DIR}/evidence/payment-after-task2-5edd60c40301d06822aefcb0ff8393b7905c`;
const PAYMENT_STATE_CAPTURE_FILES = {
  questioned_payment: { directory: PAYMENT_TASK1_AFTER_DIR, image: "questioned-payment.png", manifest: "manifest.json" },
  missing_evidence: { directory: PAYMENT_TASK2_AFTER_DIR, image: "missing_evidence.png", manifest: "manifest-missing_evidence.json" },
  zero_refundable: { directory: PAYMENT_TASK2_AFTER_DIR, image: "zero_refundable.png", manifest: "manifest-zero_refundable.json" },
  awaiting_step_up: { directory: PAYMENT_TASK2_AFTER_DIR, image: "awaiting_step_up.png", manifest: "manifest-awaiting_step_up.json" },
};
const COMMERCIAL_STATE_CAPTURE_FILES = {
  "screen.coupon.detail::default": [
    "commercial-light-complete-job-coupon-detail.png",
    "commercial-dark-complete-job-coupon-detail.png",
    "commercial-light-open-related-codes.png",
    "commercial-dark-open-related-codes.png",
  ],
  "screen.coupon.detail::read_unavailable": [
    "commercial-light-unavailable.png",
    "commercial-dark-unavailable.png",
  ],
};
const NON_RENDERING_SOURCE_HASH_PATHS = new Set([SCRIPT_REPO_PATH]);
const POST_CAPTURE_SOURCE_CHANGES = {
  [COMMERCIAL_RECEIPT_PATH]: {
    "accrue_admin/e2e/admin-commercial-route-phase25712.spec.js": {
      captured: "414860c6b2dd4352891317cc3abe2a4fe7546c1c4c3f1b5ee9eabc051356c70d",
      current: "e77df07a9c630bbaecc8115617ec34eba5d8377887368c32be8198db0178e6fd",
      reason: "Plan 03 added the Connect browser case to the test file; this does not change the captured Commercial rendering.",
    },
    "accrue_admin/assets/css/storybook_shell_nav.css": {
      captured: "cc9ddf981294a5fd43b542afcfc48734c9133ed5209771e533431d491ff44de6",
      current: "d68f431a07ffee11e4562a951f9ccb8f9fc574e1fd75f873004c3377822bb748",
      reason: "Plan 03 appended Connect-account-only link selectors; Commercial and Payment selectors are unchanged.",
    },
    "accrue_admin/priv/static/storybook.js": {
      captured: "fd05bd66211a3ca1b46e718c0e3bf6a7e7431f9edb6bfa922b8822c602bfbf0f",
      current: "d06d8eb34e43ae241eddcf06d2c43d3886b7eda3019597ebd57bfa50078c5743",
      reason: "Plan 03 rebuilt the bundle for the Connect-account-only preview rule; Commercial and Payment behavior is unchanged.",
    },
  },
  [PAYMENT_RECEIPT_PATH]: {
    "accrue_admin/e2e/admin-commercial-route-phase25712.spec.js": {
      captured: "228516062401c9bdec5f46d4bcc9486110f9fbbafeceb7b1e1fd8d7df078f830",
      current: "e77df07a9c630bbaecc8115617ec34eba5d8377887368c32be8198db0178e6fd",
      reason: "Plan 03 added the Connect browser case to the test file; this does not change the captured Payment rendering.",
    },
  },
};
const BACKEND_PATH = "accrue_admin/lib/accrue_admin/dev/storybook.ex";
const COMMERCIAL_PATH = "accrue_admin/lib/accrue_admin/dev/admin_catalog/commercial.ex";
const AREA_STORY_PATH = "storybook/areas/commercial.story.exs";
const PAGE_STORY_PATH = "storybook/pages/commercial.story.exs";
const FLOW_STORY_PATH = "storybook/flows/commercial.story.exs";
const STORYBOOK_HOOKS_PATH = "accrue_admin/assets/js/storybook_hooks.js";
const STORYBOOK_NAV_CSS_PATH = "accrue_admin/assets/css/storybook_shell_nav.css";
const THEME_CSS_PATH = "accrue_admin/assets/css/theme.css";
const STORYBOOK_BUNDLE_PATH = "accrue_admin/priv/static/storybook.js";
const ADMIN_CATALOG_STORY_PATH = "accrue_admin/storybook/_support/admin_catalog_story.ex";
const CONNECT_ACCOUNTS_LIVE_PATH = "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex";
const COUPONS_LIVE_PATH = "accrue_admin/lib/accrue_admin/live/coupons_live.ex";
const COUPON_LIVE_PATH = "accrue_admin/lib/accrue_admin/live/coupon_live.ex";
const COMMERCIAL_E2E_PATH = "accrue_admin/e2e/admin-commercial-route-phase25712.spec.js";
const EXPECTED_CONTENT_PATH = path.resolve(REPO_ROOT, "storybook");
const EFFECTIVE_LIGHT_SELECTOR = 'html.psb:not([class~="psb:dark"]) .psb-sandbox.accrue-admin .ax-shell[data-admin-profile="accrue"][data-theme="system"]';
const CANONICAL_SYSTEM_DARK_SELECTOR = '.psb-sandbox.accrue-admin .ax-shell[data-admin-profile="accrue"][data-theme="system"]';
const CONNECT_ACCOUNT_LINK_CLASS = "ax-connect-account-link";
const MOUNTED_CONNECT_ACCOUNT_LINK_SELECTORS = [
  `html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-grid .${CONNECT_ACCOUNT_LINK_CLASS}`,
  `html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-grid .${CONNECT_ACCOUNT_LINK_CLASS}:hover`,
  `html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-grid .${CONNECT_ACCOUNT_LINK_CLASS}:focus-visible`,
  `html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-card .${CONNECT_ACCOUNT_LINK_CLASS}`,
  `html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-card .${CONNECT_ACCOUNT_LINK_CLASS}:hover`,
  `html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-card .${CONNECT_ACCOUNT_LINK_CLASS}:focus-visible`,
];
const CONNECT_ACCOUNT_LINK_SELECTORS = [
  `.psb-sandbox.accrue-admin .ax-data-table-grid .${CONNECT_ACCOUNT_LINK_CLASS}`,
  `.psb-sandbox.accrue-admin .ax-data-table-grid .${CONNECT_ACCOUNT_LINK_CLASS}:hover`,
  `.psb-sandbox.accrue-admin .ax-data-table-grid .${CONNECT_ACCOUNT_LINK_CLASS}:focus-visible`,
  `.psb-sandbox.accrue-admin .ax-data-table-card .${CONNECT_ACCOUNT_LINK_CLASS}`,
  `.psb-sandbox.accrue-admin .ax-data-table-card .${CONNECT_ACCOUNT_LINK_CLASS}:hover`,
  `.psb-sandbox.accrue-admin .ax-data-table-card .${CONNECT_ACCOUNT_LINK_CLASS}:focus-visible`,
];

function sha256(buffer) {
  return crypto.createHash("sha256").update(buffer).digest("hex");
}

function isNormalizedRepoPath(value) {
  return typeof value === "string" && value.length > 0 &&
    !value.includes("\\") && !path.posix.isAbsolute(value) &&
    path.posix.normalize(value) === value &&
    value.split("/").every((part) => part !== ".." && part !== ".");
}

function isWithinDirectory(parent, candidate) {
  const relative = path.relative(parent, candidate);
  return relative === "" || (!path.isAbsolute(relative) && relative !== ".." && !relative.startsWith(`..${path.sep}`));
}

function resolveRepositoryPath(root, relativePath) {
  if (!isNormalizedRepoPath(relativePath)) throw new Error(`non-normalized repository path ${String(relativePath)}`);
  const realRoot = fs.realpathSync(root);
  const lexicalPath = path.resolve(realRoot, relativePath);
  if (!isWithinDirectory(realRoot, lexicalPath)) throw new Error(`path resolves outside repository root: ${relativePath}`);
  const realPath = fs.realpathSync(lexicalPath);
  if (!isWithinDirectory(realRoot, realPath)) throw new Error(`path resolves outside repository root through symlink: ${relativePath}`);
  return realPath;
}

function readRepositoryOrExplicitTestFile(root, filePath, encoding = null) {
  const absolutePath = path.resolve(filePath);
  const realRoot = fs.realpathSync(root);
  if (isWithinDirectory(realRoot, absolutePath)) {
    const relativePath = path.relative(realRoot, absolutePath).split(path.sep).join("/");
    return fs.readFileSync(resolveRepositoryPath(root, relativePath), encoding || undefined);
  }
  // The small source-audit self-test supplies two explicit temporary files outside the repo.
  return fs.readFileSync(filePath, encoding || undefined);
}

function repositoryRelativePath(root, filePath) {
  const realRoot = fs.realpathSync(root);
  const absolutePath = path.isAbsolute(filePath) ? fs.realpathSync(filePath) : path.resolve(realRoot, filePath);
  const relativePath = path.relative(realRoot, absolutePath).split(path.sep).join("/");
  if (!isNormalizedRepoPath(relativePath)) throw new Error(`non-normalized repository path ${String(filePath)}`);
  return relativePath;
}

function resolveRepositoryOutputPath(root, relativePath) {
  if (!isNormalizedRepoPath(relativePath)) throw new Error(`non-normalized repository output path ${String(relativePath)}`);
  const realRoot = fs.realpathSync(root);
  const lexicalPath = path.resolve(realRoot, relativePath);
  if (!isWithinDirectory(realRoot, lexicalPath)) throw new Error(`output path resolves outside repository root: ${relativePath}`);
  const realParent = fs.realpathSync(path.dirname(lexicalPath));
  if (!isWithinDirectory(realRoot, realParent)) throw new Error(`output parent resolves outside repository root through symlink: ${relativePath}`);
  if (realParent !== path.dirname(lexicalPath)) throw new Error(`output parent contains a symlink component: ${relativePath}`);
  try {
    const stat = fs.lstatSync(lexicalPath);
    if (stat.isSymbolicLink()) throw new Error(`output target is a symbolic link: ${relativePath}`);
    if (!stat.isFile()) throw new Error(`output target is not a regular file: ${relativePath}`);
  } catch (error) {
    if (error.code !== "ENOENT") throw error;
  }
  return path.join(realParent, path.basename(lexicalPath));
}

function writeRepositoryOutput(root, relativePath, contents) {
  const outputPath = resolveRepositoryOutputPath(root, relativePath);
  const flags = fs.constants.O_WRONLY | fs.constants.O_CREAT | fs.constants.O_TRUNC | (fs.constants.O_NOFOLLOW || 0);
  const descriptor = fs.openSync(outputPath, flags, 0o600);
  try {
    fs.writeFileSync(descriptor, contents);
  } finally {
    fs.closeSync(descriptor);
  }
}

function parseLiteralStrings(source, pattern) {
  return [...source.matchAll(pattern)].map((match) => match[1]);
}

function extractCssBlock(source, selector) {
  const selectorStart = source.indexOf(selector);
  if (selectorStart < 0) return null;
  const open = source.indexOf("{", selectorStart + selector.length);
  if (open < 0) return null;
  let depth = 0;
  for (let index = open; index < source.length; index += 1) {
    if (source[index] === "{") depth += 1;
    if (source[index] === "}" && --depth === 0) return source.slice(open + 1, index);
  }
  return null;
}

function cssDeclarations(block) {
  return new Map([...block.matchAll(/^\s*([\w-]+)\s*:\s*([^;{}]+);/gm)]
    .map((match) => [match[1], match[2].trim()]));
}

function selectorSpecificity(selector) {
  const withoutNotWrapper = selector.replace(/:not\(([^()]*)\)/g, "$1");
  return [
    (withoutNotWrapper.match(/#[\w-]+/g) || []).length,
    (withoutNotWrapper.match(/\.[\w-]+|\[[^\]]+\]|:(?!:)[\w-]+/g) || []).length,
    (withoutNotWrapper.match(/(?:^|\s|>)(?:[a-z][\w-]*)/gi) || []).length,
  ];
}

function specificityIsGreater(left, right) {
  for (let index = 0; index < left.length; index += 1) {
    if (left[index] !== right[index]) return left[index] > right[index];
  }
  return false;
}

function previewAssetErrors({ hooks, css, bundle, theme, connectLive }) {
  const errors = [];
  const expect = (condition, assetPath, binding) => {
    if (!condition) errors.push(`${assetPath}: missing ${binding}`);
  };
  const nonceAssignment = hooks.indexOf("shellNavStyle.nonce = document.currentScript?.nonce");
  const appendStyle = hooks.indexOf("document.head.appendChild(shellNavStyle)");
  const containerRules = css.match(/@container\s+ax-shell-host\s*\(max-width:\s*64rem\)\s*\{([\s\S]*)\}/)?.[1] || "";
  const systemDarkMediaStart = theme.lastIndexOf("@media (prefers-color-scheme: dark)");
  const canonicalSystemDark = systemDarkMediaStart < 0
    ? null
    : extractCssBlock(theme.slice(systemDarkMediaStart), CANONICAL_SYSTEM_DARK_SELECTOR);
  const expectedSystemDarkTokens = canonicalSystemDark
    ? new Map([...cssDeclarations(canonicalSystemDark)].filter(([token]) => token.startsWith("--")))
    : new Map();
  const effectiveLightBlock = extractCssBlock(css, EFFECTIVE_LIGHT_SELECTOR);
  const effectiveLightDeclarations = effectiveLightBlock ? cssDeclarations(effectiveLightBlock) : new Map();

  expect(/import\s*\{\s*initShellNav\s*\}\s*from\s*["']\.\/hooks\/accrue_shell_nav["']/.test(hooks), STORYBOOK_HOOKS_PATH, "initShellNav import");
  expect(/\binitShellNav\s*\(\s*\)/.test(hooks), STORYBOOK_HOOKS_PATH, "initShellNav invocation");
  expect(/import\s+shellNavStyles\s+from\s*["']\.\.\/css\/storybook_shell_nav\.css["']/.test(hooks), STORYBOOK_HOOKS_PATH, "preview CSS text import");
  expect(hooks.includes('shellNavStyle.id = "ax-storybook-shell-nav"'), STORYBOOK_HOOKS_PATH, "ax-storybook-shell-nav style marker");
  expect(hooks.includes("shellNavStyle.textContent = shellNavStyles"), STORYBOOK_HOOKS_PATH, "preview CSS text assignment");
  expect(nonceAssignment >= 0 && appendStyle > nonceAssignment, STORYBOOK_HOOKS_PATH, "current script nonce assignment before style append");

  expect(containerRules.includes("html.psb.ax-shell-nav-open .psb-sandbox.accrue-admin .ax-sidebar {"), STORYBOOK_NAV_CSS_PATH, "compact open drawer rule scoped to the Accrue preview");
  expect(containerRules.includes("html.psb.ax-shell-nav-open .psb-sandbox.accrue-admin .ax-sidebar-mobile-close {"), STORYBOOK_NAV_CSS_PATH, "compact close control rule scoped to the Accrue preview");

  expect(expectedSystemDarkTokens.size === 60, THEME_CSS_PATH, `canonical Accrue System-dark declaration block with 60 tokens (found ${expectedSystemDarkTokens.size})`);
  expect(EFFECTIVE_LIGHT_SELECTOR.includes(':not([class~="psb:dark"])'), STORYBOOK_NAV_CSS_PATH, "effective-Light selector excludes the Phoenix Storybook dark class");
  expect(specificityIsGreater(selectorSpecificity(EFFECTIVE_LIGHT_SELECTOR), selectorSpecificity(CANONICAL_SYSTEM_DARK_SELECTOR)), STORYBOOK_NAV_CSS_PATH, "effective-Light selector specificity above the canonical System-dark selector");
  expect(effectiveLightBlock !== null, STORYBOOK_NAV_CSS_PATH, `effective-Light System selector ${EFFECTIVE_LIGHT_SELECTOR}`);
  if (canonicalSystemDark) {
    for (const token of expectedSystemDarkTokens.keys()) {
      expect(effectiveLightDeclarations.get(token) === "inherit", STORYBOOK_NAV_CSS_PATH, `effective-Light token reset ${token} to inherit`);
    }
  }
  for (const token of effectiveLightDeclarations.keys()) {
    if (token.startsWith("--")) {
      if (!expectedSystemDarkTokens.has(token)) errors.push(`${STORYBOOK_NAV_CSS_PATH}: unexpected effective-Light token reset ${token}`);
    }
  }
  const lightMarkSelector = `${EFFECTIVE_LIGHT_SELECTOR} .ax-sidebar-logo-profile-light`;
  const darkMarkSelector = `${EFFECTIVE_LIGHT_SELECTOR} .ax-sidebar-logo-profile-dark`;
  const lightMarkBlock = extractCssBlock(css, lightMarkSelector);
  const darkMarkBlock = extractCssBlock(css, darkMarkSelector);
  expect(lightMarkBlock && cssDeclarations(lightMarkBlock).get("display") === "block", STORYBOOK_NAV_CSS_PATH, "effective-Light rule displays the light profile mark");
  expect(darkMarkBlock && cssDeclarations(darkMarkBlock).get("display") === "none", STORYBOOK_NAV_CSS_PATH, "effective-Light rule hides the dark profile mark");

  expect(bundle.includes("ax-storybook-shell-nav"), STORYBOOK_BUNDLE_PATH, "preview style marker");
  expect(bundle.includes("ax-shell-nav-open"), STORYBOOK_BUNDLE_PATH, "navigation open state");
  expect(bundle.includes("data-sidebar-toggle='true'"), STORYBOOK_BUNDLE_PATH, "native navigation toggle binding");
  expect(bundle.includes("ax-sidebar-mobile-close"), STORYBOOK_BUNDLE_PATH, "native drawer close control binding");
  expect(bundle.includes("psb-sandbox.accrue-admin"), STORYBOOK_BUNDLE_PATH, "preview-scoped drawer CSS");
  expect(bundle.includes("max-width: 64rem"), STORYBOOK_BUNDLE_PATH, "compact container threshold");
  expect(bundle.includes("psb:dark"), STORYBOOK_BUNDLE_PATH, "effective-Light selector dark-mode exclusion");
  expect(bundle.includes("--ax-base: inherit"), STORYBOOK_BUNDLE_PATH, "effective-Light inherited palette reset");
  expect(bundle.includes("color-scheme: light"), STORYBOOK_BUNDLE_PATH, "effective-Light color scheme");
  expect(bundle.includes("ax-sidebar-logo-profile-light") && bundle.includes("ax-sidebar-logo-profile-dark"), STORYBOOK_BUNDLE_PATH, "effective-Light mark visibility rules");

  expect(connectLive.includes(`class="ax-link ${CONNECT_ACCOUNT_LINK_CLASS}"`), CONNECT_ACCOUNTS_LIVE_PATH, `Connect primary destination opts into ${CONNECT_ACCOUNT_LINK_CLASS}`);
  expect(connectLive.includes("assign_new(assigns, :csp_nonce, fn -> nil end)"), CONNECT_ACCOUNTS_LIVE_PATH, "Storybook component render defaults the optional CSP nonce to nil");
  const mountedStyleMatch = connectLive.match(/<style\s+:if=\{@csp_nonce\}\s+nonce=\{@csp_nonce\}\s+id="ax-connect-account-link-styles">([\s\S]*?)<\/style>/);
  expect(mountedStyleMatch !== null, CONNECT_ACCOUNTS_LIVE_PATH, "nonce-authorized mounted Connect link style");
  const mountedCss = mountedStyleMatch?.[1] || "";
  const mountedSelectorStart = mountedCss.indexOf(MOUNTED_CONNECT_ACCOUNT_LINK_SELECTORS[0]);
  const mountedSelectorOpen = mountedSelectorStart < 0 ? -1 : mountedCss.indexOf("{", mountedSelectorStart);
  const mountedSelectorGroup = mountedSelectorOpen < 0 ? "" : mountedCss.slice(mountedSelectorStart, mountedSelectorOpen);
  const mountedRule = mountedSelectorOpen < 0 ? null : extractCssBlock(mountedCss.slice(mountedSelectorStart), MOUNTED_CONNECT_ACCOUNT_LINK_SELECTORS[0]);
  const mountedDeclarations = mountedRule ? cssDeclarations(mountedRule) : new Map();
  for (const selector of MOUNTED_CONNECT_ACCOUNT_LINK_SELECTORS) {
    expect(mountedSelectorGroup.split(",").map((part) => part.trim()).includes(selector), CONNECT_ACCOUNTS_LIVE_PATH, `mounted Connect selector ${selector}`);
  }
  expect(mountedDeclarations.get("text-decoration-line") === "underline", CONNECT_ACCOUNTS_LIVE_PATH, "mounted Connect resting and interaction underline");
  expect(mountedDeclarations.get("text-decoration-color") === "currentColor", CONNECT_ACCOUNTS_LIVE_PATH, "mounted Connect underline follows readable text color");
  expect(mountedDeclarations.get("text-underline-offset") === "0.15em", CONNECT_ACCOUNTS_LIVE_PATH, "mounted Connect underline offset");

  const connectSelectorStart = css.indexOf(CONNECT_ACCOUNT_LINK_SELECTORS[0]);
  const connectSelectorOpen = connectSelectorStart < 0 ? -1 : css.indexOf("{", connectSelectorStart);
  const connectSelectorGroup = connectSelectorOpen < 0 ? "" : css.slice(connectSelectorStart, connectSelectorOpen);
  const connectRule = connectSelectorOpen < 0 ? null : extractCssBlock(css.slice(connectSelectorStart), CONNECT_ACCOUNT_LINK_SELECTORS[0]);
  const connectDeclarations = connectRule ? cssDeclarations(connectRule) : new Map();
  const bundleContainsSelector = (selector) => bundle.includes(`${selector},`) ||
    bundle.includes(`${selector} {`) || bundle.includes(`${selector}{`);
  for (const selector of CONNECT_ACCOUNT_LINK_SELECTORS) {
    expect(connectSelectorGroup.split(",").map((part) => part.trim()).includes(selector), STORYBOOK_NAV_CSS_PATH, `Connect preview selector ${selector}`);
    expect(bundleContainsSelector(selector), STORYBOOK_BUNDLE_PATH, `Connect preview selector ${selector}`);
  }
  expect(connectDeclarations.get("text-decoration-line") === "underline", STORYBOOK_NAV_CSS_PATH, `Connect preview ${CONNECT_ACCOUNT_LINK_CLASS} resting and interaction underline`);
  expect(connectDeclarations.get("text-decoration-color") === "currentColor", STORYBOOK_NAV_CSS_PATH, `Connect preview ${CONNECT_ACCOUNT_LINK_CLASS} uses readable current text color`);
  expect(connectDeclarations.get("text-underline-offset") === "0.15em", STORYBOOK_NAV_CSS_PATH, `Connect preview ${CONNECT_ACCOUNT_LINK_CLASS} underline offset`);
  for (const declaration of ["text-decoration-line: underline;", "text-decoration-color: currentColor;", "text-underline-offset: 0.15em;"]) {
    expect(bundle.includes(declaration), STORYBOOK_BUNDLE_PATH, `Connect preview declaration ${declaration}`);
  }
  return errors;
}

function readJson(root, relativePath) {
  return JSON.parse(fs.readFileSync(resolveRepositoryPath(root, relativePath), "utf8"));
}

function digestJson(value) {
  return sha256(Buffer.from(JSON.stringify(value)));
}

function phase12ProposalFrom(root) {
  const followups = fs.readFileSync(resolveRepositoryPath(root, FOLLOWUPS_PATH), "utf8");
  const startMarker = "<!-- phase-257.2-followups-json:start -->";
  const endMarker = "<!-- phase-257.2-followups-json:end -->";
  const start = followups.indexOf(startMarker);
  const end = followups.indexOf(endMarker, start + startMarker.length);
  if (start < 0 || end < 0) throw new Error(`${FOLLOWUPS_PATH}: missing canonical JSON markers`);
  const manifest = JSON.parse(followups.slice(start + startMarker.length, end).trim());
  const proposal = manifest.proposals.find((row) => row.proposal_id === PHASE_12_PROPOSAL_ID);
  if (!proposal) throw new Error(`${FOLLOWUPS_PATH}: missing Phase ${PHASE_12_PROPOSAL_ID} proposal`);
  return { followups, manifest, proposal };
}

function findObjectsWithFeedbackRef(root, target) {
  const matches = [];
  const walk = (value) => {
    if (Array.isArray(value)) {
      value.forEach(walk);
    } else if (value && typeof value === "object") {
      if (value.feedback_ref === target) matches.push(value);
      Object.values(value).forEach(walk);
    }
  };
  walk(root);
  return matches;
}

function navigationRouteFor(entry) {
  const story = (entry.story_refs || []).find((ref) => /^storybook\/(areas|pages)\/[^/]+\.story\.exs$/.test(ref));
  if (!story) return null;
  const match = story.match(/^storybook\/(areas|pages)\/([^/]+)\.story\.exs$/);
  return match ? `/billing/dev/storybook/${match[1]}/${match[2]}` : null;
}

function evidenceFile(root, relativePath, role, expectedSha256 = null) {
  const bytes = fs.readFileSync(resolveRepositoryPath(root, relativePath));
  const actualSha256 = sha256(bytes);
  if (expectedSha256 && actualSha256 !== expectedSha256) {
    throw new Error(`evidence: SHA-256 mismatch for ${relativePath}: expected ${expectedSha256}, found ${actualSha256}`);
  }
  return { path: relativePath, sha256: actualSha256, role };
}

function evidenceDirectoryFiles(root, relativeDir, role) {
  const absoluteDir = resolveRepositoryPath(root, relativeDir);
  const files = [];
  const walk = (directory) => {
    for (const entry of fs.readdirSync(directory, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name))) {
      const absolute = path.join(directory, entry.name);
      if (entry.isDirectory()) walk(absolute);
      else if (entry.isFile()) files.push(path.relative(root, absolute).split(path.sep).join("/"));
    }
  };
  walk(absoluteDir);
  return files.map((relativePath) => evidenceFile(root, relativePath, role));
}

function paymentStateEvidencePaths(stateName) {
  const capture = PAYMENT_STATE_CAPTURE_FILES[stateName];
  return capture ? [
    `${capture.directory}/${capture.image}`,
    `${capture.directory}/${capture.manifest}`,
  ].sort() : null;
}

function commercialStateEvidencePaths(entryId, stateName) {
  const fileNames = COMMERCIAL_STATE_CAPTURE_FILES[`${entryId}::${stateName}`];
  return fileNames ? fileNames.map((fileName) => `${path.posix.dirname(COMMERCIAL_RECEIPT_PATH)}/${fileName}`).sort() : null;
}

const ENTRY_REVIEW = {
  "area.commercial": {
    states: ["catalog"],
    summary: "The fresh Commercial route opens the Area composition and returns to the workbench.",
    evidenceKeys: ["commercial_area"],
  },
  "screen.coupon.collection": {
    states: ["default"],
    summary: "The ordinary Annual discount row and selected collection return are source-bound in Light and Dark.",
    evidenceKeys: ["commercial_collection"],
  },
  "screen.coupon.detail": {
    states: ["default", "read_unavailable"],
    summary: "The ordinary coupon detail, unavailable result, and related-code disclosure are captured in Light and Dark.",
    evidenceKeys: ["commercial_detail"],
  },
  "screen.payment.detail": {
    states: ["questioned_payment", "missing_evidence", "zero_refundable", "awaiting_step_up"],
    summary: "Questioned payment, missing evidence, zero-refundable, and step-up stories retain truthful static content and workbench return.",
    evidenceKeys: ["payment_detail"],
  },
  "screen.connected-account.collection": {
    states: ["default"],
    summary: "The Phoenix Storybook collection shows the owner label and resting account link; mounted link return is separately measured.",
    evidenceKeys: ["connect_collection"],
  },
};

const ADDENDUM_DISPOSITIONS = {
  "2026-11-13-SF03": {
    status: "resolved_for_measured_route",
    summary: "The fresh Commercial Area route and workbench return are recorded; this does not claim adopter comprehension.",
    nextOwner: null,
    evidenceKeys: ["commercial_area"],
  },
  "2026-11-13-SF04": {
    status: "partially_closed_provider_references_only",
    summary: "Provider-facing IDs now use fictional provider-shaped values; local record/owner identity and payment hierarchy remain for Phase 257.13.",
    nextOwner: "Phase 257.13 — residual billing detail evidence and legibility",
    evidenceKeys: ["payment_detail"],
  },
  "2026-11-13-SF07": {
    status: "resolved_for_static_story_controls",
    summary: "Activity and Raw JSON use native static disclosures without implying unmounted LiveView events.",
    nextOwner: null,
    evidenceKeys: ["payment_detail"],
  },
  "2026-11-13-SF08": {
    status: "resolved_for_static_story_composition",
    summary: "Zero-refundable and step-up content no longer obscure the Storybook workbench or imply a submitted action.",
    nextOwner: null,
    evidenceKeys: ["payment_detail"],
  },
  "2026-11-13-SF10": {
    status: "partially_closed_provider_references_only",
    summary: "Provider-shaped fictional IDs are in place; fee/refund hierarchy and local identity remain for Phase 257.13.",
    nextOwner: "Phase 257.13 — residual billing detail evidence and legibility",
    evidenceKeys: ["payment_detail"],
  },
};

function findingDispositionFor(sourceFinding) {
  const title = sourceFinding.source_record?.title || "";
  const needsRenderableSpecimen = /registry|contract card|control specimen|requested states (?:appear as labels|are not visually distinct)|selected case name is documentation text|aggregate component registry/i.test(title);
  return {
    classification: needsRenderableSpecimen ? "missing_useful_story" : "source_backed_gap",
    status: "open_source_finding",
    claim: needsRenderableSpecimen
      ? "The linked registry or contract story documents taxonomy but does not render the assigned control or pattern; no visual or interaction equivalence is claimed."
      : "The assigned source/capture finding remains open; this crosswalk preserves its exact scope and does not claim the named state is visually resolved.",
    reopening_evidence: "Open the linked story route at the exact affected state and review the real outcome, error, disclosure, content anchor, or interaction named by the source record. Bind the result to current source hashes and keep viewport evidence separate from embedded-host evidence.",
  };
}

function proposalFindingIdError(proposalIdsValue, assignedFindings) {
  const proposalIds = Array.isArray(proposalIdsValue) ? proposalIdsValue : [];
  const sourceIds = assignedFindings.map((row) => row.canonical_finding_id);
  const duplicates = (values) => values.filter((value, index) => values.indexOf(value) !== index);
  const duplicateProposalIds = [...new Set(duplicates(proposalIds))].sort();
  const duplicateSourceIds = [...new Set(duplicates(sourceIds))].sort();
  if (duplicateProposalIds.length) return `${FOLLOWUPS_PATH}: duplicate canonical finding IDs ${duplicateProposalIds.join(", ")}`;
  if (duplicateSourceIds.length) return `${DISPOSITIONS_PATH}: duplicate assigned canonical finding IDs ${duplicateSourceIds.join(", ")}`;
  const proposalSet = new Set(proposalIds);
  const sourceSet = new Set(sourceIds);
  const missing = [...sourceSet].filter((id) => !proposalSet.has(id)).sort();
  const unexpected = [...proposalSet].filter((id) => !sourceSet.has(id)).sort();
  if (!Array.isArray(proposalIdsValue) || missing.length || unexpected.length || proposalIds.length !== sourceIds.length) {
    return `${FOLLOWUPS_PATH}: canonical finding ID set differs from assigned source records (missing: ${missing.join(", ") || "none"}; unexpected: ${unexpected.join(", ") || "none"})`;
  }
  return null;
}

function buildPhase12Ledger(root = REPO_ROOT) {
  const catalog = readJson(root, CATALOG_PATH);
  const dispositions = readJson(root, DISPOSITIONS_PATH);
  const { followups, manifest, proposal } = phase12ProposalFrom(root);
  const assignedFindings = dispositions.source_findings.filter((row) => row.followup_proposal_id === PHASE_12_PROPOSAL_ID);
  const allCatalogEntries = new Map(catalog.entries.map((entry) => [entry.id, entry]));
  const areaScreens = catalog.entries.filter((entry) => entry.tier === "Area" || entry.tier === "Screen");
  const commercialReceipt = readJson(root, COMMERCIAL_RECEIPT_PATH);
  const paymentReceipt = readJson(root, PAYMENT_RECEIPT_PATH);
  const connectReceipt = readJson(root, CONNECT_RECEIPT_PATH);
  const commercialReceiptRef = evidenceFile(root, COMMERCIAL_RECEIPT_PATH, "source-bound Commercial browser receipt");
  const paymentReceiptRef = evidenceFile(root, PAYMENT_RECEIPT_PATH, "source-bound payment browser receipt");
  const connectReceiptRef = evidenceFile(root, CONNECT_RECEIPT_PATH, "source-bound Connect browser receipt");
  const commercialImageRefs = Object.values(commercialReceipt.images || {}).flatMap((theme) => Object.entries(theme)
    .map(([name, image]) => evidenceFile(root, image.path, `Commercial ${name} capture`, image.sha256)));
  const connectImageRefs = Object.entries(connectReceipt.images || {}).map(([name, image]) => {
    const imagePath = `${path.posix.dirname(CONNECT_RECEIPT_PATH)}/${image.path}`;
    return evidenceFile(root, imagePath, `Connect ${name} matched capture`, image.sha256);
  });
  const paymentEvidenceDirs = [
    `${PHASE_12_DIR}/evidence/payment-before-task1-3b13ea74df785387396a205f8eace15c9c49`,
    `${PHASE_12_DIR}/evidence/payment-after-task1-ad7c1e2d540e837f33715305b1300c17cdf0`,
    `${PHASE_12_DIR}/evidence/payment-before-task2-3aa0fb5dc28e640eddf5a40a86bd6b66aea0`,
    `${PHASE_12_DIR}/evidence/payment-after-task2-5edd60c40301d06822aefcb0ff8393b7905c`,
  ];
  const paymentImageRefs = paymentEvidenceDirs.flatMap((dir) => evidenceDirectoryFiles(root, dir, "payment route capture/manifest"));
  const evidenceByKey = {
    commercial_area: [commercialReceiptRef, ...commercialImageRefs.filter((row) => row.role.includes("complete_job"))],
    commercial_collection: [commercialReceiptRef, ...commercialImageRefs.filter((row) => row.role.includes("coupon_result_row"))],
    commercial_detail: [commercialReceiptRef, ...commercialImageRefs.filter((row) => ["coupon_detail", "unavailable", "disclosure"].some((name) => row.role.includes(name)))],
    payment_detail: [paymentReceiptRef, ...paymentImageRefs],
    connect_collection: [connectReceiptRef, ...connectImageRefs.filter((row) => row.role.includes("preview_rule_enabled"))],
  };
  const referencedLedgerNames = [...new Set(assignedFindings.map((row) => row.source_ledger_path))].sort();
  const canonicalSourceLedgers = referencedLedgerNames.map((name) => {
    const relativePath = `${PHASE_1_DIR}/${name}`;
    return evidenceFile(root, relativePath, "canonical Phase 257.1 finding source ledger");
  });
  const catalogSha256 = sha256(fs.readFileSync(resolveRepositoryPath(root, CATALOG_PATH)));
  const findingsDigest = digestJson(assignedFindings);
  const proposalDigest = digestJson(proposal);
  const proposalFindingIds = Array.isArray(proposal.canonical_finding_ids) ? [...proposal.canonical_finding_ids] : [];
  const findingIdError = proposalFindingIdError(proposalFindingIds, assignedFindings);
  if (findingIdError) throw new Error(findingIdError);
  const uniqueAffectedCaseIds = [...new Set(assignedFindings.flatMap((row) => row.affected_case_ids))].sort();

  const inventory = areaScreens.map((entry) => {
    const configuredReview = ENTRY_REVIEW[entry.id] || null;
    const observedNames = new Set(configuredReview?.states || []);
    const exactStates = new Set((entry.state_matrix || []).map((state) => state.name));
    for (const stateName of observedNames) {
      if (!exactStates.has(stateName)) throw new Error(`${entry.id}: review configuration names unknown canonical state ${stateName}`);
    }
    const evidenceRefs = [...new Map((configuredReview?.evidenceKeys || [])
      .flatMap((key) => evidenceByKey[key] || []).map((ref) => [ref.path, ref])).values()];
    const route = navigationRouteFor(entry);
    if (!route) throw new Error(`${entry.id}: cannot derive a Phoenix Storybook navigation route from story_refs`);
    const stateDispositions = (entry.state_matrix || []).map((state) => {
      const stateId = `${entry.id}::${state.name}`;
      const isObserved = state.applicable && observedNames.has(state.name);
      const matchingCases = assignedFindings.flatMap((finding) => finding.affected_case_ids
        .filter((caseId) => caseId.includes(`::${entry.id}::${state.name}::`)));
      const stateEvidencePaths = entry.id === "screen.payment.detail" && isObserved
        ? paymentStateEvidencePaths(state.name)
        : entry.id === "screen.coupon.detail" && isObserved
          ? commercialStateEvidencePaths(entry.id, state.name)
        : null;
      if (["screen.payment.detail", "screen.coupon.detail"].includes(entry.id) && isObserved && !stateEvidencePaths) {
        throw new Error(`${entry.id}::${state.name}: no exact state capture mapping is defined`);
      }
      const stateEvidenceRefs = stateEvidencePaths
        ? evidenceRefs.filter((ref) => stateEvidencePaths.includes(ref.path))
        : evidenceRefs;
      return {
        state_id: stateId,
        status: !state.applicable ? "not_applicable" : isObserved ? "source_bound_evidence" : "unassessed",
        canonical_case_ids: [...new Set(matchingCases)].sort(),
        evidence_refs: isObserved ? stateEvidenceRefs.map((ref) => ref.path) : [],
        reason: !state.applicable
          ? state.reason
          : isObserved
            ? configuredReview.summary
            : "No Phase 257.12 source-bound rendered evidence is recorded for this exact applicable state; the story binding alone does not establish visibility or behavior.",
        reopening_evidence: state.applicable && !isObserved
          ? `Use ${route} and ${state.story} to capture the exact ${state.name} outcome/error/disclosure, bind the active production source, and record the viewport/theme or embedded-host width.`
          : null,
      };
    });
    const hasStory = Array.isArray(entry.story_refs) && entry.story_refs.length > 0;
    const disposition = observedNames.size > 0 ? "useful_story" : hasStory ? "source_backed_gap" : "missing_useful_story";
    const unassessed = stateDispositions.filter((row) => row.status === "unassessed").map((row) => row.state_id);
    return {
      id: entry.id,
      tier: entry.tier,
      canonical_entry: entry,
      navigation_route: route,
      disposition,
      assessment_summary: configuredReview?.summary || "The catalog binds a production renderer and Storybook source, but no current Phase 257.12 rendered evidence is attached to this entry.",
      current_evidence_refs: evidenceRefs,
      state_dispositions: stateDispositions,
      unassessed_state_ids: unassessed,
      claim_limit: "A source/story binding is not visual equivalence. Only the exact states with linked source-bound receipts are treated as rendered; other applicable states remain unassessed.",
    };
  });

  const canonicalFindings = assignedFindings.map((finding) => {
    const affectedCatalogIds = [...new Set(finding.affected_case_ids.map((caseId) => caseId.split("::")[1]).filter(Boolean))].sort();
    const affectedEntries = affectedCatalogIds.map((id) => {
      const entry = allCatalogEntries.get(id);
      if (!entry) throw new Error(`${finding.canonical_finding_id}: affected canonical entry ${id} is missing from ${CATALOG_PATH}`);
      return {
        id: entry.id,
        tier: entry.tier,
        job: entry.job,
        production_renderer: entry.production_renderer,
        source_refs: entry.source_refs || [],
        story_refs: entry.story_refs || [],
      };
    });
    const sourceLedger = canonicalSourceLedgers.find((row) => row.path.endsWith(`/${finding.source_ledger_path}`));
    return {
      canonical_finding_id: finding.canonical_finding_id,
      batch: finding.batch,
      source_finding_id: finding.source_finding_id,
      source_ledger: sourceLedger,
      source_record_pointer: finding.source_record_pointer,
      source_record: {
        id: finding.source_record.id,
        severity: finding.source_record.severity,
        status: finding.source_record.status,
        title: finding.source_record.title,
        task_consequence: finding.source_record.task_consequence,
        source: finding.source_record.source,
        disposition: finding.source_record.disposition,
      },
      followup_proposal_id: finding.followup_proposal_id,
      terminal_status: finding.terminal_status,
      decision_status: finding.decision_status,
      rationale: finding.rationale,
      affected_case_ids: [...finding.affected_case_ids],
      selected_case_overlap: [...finding.selected_case_overlap],
      residual_case_ids: [...finding.residual_case_ids],
      affected_catalog_entries: affectedEntries,
      disposition: findingDispositionFor(finding),
    };
  });

  const assignedFeedbackRefs = dispositions.owner_feedback_addenda_refs
    .filter((row) => row.assigned_phase_ids?.includes(PHASE_12_PROPOSAL_ID))
    .map((assignment) => {
      const source = findObjectsWithFeedbackRef(manifest, assignment.feedback_ref)[0];
      const disposition = ADDENDUM_DISPOSITIONS[assignment.feedback_ref];
      if (!source || !disposition) throw new Error(`${assignment.feedback_ref}: missing source addendum or disposition`);
      const matchingCases = (proposal.documentation_case_ids || []).filter((caseId) => {
        const parts = caseId.split("::");
        return source.catalog_entries.includes(parts[1]) && source.states.includes(parts[2]);
      });
      const originalEvidence = (source.evidence_refs || []).map((evidence) => evidenceFile(
        root,
        `${OWNER_FEEDBACK_EVIDENCE_DIR}/${evidence.file}`,
        `owner evidence ${assignment.feedback_ref}`,
        evidence.sha256,
      ));
      const currentEvidence = disposition.evidenceKeys.flatMap((key) => evidenceByKey[key] || []);
      return {
        feedback_ref: assignment.feedback_ref,
        source_path: FOLLOWUPS_PATH,
        assigned_phase_ids: assignment.assigned_phase_ids,
        catalog_entry_ids: source.catalog_entries,
        state_ids: source.catalog_entries.flatMap((entryId) => source.states.map((stateName) => `${entryId}::${stateName}`)),
        scenario_routes: source.scenario_routes,
        source_paths: source.source_paths,
        observation: source.observation,
        owner_consequence: source.owner_consequence,
        uncertainty: source.uncertainty,
        canonical_documentation_case_ids: matchingCases,
        evidence_refs: [...originalEvidence, ...currentEvidence],
        current_disposition: disposition,
      };
    });

  const connectReviewText = fs.readFileSync(resolveRepositoryPath(root, CONNECT_REVIEW_PATH), "utf8");
  const connectReviewSections = ["F-257.9-01", "F-257.9-02"].map((findingId) => {
    const marker = `### ${findingId}`;
    const start = connectReviewText.indexOf(marker);
    const end = connectReviewText.indexOf("\n### ", start + marker.length);
    if (start < 0) throw new Error(`${CONNECT_REVIEW_PATH}: missing ${findingId}`);
    return { findingId, text: connectReviewText.slice(start, end < 0 ? connectReviewText.length : end) };
  });
  const connectCaseIds = [...new Set([...connectReviewText.matchAll(/`(257\.9\.connect_accounts\.[^`]+)`/g)].map((match) => match[1]))].sort();
  const connectSectionText = connectReviewSections.map((row) => row.text).join("\n");
  const connectBeforeImages = [...new Set([...connectSectionText.matchAll(/\]\((evidence\/[^)]+\.png)\)/g)].map((match) => match[1]))]
    .map((relativePath) => evidenceFile(root, `.planning/phases/257.9-connected-account-readiness-and-attention/${relativePath}`, "Phase 257.9 Connect baseline capture"));
  const connectReviews = connectReviewSections.map(({ findingId, text }) => {
    const title = text.split("\n")[0].replace(/^###\s+/, "");
    const ownerIdentity = findingId === "F-257.9-01";
    return {
      finding_id: findingId,
      source_path: CONNECT_REVIEW_PATH,
      title,
      affected_case_ids: connectCaseIds,
      source_paths: ownerIdentity
        ? ["accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex", "accrue_admin/storybook/_support/admin_catalog_connected_accounts_scenarios.ex"]
        : ["accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex", "accrue_admin/assets/css/app.css", "accrue_admin/assets/css/storybook_shell_nav.css"],
      current_disposition: {
        status: "closed_for_measured_scope",
        claim: ownerIdentity
          ? "The Storybook row presents Harbor Market while preserving the fixture key; mounted global scope keeps the honest fallback."
          : "The account destination is underlined at rest in mounted Connect and Phoenix Storybook; hover/focus and mounted detail return are covered.",
        evidence_refs: [connectReceiptRef, ...connectImageRefs, ...connectBeforeImages],
        limits: [
          "The synthetic Storybook organization was not opened as a mounted organization route; AuthHook scope rejection remains intact.",
          "The receipt confirms focus-visible state but has no focused-state screenshot or outline measurement.",
          "Four other Connect visual states remain unassessed: initial query error, unknown snapshot, local deauthorization, and summary read failure.",
        ],
      },
    };
  });

  const ownerFeedbackAssignments = dispositions.owner_feedback_addenda_refs
    .filter((row) => PHASE_12_OWNER_FEEDBACK_REFS.includes(row.feedback_ref));
  const expectedOwnerRefs = [...PHASE_12_OWNER_FEEDBACK_REFS].sort();
  const actualOwnerRefs = assignedFeedbackRefs.map((row) => row.feedback_ref).sort();
  if (JSON.stringify(actualOwnerRefs) !== JSON.stringify(expectedOwnerRefs)) {
    throw new Error(`owner addenda set differs: expected ${expectedOwnerRefs.join(", ")}, found ${actualOwnerRefs.join(", ")}`);
  }
  if (assignedFindings.length !== 41 || proposalFindingIds.length !== assignedFindings.length) {
    throw new Error(`assigned finding count differs: proposal ${proposalFindingIds.length}, source records ${assignedFindings.length}`);
  }
  if (uniqueAffectedCaseIds.length !== proposal.case_ids.length || proposal.case_ids.some((id) => !uniqueAffectedCaseIds.includes(id))) {
    throw new Error(`assigned case set differs: source union ${uniqueAffectedCaseIds.length}, proposal list ${proposal.case_ids.length}`);
  }

  return {
    schema_version: 1,
    artifact_kind: "phase-257.12-storybook-specimen-crosswalk",
    phase: PHASE_12_PROPOSAL_ID,
    claim_limits: {
      static_storybook: "Synthetic story data and local rendering do not establish live-provider outcomes, host authorization, persistence, operator comprehension, or adopter fit.",
      visual_coverage: "Only exact states with source-bound evidence references are marked rendered; catalog bindings, case IDs, and registry/contract cards do not prove a visible specimen.",
      embedded_vs_viewport: "An embedded Storybook width is not a product viewport; the two capture identities remain separate.",
      receipt_tool_provenance: "Receipt source maps are compared exactly; the recorder/checker script is retained as non-rendering tool provenance and is not used to invalidate a captured UI after checker-only edits.",
    },
    source_bindings: {
      catalog: { path: CATALOG_PATH, sha256: catalogSha256, entry_count: areaScreens.length },
      assigned_findings: { path: DISPOSITIONS_PATH, proposal_id: PHASE_12_PROPOSAL_ID, selected_records_sha256: findingsDigest, count: assignedFindings.length },
      followup_proposal: { path: FOLLOWUPS_PATH, proposal_id: PHASE_12_PROPOSAL_ID, proposal_sha256: proposalDigest, source_path: proposal.source_paths },
      owner_feedback_note: { path: OWNER_FEEDBACK_NOTE_PATH, sha256: sha256(fs.readFileSync(resolveRepositoryPath(root, OWNER_FEEDBACK_NOTE_PATH))) },
      connect_review: { path: CONNECT_REVIEW_PATH, sha256: sha256(fs.readFileSync(resolveRepositoryPath(root, CONNECT_REVIEW_PATH))) },
      canonical_source_ledgers: canonicalSourceLedgers,
      assigned_case_count: uniqueAffectedCaseIds.length,
      proposal_catalog_entry_ids: proposal.catalog_entries,
      proposal_case_ids: proposal.case_ids,
      proposal_documentation_case_count: proposal.documentation_case_count,
      source_findings_sha256: findingsDigest,
      followups_embedded_manifest_sha256: sha256(Buffer.from(followups.slice(followups.indexOf("<!-- phase-257.2-followups-json:start -->") + "<!-- phase-257.2-followups-json:start -->".length, followups.indexOf("<!-- phase-257.2-followups-json:end -->")).trim())),
      owner_addendum_assignments: ownerFeedbackAssignments,
    },
    inventory,
    assigned_findings: canonicalFindings,
    owner_feedback_addenda: assignedFeedbackRefs,
    connect_reviews: connectReviews,
    current_phase_evidence: [
      { receipt: COMMERCIAL_RECEIPT_PATH, route_evidence: commercialReceipt.route_evidence, source_sha256: commercialReceipt.source_sha256 },
      { receipt: PAYMENT_RECEIPT_PATH, scenario_routes: Object.values(paymentReceipt.scenarios || {}).map((row) => row.route), return: paymentReceipt.return, source_sha256: paymentReceipt.source_sha256 },
      { receipt: CONNECT_RECEIPT_PATH, routes: connectReceipt.routes, return: connectReceipt.return, source_sha256: connectReceipt.source_sha256 },
    ],
    generated_from: {
      catalog_revision: catalog.revision,
      catalog_sha256: catalogSha256,
      assigned_finding_set_sha256: findingsDigest,
      followup_proposal_sha256: proposalDigest,
    },
  };
}

function renderSpecimensMarkdown(ledger) {
  const phaseDir = PHASE_12_DIR;
  const relativeLink = (pathValue) => `\`${pathValue}\``;
  const entryRows = ledger.inventory.map((entry) => {
    const canonical = entry.canonical_entry;
    const applicableCount = entry.state_dispositions.filter((state) => state.status !== "not_applicable").length;
    const unassessed = entry.unassessed_state_ids.length ? entry.unassessed_state_ids.map((id) => `\`${id}\``).join(", ") : "None recorded";
    return `| \`${entry.id}\` | ${entry.tier} | ${canonical.audience} — ${canonical.job} | [Open story](${entry.navigation_route})<br>${relativeLink(canonical.story_refs[0])} | ${entry.disposition} | ${applicableCount} applicable; ${entry.state_dispositions.length - applicableCount} not applicable | ${unassessed} |`;
  }).join("\n");
  const findingRows = ledger.assigned_findings.map((finding) =>
    `| \`${finding.canonical_finding_id}\` | ${finding.source_record.title} | ${finding.disposition.classification} | ${finding.affected_case_ids.length} | ${relativeLink(`${PHASE_1_DIR}/${finding.source_ledger.path.split("/").pop()}#findings[${finding.source_record_pointer.index}]`)} |`,
  ).join("\n");
  const addendumRows = ledger.owner_feedback_addenda.map((row) =>
    `| \`${row.feedback_ref}\` | ${row.catalog_entry_ids.map((id) => `\`${id}\``).join(", ")} | ${row.state_ids.map((id) => `\`${id}\``).join(", ")} | ${row.current_disposition.status} | ${row.current_disposition.nextOwner || "No additional product work identified in this finding."} |`,
  ).join("\n");
  const connectRows = ledger.connect_reviews.map((row) =>
    `| \`${row.finding_id}\` | ${row.title.replace(`${row.finding_id} — `, "")} | ${row.affected_case_ids.map((id) => `\`${id}\``).join(", ")} | ${row.current_disposition.status} |`,
  ).join("\n");
  const usefulCount = ledger.inventory.filter((entry) => entry.disposition === "useful_story").length;
  const sourceGapCount = ledger.inventory.filter((entry) => entry.disposition === "source_backed_gap").length;
  const missingCount = ledger.inventory.filter((entry) => entry.disposition === "missing_useful_story").length;
  const missingStoryFindings = ledger.assigned_findings.filter((finding) => finding.disposition.classification === "missing_useful_story").length;
  const sourceGapFindings = ledger.assigned_findings.filter((finding) => finding.disposition.classification === "source_backed_gap").length;
  return `# Phase 257.12 Specimen Crosswalk

This index maps every canonical Area and Screen to its production renderer, audience/job, domain language, ownership context, Storybook source, exact state IDs, and current disposition. The JSON ledger carries the full source bindings, finding case IDs, evidence paths, and SHA-256 values.

**Source set:** 34 inventory entries (8 Areas, 26 Screens), 41 assigned findings, and ${ledger.source_bindings.assigned_case_count} unique affected case IDs. The 41 findings have ${missingStoryFindings} documentation-only / missing-useful-story records and ${sourceGapFindings} source-backed evidence gaps. For inventory entries the dispositions are ${usefulCount} useful story, ${sourceGapCount} source-backed gap, and ${missingCount} missing useful story.

**Preflight:** node scripts/dev/phase25712-storybook-preflight.mjs --ledger ${phaseDir}/257.12-SPECIMENS.json.

## Area and Screen inventory

| Entry | Tier | Audience and job | Phoenix Storybook route / source | Disposition | State coverage | Exact unassessed applicable states |
| --- | --- | --- | --- | --- | --- | --- |
${entryRows}

**Disposition meaning:** **useful_story** means a current source-bound Phoenix Storybook route and at least one exact rendered state are recorded; it does not imply full matrix coverage. **source_backed_gap** means the canonical production/story source exists but no Phase 257.12 rendered evidence is linked for this entry. **missing_useful_story** is reserved for an inventory identity with no usable story source. A state marked **not_applicable** retains the canonical catalog's exact reason; it is not counted as a missing state.

For each entry, the JSON preserves the canonical state_matrix rows exactly and adds one disposition per state. Where a state is unassessed, its row includes the exact state ID, story source, route, and reopening evidence. An empty capture slot is not a claim that a source state failed.

## Assigned canonical findings

These findings remain open in the source ledger. This phase makes their evidence limits and ownership inspectable; the crosswalk does not mark registry cards, contract cards, or clipped captures as visual closure. Every row's full affected case-ID array, source-ledger digest and pointer, related catalog entries, task consequence, and reopening test are in the JSON.

| Canonical finding ID | Source finding | Disposition | Affected cases | Canonical source record |
| --- | --- | --- | ---: | --- |
${findingRows}

The 955 unique affected cases are the exact union of the 41 source records and the approved Phase 257.12 follow-up manifest. The source records retain their original per-finding overlaps and residual lists. Activity-development cases distinguish desktop viewport from embedded 320/321 host width and preserve header-only, collapsed payload, overlay, audit-summary, dark-contrast, and disabled-explanation limits. Shared-control records explicitly say when a registry identifies only taxonomy; shared-pattern records distinguish contract documentation from an actual rendered pattern. Billing-records retains the narrow text/source-anchor case. None of those document-only findings is presented as a production-screen fix.

## November 13 owner addenda

| Ref | Entry | State | Current disposition | Remaining owner |
| --- | --- | --- | --- | --- |
${addendumRows}

The owner screenshots are source material, not automated acceptance. Original viewport/zoom uncertainty and evidence hashes remain linked in the JSON. Provider-facing fictional IDs do not replace local-record identity or payment hierarchy review. The Phase 257.13 handoff retains those residual payment/invoice questions.

## Connected-account review follow-up

| Finding | Source review | Exact affected cases | Current disposition |
| --- | --- | --- | --- |
${connectRows}

The measured Plan 03 route and four matched captures are linked in the JSON. Mounted global-scope detail navigation returned to its exact filtered URL. The synthetic Storybook organization was not opened as a mounted organization route, preserving the AuthHook guard. Focus-visible was measured but has no dedicated focus screenshot or outline metric. Four other Connect visual states remain explicitly unassessed.

## Evidence and claim limits

- [Commercial source-bound receipt](./${COMMERCIAL_RECEIPT_PATH.replace(`${phaseDir}/`, "")}) and [payment source-bound receipt](./${PAYMENT_RECEIPT_PATH.replace(`${phaseDir}/`, "")}) establish local Storybook scenarios only.
- [Connect source-bound receipt](./${CONNECT_RECEIPT_PATH.replace(`${phaseDir}/`, "")}) links the mounted/preview route identity, return path, source hashes, and four PNG hashes.
- [Canonical catalog](../257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json), [Phase 257.2 dispositions](../257.2-admin-shared-pattern-remediation/257.2-DISPOSITIONS.json), and [owner-approved follow-up manifest](../257.2-admin-shared-pattern-remediation/257.2-FOLLOWUPS.md) remain the source of truth for identity and assignment.
- Static examples do not prove live-provider outcomes, host authorization, persistence, or operator/adopter comprehension. Embedded previews are not product mobile viewports. Receipt source maps are retained exactly; the capture/checker script is non-rendering tool provenance and is excluded from source-byte invalidation after checker-only edits.
- Residual billing hierarchy and invoice/payment readability stay with Phase 257.13. Phase 258 remains outside this handoff.
`;
}

function assertMarkdownTableColumns(markdown, sectionHeading, expectedColumns) {
  const sectionStart = markdown.indexOf(sectionHeading);
  if (sectionStart < 0) throw new Error(`Markdown is missing section ${sectionHeading}`);
  const section = markdown.slice(sectionStart + sectionHeading.length).split(/\n## /, 1)[0];
  const tableLines = section.split("\n").filter((line) => line.startsWith("|") && !/^\|\s*[-| :]+\s*\|$/.test(line));
  if (tableLines.length < 2) throw new Error(`Markdown section ${sectionHeading} has no data table`);
  const counts = tableLines.map((line) => line.split("|").length - 2);
  if (counts.some((count) => count !== expectedColumns)) {
    throw new Error(`Markdown section ${sectionHeading} table columns differ: expected ${expectedColumns}, found ${counts.join(",")}`);
  }
}

function audit({ root = REPO_ROOT, catalogPath = path.join(root, CATALOG_PATH),
  areaStoryPath = path.join(root, AREA_STORY_PATH), pageStoryPath = path.join(root, PAGE_STORY_PATH),
  flowStoryPath = path.join(root, FLOW_STORY_PATH) } = {}) {
  const errors = [];
  const notes = [];
  const expectSource = (condition, assetPath, binding) => {
    if (!condition) errors.push(`${assetPath}: missing ${binding}`);
  };
  const read = (filePath, label) => {
    try {
      return readRepositoryOrExplicitTestFile(root, filePath, "utf8");
    } catch (error) {
      errors.push(`${label}: cannot read ${path.relative(root, filePath)} (${error.code || error.message})`);
      return "";
    }
  };

  let catalog;
  try {
    catalog = JSON.parse(readRepositoryOrExplicitTestFile(root, catalogPath, "utf8"));
  } catch (error) {
    errors.push(`catalog: cannot parse ${path.relative(root, catalogPath)} (${error.message})`);
    return { errors, notes, areaScreenCount: 0, distinctStoryCount: 0, catalogDigest: null };
  }

  const entries = Array.isArray(catalog.entries) ? catalog.entries : [];
  if (entries.length === 0) errors.push("catalog: entries must be a non-empty array");
  const ids = new Set();
  const catalogRoot = path.resolve(root, typeof catalog.source_root === "string" ? catalog.source_root : ".");
  const expectedContentRoot = path.resolve(root, "storybook");
  if (catalogRoot !== path.resolve(root)) {
    errors.push(`catalog: source_root resolves to ${path.relative(root, catalogRoot)} instead of the repository root`);
  }
  for (const entry of entries) {
    if (!entry || typeof entry.id !== "string") {
      errors.push("catalog: found an entry without a string ID");
      continue;
    }
    if (ids.has(entry.id)) errors.push(`catalog: duplicate entry ID ${entry.id}`);
    ids.add(entry.id);
  }

  const areaScreens = entries.filter((entry) => entry.tier === "Area" || entry.tier === "Screen");
  const storyRefs = new Set();
  for (const entry of areaScreens) {
    if (!Array.isArray(entry.story_refs) || entry.story_refs.length === 0) {
      errors.push(`${entry.id}: Area/Screen entry has no story_refs`);
    }
    if (new Set(entry.story_refs || []).size !== (entry.story_refs || []).length) {
      errors.push(`${entry.id}: duplicate story_refs`);
    }
    const sourceRefs = Array.isArray(entry.source_refs) ? entry.source_refs : [];
    if (sourceRefs.length === 0) errors.push(`${entry.id}: Area/Screen entry has no source_refs`);
    for (const source of sourceRefs) {
      const sourcePath = source?.path;
      if (!isNormalizedRepoPath(sourcePath)) {
        errors.push(`${entry.id}: non-normalized source path ${String(sourcePath)}`);
      } else {
        try { resolveRepositoryPath(root, sourcePath); } catch (error) {
          errors.push(`${entry.id}: ${error.code === "ENOENT" ? `missing source path ${sourcePath}` : error.message}`);
        }
      }
    }

    for (const ref of entry.story_refs || []) {
      if (!isNormalizedRepoPath(ref)) {
        errors.push(`${entry.id}: non-normalized story path ${String(ref)}`);
        continue;
      }
      if (!ref.startsWith("storybook/") || !ref.endsWith(".story.exs")) {
        errors.push(`${entry.id}: wrong-root story path ${ref}; expected a repository-root storybook/*.story.exs path`);
        continue;
      }
      let absolutePath;
      try { absolutePath = resolveRepositoryPath(root, ref); } catch (error) {
        errors.push(`${entry.id}: ${error.code === "ENOENT" ? `missing story path ${ref}` : error.message}`);
        storyRefs.add(ref);
        continue;
      }
      if (!isWithinDirectory(expectedContentRoot, absolutePath) || absolutePath === expectedContentRoot) {
        errors.push(`${entry.id}: story path resolves outside the configured content root: ${ref}`);
      }
      storyRefs.add(ref);
    }

    const stateNames = new Set();
    for (const state of entry.state_matrix || []) {
      if (typeof state.name !== "string" || state.name.length === 0) {
        errors.push(`${entry.id}: state row is missing a state name`);
        continue;
      }
      if (stateNames.has(state.name)) errors.push(`${entry.id}: duplicate state ID ${state.name}`);
      stateNames.add(state.name);
      if (!isNormalizedRepoPath(state.story)) {
        errors.push(`${entry.id}::${state.name}: non-normalized state story path ${String(state.story)}`);
      } else if (!entry.story_refs?.includes(state.story)) {
        errors.push(`${entry.id}::${state.name}: state story ${state.story} is not listed in story_refs`);
      } else {
        try { resolveRepositoryPath(root, state.story); } catch (error) {
          errors.push(`${entry.id}::${state.name}: ${error.code === "ENOENT" ? `missing state story path ${state.story}` : error.message}`);
        }
      }
      if (!state.source && state.applicable) {
        errors.push(`${entry.id}::${state.name}: applicable state needs a source path`);
      } else if (state.source && !isNormalizedRepoPath(state.source)) {
        errors.push(`${entry.id}::${state.name}: non-normalized state source path ${state.source}`);
      } else if (state.source) {
        try { resolveRepositoryPath(root, state.source); } catch (error) {
          errors.push(`${entry.id}::${state.name}: ${error.code === "ENOENT" ? `missing state source path ${state.source}` : error.message}`);
        }
      }
    }
  }

  const backend = read(path.join(root, BACKEND_PATH), "backend");
  const contentMatch = backend.match(/content_path\s*:\s*Path\.expand\("([^"]+)",\s*__DIR__\)/);
  if (!contentMatch) {
    errors.push(`backend: cannot find a literal Path.expand content_path in ${BACKEND_PATH}`);
  } else {
    const backendContentPath = path.resolve(root, path.dirname(BACKEND_PATH), contentMatch[1]);
    if (backendContentPath !== EXPECTED_CONTENT_PATH) {
      errors.push(`backend: content_path resolves to ${path.relative(root, backendContentPath)}; expected repository-root storybook`);
    }
  }

  const commercial = read(path.join(root, COMMERCIAL_PATH), "commercial catalog");
  const areaStory = read(areaStoryPath, "Commercial Area story");
  const pageStory = read(pageStoryPath, "Commercial Screen story");
  const flowStory = read(flowStoryPath, "Commercial Flow story");
  const hooks = read(path.join(root, STORYBOOK_HOOKS_PATH), STORYBOOK_HOOKS_PATH);
  const shellNavCss = read(path.join(root, STORYBOOK_NAV_CSS_PATH), STORYBOOK_NAV_CSS_PATH);
  const themeCss = read(path.join(root, THEME_CSS_PATH), THEME_CSS_PATH);
  const storybookBundle = read(path.join(root, STORYBOOK_BUNDLE_PATH), STORYBOOK_BUNDLE_PATH);
  const connectLive = read(path.join(root, CONNECT_ACCOUNTS_LIVE_PATH), CONNECT_ACCOUNTS_LIVE_PATH);
  const adminCatalogStory = read(path.join(root, ADMIN_CATALOG_STORY_PATH), ADMIN_CATALOG_STORY_PATH);
  const couponsLive = read(path.join(root, COUPONS_LIVE_PATH), COUPONS_LIVE_PATH);
  const couponLive = read(path.join(root, COUPON_LIVE_PATH), COUPON_LIVE_PATH);
  const commercialE2e = read(path.join(root, COMMERCIAL_E2E_PATH), COMMERCIAL_E2E_PATH);
  errors.push(...previewAssetErrors({ hooks, css: shellNavCss, bundle: storybookBundle, theme: themeCss, connectLive }));

  const couponCollectionAdapter = adminCatalogStory.match(/defp\s+render_screen\(\s*%\{\s*id:\s*"screen\.coupon\.collection"[\s\S]*?\n\s*end/);
  const couponDetailAdapter = adminCatalogStory.match(/defp\s+render_screen\(\s*%\{\s*id:\s*"screen\.coupon\.detail"[\s\S]*?\n\s*end/);
  expectSource(couponCollectionAdapter?.[0].includes("Map.put(:storybook_static_sample?, true)"), ADMIN_CATALOG_STORY_PATH, "coupon collection adapter marks its renderer as a static sample");
  expectSource(couponDetailAdapter?.[0].includes("Map.put(:storybook_static_sample?, true)"), ADMIN_CATALOG_STORY_PATH, "coupon detail adapter marks its renderer as a static sample");
  expectSource(adminCatalogStory.includes('data-storybook-static-sample') && adminCatalogStory.includes("Static sample · collection filters and unavailable-state Retry are omitted in this preview."), ADMIN_CATALOG_STORY_PATH, "visible static-sample note in full-page coupon stories");
  expectSource(couponsLive.includes('Map.put_new(:storybook_static_sample?, false)') && couponsLive.includes('<:filter_toolbar :if={!@storybook_static_sample?}>'), COUPONS_LIVE_PATH, "filter toolbar is omitted only when an explicit Storybook static-sample flag is set");
  expectSource(couponLive.includes('Map.put_new(assigns, :storybook_static_sample?, false)') && couponLive.includes('<button :if={!@storybook_static_sample?} type="button" phx-click="retry_read"'), COUPON_LIVE_PATH, "unavailable-state Retry is omitted only in an explicit Storybook static sample");
  expectSource(commercialE2e.includes("retry_rendered: false") && commercialE2e.includes("retry_rendered_label: null") && commercialE2e.includes("unavailable_retry_rendered: false"), COMMERCIAL_E2E_PATH, "receipt metadata agrees that static unavailable Retry is omitted");
  expectSource(!commercialE2e.includes('retry_rendered_label: "Retry"'), COMMERCIAL_E2E_PATH, "receipt does not claim that static Retry is rendered");

  const commercialEntries = entries.filter((entry) => entry.id === "area.commercial" || entry.parent_id === "area.commercial");
  const commercialIds = new Set(commercialEntries.map((entry) => entry.id));
  const expectedAreaScreenIds = new Set(commercialEntries.filter((entry) => entry.tier === "Area" || entry.tier === "Screen").map((entry) => entry.id));
  const moduleIds = new Set(parseLiteralStrings(commercial, /@(?:area_id|coupon_collection_id|coupon_detail_id|coupon_flow_id|promotion_code_collection_id|promotion_code_detail_id|promotion_code_flow_id)\s+"([^"]+)"/g));
  for (const id of commercialIds) {
    if (!moduleIds.has(id)) errors.push(`${id}: missing literal Commercial catalog binding in ${COMMERCIAL_PATH}`);
  }
  for (const id of moduleIds) {
    if (!commercialIds.has(id)) errors.push(`${id}: unknown Commercial catalog binding in ${COMMERCIAL_PATH}`);
  }

  const refsFor = (id) => entries.find((entry) => entry.id === id)?.story_refs || [];
  const expectedAreaRef = refsFor("area.commercial")[0];
  const expectedScreenRef = refsFor("screen.coupon.collection")[0];
  const expectedFlowRef = refsFor("flow.coupon-review")[0];
  for (const [label, expected, filePath, source] of [
    ["Area", expectedAreaRef, AREA_STORY_PATH, areaStory],
    ["Screen", expectedScreenRef, PAGE_STORY_PATH, pageStory],
    ["Flow", expectedFlowRef, FLOW_STORY_PATH, flowStory],
  ]) {
    if (!expected) errors.push(`Commercial ${label}: canonical catalog has no required story reference`);
    else if (label !== "Flow" && !storyRefs.has(expected)) errors.push(`Commercial ${label}: ${expected} is not in the canonical Area/Screen story set`);
    else if (!isNormalizedRepoPath(expected) || !expected.startsWith("storybook/") || (() => { try { resolveRepositoryPath(root, expected); return false; } catch { return true; } })()) {
      errors.push(`Commercial ${label}: invalid or missing canonical story path ${expected}`);
    }
    if (expected && !source.toLowerCase().includes(expected.split("/").at(-1).replace(".story.exs", "").toLowerCase())) {
      notes.push(`Commercial ${label}: expected module path marker is not present literally in ${filePath}`);
    }
  }

  const areaLinkedIds = new Set([
    ...parseLiteralStrings(areaStory, /defp\s+(?:screen|flow)_href\("([^"]+)"\)/g),
  ]);
  for (const entry of commercialEntries.filter((row) => row.tier === "Screen" || row.tier === "Flow")) {
    if (!areaLinkedIds.has(entry.id)) errors.push(`${entry.id}: missing Area link target in ${AREA_STORY_PATH}`);
  }
  for (const id of areaLinkedIds) {
    if (!commercialIds.has(id) || ![...commercialEntries].some((entry) => entry.id === id && (entry.tier === "Screen" || entry.tier === "Flow"))) {
      errors.push(`${id}: unknown Commercial Area link target in ${AREA_STORY_PATH}`);
    }
  }

  // The tuple parser is kept deliberately narrow: collect the two canonical values from the literal tab tuple.
  const tabTuples = [...pageStory.matchAll(/\{:([A-Za-z0-9_]+),\s*"([^"]+)",\s*"([^"]+)",\s*"([^"]+)"\}/g)]
    .map((match) => ({ tab: match[1], entryId: match[3], state: match[4] }));
  if (tabTuples.length === 0) errors.push(`${PAGE_STORY_PATH}: no literal Commercial @tabs bindings found`);
  const tabIds = new Set();
  const tabStates = new Set();
  for (const tuple of tabTuples) {
    if (tabIds.has(tuple.tab)) errors.push(`${tuple.tab}: duplicate Commercial tab ID in ${PAGE_STORY_PATH}`);
    tabIds.add(tuple.tab);
    const binding = `${tuple.entryId}::${tuple.state}`;
    if (tabStates.has(binding)) errors.push(`${binding}: duplicate Commercial tab binding in ${PAGE_STORY_PATH}`);
    tabStates.add(binding);
    const entry = entries.find((row) => row.id === tuple.entryId);
    if (!entry || entry.tier !== "Screen" || entry.parent_id !== "area.commercial") {
      errors.push(`${tuple.entryId}: unknown Commercial Screen binding in ${PAGE_STORY_PATH}`);
      continue;
    }
    const state = entry.state_matrix?.find((row) => row.name === tuple.state);
    if (!state || !state.applicable) errors.push(`${tuple.entryId}::${tuple.state}: Commercial tab is not an applicable canonical state`);
    if (entry.story_refs?.[0] !== expectedScreenRef) errors.push(`${tuple.entryId}: page story binding does not use ${expectedScreenRef}`);
  }
  for (const entry of commercialEntries.filter((row) => row.tier === "Screen")) {
    for (const state of entry.state_matrix || []) {
      if (state.applicable && !tabStates.has(`${entry.id}::${state.name}`)) {
        errors.push(`${entry.id}::${state.name}: applicable Commercial state has no page tab binding`);
      }
    }
  }
  const flowBindingIds = new Set(parseLiteralStrings(flowStory, /\["(flow\.[^"]+)"/g));
  const explicitFlowTargets = new Set(parseLiteralStrings(flowStory, /do:\s*"(flow\.[^"]+)"/g));
  for (const entry of commercialEntries.filter((row) => row.tier === "Flow")) {
    if (!flowBindingIds.has(entry.id) && !explicitFlowTargets.has(entry.id)) errors.push(`${entry.id}: missing Commercial Flow binding in ${FLOW_STORY_PATH}`);
  }
  for (const id of [...flowBindingIds, ...explicitFlowTargets]) {
    if (!commercialIds.has(id) || !commercialEntries.some((entry) => entry.id === id && entry.tier === "Flow")) {
      errors.push(`${id}: unknown Commercial Flow binding in ${FLOW_STORY_PATH}`);
    }
  }

  const catalogBytes = readRepositoryOrExplicitTestFile(root, catalogPath);
  return {
    errors,
    notes,
    areaScreenCount: areaScreens.length,
    distinctStoryCount: storyRefs.size,
    catalogDigest: sha256(catalogBytes),
    commercialCounts: {
      entries: commercialEntries.length,
      screenStates: commercialEntries.filter((entry) => entry.tier === "Screen")
        .flatMap((entry) => (entry.state_matrix || []).filter((state) => state.applicable)).length,
      tabs: tabTuples.length,
      flowTargets: flowBindingIds.size + explicitFlowTargets.size,
      areaScreenIds: expectedAreaScreenIds.size,
    },
  };
}

function auditPhase12Ledger({ root = REPO_ROOT, ledgerPath = path.join(root, SPECIMENS_JSON_PATH) } = {}) {
  const errors = [];
  const fail = (message) => errors.push(message);
  let ledger;
  try {
    const relativeLedgerPath = repositoryRelativePath(root, ledgerPath);
    ledger = JSON.parse(fs.readFileSync(resolveRepositoryPath(root, relativeLedgerPath), "utf8"));
  } catch (error) {
    return { errors: [`ledger: cannot parse ${path.relative(root, ledgerPath)} (${error.message})`] };
  }
  const catalog = readJson(root, CATALOG_PATH);
  const dispositions = readJson(root, DISPOSITIONS_PATH);
  const { followups, manifest, proposal } = phase12ProposalFrom(root);
  const catalogEntries = new Map(catalog.entries.map((entry) => [entry.id, entry]));
  const expectedInventory = catalog.entries.filter((entry) => entry.tier === "Area" || entry.tier === "Screen");
  const expectedFindingRows = dispositions.source_findings.filter((row) => row.followup_proposal_id === PHASE_12_PROPOSAL_ID);
  let sourceDerivedInventory = new Map();
  let sourceDerivedLedger = null;
  try {
    sourceDerivedLedger = buildPhase12Ledger(root);
    sourceDerivedInventory = new Map(sourceDerivedLedger.inventory.map((entry) => [entry.id, entry]));
    if (JSON.stringify(ledger.current_phase_evidence) !== JSON.stringify(sourceDerivedLedger.current_phase_evidence)) {
      fail("current-phase evidence: route/return/receipt metadata differs from the canonical receipt fields");
    }
  } catch (error) {
    fail(`source-derived ledger expectations: ${error.message}`);
  }
  const proposalIdError = proposalFindingIdError(proposal.canonical_finding_ids, expectedFindingRows);
  if (proposalIdError) fail(proposalIdError);
  const relativeFromRoot = (candidate, context) => {
    try {
      return resolveRepositoryPath(root, candidate);
    } catch (error) {
      fail(`${context}: ${error.message}`);
      return null;
    }
  };
  const verifyEvidence = (ref, context) => {
    const absolute = relativeFromRoot(ref?.path, context);
    if (!absolute) return;
    try {
      const actual = sha256(fs.readFileSync(absolute));
      if (actual !== ref.sha256) fail(`${context}: SHA-256 mismatch for ${ref.path}`);
    } catch (error) {
      fail(`${context}: missing evidence path ${ref.path} (${error.code || error.message})`);
    }
  };

  if (ledger.artifact_kind !== "phase-257.12-storybook-specimen-crosswalk") fail("ledger: wrong artifact_kind");
  if (!Array.isArray(ledger.inventory)) fail("ledger: inventory must be an array");
  const inventory = Array.isArray(ledger.inventory) ? ledger.inventory : [];
  const inventoryIds = inventory.map((entry) => entry?.id).filter((id) => typeof id === "string");
  if (new Set(inventoryIds).size !== inventoryIds.length) fail("ledger: duplicate inventory entry ID");
  const expectedInventoryIds = expectedInventory.map((entry) => entry.id).sort();
  const actualInventoryIds = [...inventoryIds].sort();
  for (const id of expectedInventoryIds) {
    if (!actualInventoryIds.includes(id)) fail(`inventory missing canonical entry ${id}`);
  }
  for (const id of actualInventoryIds) {
    if (!expectedInventoryIds.includes(id)) fail(`inventory contains unexpected Area/Screen entry ${id}`);
  }
  if (inventory.length !== 34 || expectedInventory.length !== 34) {
    fail(`inventory count mismatch: expected 34 canonical Area/Screen entries, found ${inventory.length} ledger / ${expectedInventory.length} catalog`);
  }

  const catalogBytes = fs.readFileSync(resolveRepositoryPath(root, CATALOG_PATH));
  if (ledger.source_bindings?.catalog?.sha256 !== sha256(catalogBytes)) fail(`${CATALOG_PATH}: catalog digest differs from ledger source binding`);
  if (ledger.source_bindings?.catalog?.entry_count !== expectedInventory.length) fail(`${CATALOG_PATH}: source binding entry count differs`);
  const ownerNoteSha = sha256(fs.readFileSync(resolveRepositoryPath(root, OWNER_FEEDBACK_NOTE_PATH)));
  if (ledger.source_bindings?.owner_feedback_note?.sha256 !== ownerNoteSha) fail(`${OWNER_FEEDBACK_NOTE_PATH}: source digest differs from ledger binding`);
  const startMarker = "<!-- phase-257.2-followups-json:start -->";
  const endMarker = "<!-- phase-257.2-followups-json:end -->";
  const followupStart = followups.indexOf(startMarker);
  const followupEnd = followups.indexOf(endMarker, followupStart + startMarker.length);
  const embeddedManifest = followups.slice(followupStart + startMarker.length, followupEnd).trim();
  if (ledger.source_bindings?.followups_embedded_manifest_sha256 !== sha256(Buffer.from(embeddedManifest))) {
    fail(`${FOLLOWUPS_PATH}: embedded owner-approved manifest digest differs`);
  }

  for (const entry of inventory) {
    const canonical = catalogEntries.get(entry.id);
    if (!canonical) continue;
    const sourceDerivedEntry = sourceDerivedInventory.get(entry.id);
    if (!sourceDerivedEntry || JSON.stringify(entry.current_evidence_refs) !== JSON.stringify(sourceDerivedEntry.current_evidence_refs)) {
      fail(`${entry.id}: current evidence refs differ from source-derived receipt/capture mapping`);
    }
    if (JSON.stringify(entry.canonical_entry) !== JSON.stringify(canonical)) {
      fail(`${entry.id}: canonical entry binding differs from ${CATALOG_PATH}`);
    }
    const route = navigationRouteFor(canonical);
    if (entry.navigation_route !== route) fail(`${entry.id}: navigation route differs from canonical story_refs`);
    if (!["useful_story", "missing_useful_story", "source_backed_gap"].includes(entry.disposition)) {
      fail(`${entry.id}: invalid inventory disposition ${String(entry.disposition)}`);
    }
    const canonicalStates = canonical.state_matrix || [];
    const stateRows = Array.isArray(entry.state_dispositions) ? entry.state_dispositions : [];
    const stateIds = stateRows.map((row) => row?.state_id).filter((id) => typeof id === "string");
    if (new Set(stateIds).size !== stateIds.length) fail(`${entry.id}: duplicate state disposition ID`);
    for (const state of canonicalStates) {
      const stateId = `${entry.id}::${state.name}`;
      const row = stateRows.find((candidate) => candidate?.state_id === stateId);
      if (!row) {
        fail(`${entry.id}: missing state disposition ${stateId}`);
        continue;
      }
      const configuredReview = ENTRY_REVIEW[entry.id] || null;
      const expectedStatus = !state.applicable
        ? "not_applicable"
        : configuredReview?.states?.includes(state.name)
          ? "source_bound_evidence"
          : "unassessed";
      if (row.status !== expectedStatus) {
        fail(`${entry.id}: state disposition ${stateId} status must be ${expectedStatus}, found ${String(row.status)}`);
      }
      const sourceDerivedState = sourceDerivedEntry?.state_dispositions.find((candidate) => candidate.state_id === stateId);
      if (sourceDerivedState && (row.status !== sourceDerivedState.status ||
          JSON.stringify(row.evidence_refs) !== JSON.stringify(sourceDerivedState.evidence_refs))) {
        fail(`${entry.id}: state disposition ${stateId} differs from the source-derived status/evidence set`);
      }
      if (state.applicable && !["source_bound_evidence", "unassessed"].includes(row.status)) {
        fail(`${entry.id}: invalid applicable-state status ${stateId}: ${String(row.status)}`);
      }
      if (!Array.isArray(row.canonical_case_ids) || !Array.isArray(row.evidence_refs)) {
        fail(`${entry.id}: state disposition ${stateId} needs case and evidence arrays`);
      }
      if (row.status !== "source_bound_evidence" && (row.evidence_refs || []).length > 0) {
        fail(`${entry.id}: non-rendered state ${stateId} must not carry evidence refs`);
      }
      if (row.status === "source_bound_evidence" && (!row.evidence_refs?.length || !row.reason)) {
        fail(`${entry.id}: rendered state ${stateId} needs evidence and a reason`);
      }
      if (row.status === "source_bound_evidence") {
        const entryEvidencePaths = new Set((entry.current_evidence_refs || []).map((ref) => ref.path));
        const stateSpecificPaths = entry.id === "screen.payment.detail"
          ? paymentStateEvidencePaths(state.name)
          : entry.id === "screen.coupon.detail" ? commercialStateEvidencePaths(entry.id, state.name) : null;
        const expectedEvidencePaths = stateSpecificPaths || [...entryEvidencePaths].sort();
        if (JSON.stringify([...(row.evidence_refs || [])].sort()) !== JSON.stringify(expectedEvidencePaths)) {
          fail(`${entry.id}: rendered state ${stateId} evidence set differs from its configured review evidence`);
        }
        for (const evidencePath of row.evidence_refs || []) {
          if (!entryEvidencePaths.has(evidencePath)) fail(`${entry.id}: rendered state ${stateId} references unattached evidence ${evidencePath}`);
        }
      }
      const expectedStateCases = [...new Set(expectedFindingRows.flatMap((finding) => finding.affected_case_ids
        .filter((caseId) => caseId.includes(`::${entry.id}::${state.name}::`))))].sort();
      if (JSON.stringify([...(row.canonical_case_ids || [])].sort()) !== JSON.stringify(expectedStateCases)) {
        fail(`${entry.id}: state case binding differs for ${stateId}`);
      }
      if (row.status === "unassessed" && (!row.reopening_evidence || !row.reason)) {
        fail(`${entry.id}: unassessed state ${stateId} needs a reason and reopening evidence`);
      }
    }
    for (const row of stateRows) {
      if (!canonicalStates.some((state) => `${entry.id}::${state.name}` === row.state_id)) {
        fail(`${entry.id}: unexpected state disposition ${String(row.state_id)}`);
      }
    }
    const expectedUnassessed = stateRows.filter((row) => row.status === "unassessed").map((row) => row.state_id).sort();
    if (JSON.stringify([...(entry.unassessed_state_ids || [])].sort()) !== JSON.stringify(expectedUnassessed)) {
      fail(`${entry.id}: unassessed state set differs from state dispositions`);
    }
    if (entry.disposition === "useful_story" && !stateRows.some((row) => row.status === "source_bound_evidence")) {
      fail(`${entry.id}: useful_story requires at least one source-bound rendered state`);
    }
    for (const ref of entry.current_evidence_refs || []) verifyEvidence(ref, `${entry.id}: evidence`);
  }

  const currentFindings = Array.isArray(ledger.assigned_findings) ? ledger.assigned_findings : [];
  const currentFindingIds = currentFindings.map((row) => row?.canonical_finding_id).filter((id) => typeof id === "string");
  if (new Set(currentFindingIds).size !== currentFindingIds.length) fail("findings: duplicate canonical finding ID");
  const expectedFindingIds = expectedFindingRows.map((row) => row.canonical_finding_id).sort();
  for (const id of expectedFindingIds) if (!currentFindingIds.includes(id)) fail(`findings: missing canonical finding ${id}`);
  for (const id of currentFindingIds) if (!expectedFindingIds.includes(id)) fail(`findings: unexpected canonical finding ${id}`);
  if (currentFindings.length !== expectedFindingRows.length) fail(`findings: expected ${expectedFindingRows.length} assigned records, found ${currentFindings.length}`);
  const sourceLedgersByPath = new Map((ledger.source_bindings?.canonical_source_ledgers || []).map((ref) => [ref.path, ref]));
  for (const canonical of expectedFindingRows) {
    const row = currentFindings.find((candidate) => candidate.canonical_finding_id === canonical.canonical_finding_id);
    if (!row) continue;
    const sourceDerivedFinding = sourceDerivedLedger?.assigned_findings.find((candidate) => candidate.canonical_finding_id === canonical.canonical_finding_id);
    if (!sourceDerivedFinding || JSON.stringify(row.disposition) !== JSON.stringify(sourceDerivedFinding.disposition)) {
      fail(`${canonical.canonical_finding_id}: disposition differs from source-derived finding record`);
    }
    const expectedPath = `${PHASE_1_DIR}/${canonical.source_ledger_path}`;
    const sourceLedger = sourceLedgersByPath.get(expectedPath);
    if (!sourceLedger) fail(`${canonical.canonical_finding_id}: missing canonical source-ledger binding ${expectedPath}`);
    else verifyEvidence(sourceLedger, `${canonical.canonical_finding_id}: canonical source ledger`);
    if (row.source_ledger?.path !== expectedPath || row.source_ledger?.sha256 !== canonical.source_ledger_sha256) {
      fail(`${canonical.canonical_finding_id}: source-ledger path or digest differs from assigned disposition`);
    }
    if (JSON.stringify(row.source_record_pointer) !== JSON.stringify(canonical.source_record_pointer)) {
      fail(`${canonical.canonical_finding_id}: canonical source record pointer differs`);
    }
    let sourceLedgerAbsolute = null;
    try {
      sourceLedgerAbsolute = resolveRepositoryPath(root, expectedPath);
    } catch (error) {
      fail(`${canonical.canonical_finding_id}: ${error.message}`);
    }
    if (sourceLedgerAbsolute) {
      try {
        const sourceLedgerJson = JSON.parse(fs.readFileSync(sourceLedgerAbsolute, "utf8"));
        const pointer = canonical.source_record_pointer;
        const sourceRecord = sourceLedgerJson[pointer.array]?.[pointer.index];
        if (sourceRecord?.[pointer.key] !== pointer.value) fail(`${canonical.canonical_finding_id}: source record pointer does not resolve to ${pointer.key}=${pointer.value}`);
      } catch (error) {
        fail(`${canonical.canonical_finding_id}: cannot read canonical source record (${error.code || error.message})`);
      }
    }
    const sourceSummary = {
      id: canonical.source_record.id,
      severity: canonical.source_record.severity,
      status: canonical.source_record.status,
      title: canonical.source_record.title,
      task_consequence: canonical.source_record.task_consequence,
      source: canonical.source_record.source,
      disposition: canonical.source_record.disposition,
    };
    if (JSON.stringify(row.source_record) !== JSON.stringify(sourceSummary)) fail(`${canonical.canonical_finding_id}: source finding summary differs from canonical record`);
    if (JSON.stringify(row.affected_case_ids) !== JSON.stringify(canonical.affected_case_ids)) fail(`${canonical.canonical_finding_id}: affected case-ID binding differs`);
    if (JSON.stringify(row.selected_case_overlap) !== JSON.stringify(canonical.selected_case_overlap)) fail(`${canonical.canonical_finding_id}: selected case overlap differs`);
    if (JSON.stringify(row.residual_case_ids) !== JSON.stringify(canonical.residual_case_ids)) fail(`${canonical.canonical_finding_id}: residual case-ID binding differs`);
    if (!["source_backed_gap", "missing_useful_story"].includes(row.disposition?.classification)) fail(`${canonical.canonical_finding_id}: invalid finding disposition`);
    if (canonical.source_record.status === "open" && row.disposition?.status !== "open_source_finding") fail(`${canonical.canonical_finding_id}: open source finding cannot be marked closed`);
    if (!row.disposition?.claim || !row.disposition?.reopening_evidence) fail(`${canonical.canonical_finding_id}: disposition needs an explicit limit and reopening evidence`);
    const expectedAffectedEntryIds = [...new Set(canonical.affected_case_ids.map((caseId) => caseId.split("::")[1]).filter(Boolean))].sort();
    const actualAffectedEntryIds = (row.affected_catalog_entries || []).map((entry) => entry.id).sort();
    if (JSON.stringify(actualAffectedEntryIds) !== JSON.stringify(expectedAffectedEntryIds)) fail(`${canonical.canonical_finding_id}: affected catalog-entry set differs from case IDs`);
    for (const related of row.affected_catalog_entries || []) {
      const current = catalogEntries.get(related.id);
      if (!current || related.production_renderer !== current.production_renderer || JSON.stringify(related.source_refs) !== JSON.stringify(current.source_refs)) {
        fail(`${canonical.canonical_finding_id}: production source binding differs for ${related.id}`);
      }
    }
  }
  const actualCaseIds = [...new Set(currentFindings.flatMap((row) => row.affected_case_ids || []))].sort();
  const expectedCaseIds = [...proposal.case_ids].sort();
  if (JSON.stringify(actualCaseIds) !== JSON.stringify(expectedCaseIds)) fail("findings: affected-case union differs from the approved Phase 257.12 case set");
  if (ledger.source_bindings?.assigned_case_count !== expectedCaseIds.length) fail("findings: assigned case count differs from approved manifest");
  if (ledger.source_bindings?.assigned_findings?.selected_records_sha256 !== digestJson(expectedFindingRows)) fail("findings: selected canonical records digest differs");
  if (ledger.source_bindings?.followup_proposal?.proposal_sha256 !== digestJson(proposal)) fail("followups: selected proposal digest differs");

  const currentPhaseEvidence = Array.isArray(ledger.current_phase_evidence) ? ledger.current_phase_evidence : [];
  const expectedReceiptPaths = [COMMERCIAL_RECEIPT_PATH, PAYMENT_RECEIPT_PATH, CONNECT_RECEIPT_PATH].sort();
  const actualReceiptPaths = currentPhaseEvidence.map((row) => row?.receipt).sort();
  if (JSON.stringify(actualReceiptPaths) !== JSON.stringify(expectedReceiptPaths)) {
    fail("current-phase evidence: receipt set differs from the three canonical source-bound receipts");
  }
  for (const phaseEvidence of currentPhaseEvidence) {
    const context = `${String(phaseEvidence.receipt)}: current-phase source receipt`;
    const receiptPath = relativeFromRoot(phaseEvidence.receipt, context);
    if (!receiptPath) continue;
    let receipt;
    try {
      receipt = JSON.parse(fs.readFileSync(receiptPath, "utf8"));
    } catch (error) {
      fail(`${context}: cannot parse receipt (${error.code || error.message})`);
      continue;
    }
    const receiptSources = receipt.source_sha256;
    const ledgerSources = phaseEvidence.source_sha256;
    const receiptSourceEntries = receiptSources && typeof receiptSources === "object" && !Array.isArray(receiptSources)
      ? Object.entries(receiptSources).sort(([left], [right]) => left.localeCompare(right)) : [];
    const ledgerSourceEntries = ledgerSources && typeof ledgerSources === "object" && !Array.isArray(ledgerSources)
      ? Object.entries(ledgerSources).sort(([left], [right]) => left.localeCompare(right)) : [];
    if (receiptSourceEntries.length === 0 || JSON.stringify(receiptSourceEntries) !== JSON.stringify(ledgerSourceEntries)) {
      fail(`${context}: embedded source hash map differs from ledger binding`);
      continue;
    }
    for (const [sourcePath, expectedSha] of Object.entries(receiptSources)) {
      const approvedPostCapture = POST_CAPTURE_SOURCE_CHANGES[phaseEvidence.receipt]?.[sourcePath];
      if (approvedPostCapture) {
        if (expectedSha !== approvedPostCapture.captured) {
          fail(`${context}: captured source hash for ${sourcePath} differs from the reviewed pre-Plan-03 baseline`);
        }
        try {
          const actualSha = sha256(fs.readFileSync(resolveRepositoryPath(root, sourcePath)));
          if (actualSha !== approvedPostCapture.current) {
            fail(`${context}: reviewed post-capture source hash differs for ${sourcePath}`);
          }
        } catch (error) {
          fail(`${context}: cannot hash reviewed post-capture source ${sourcePath} (${error.code || error.message})`);
        }
        continue;
      }
      if (NON_RENDERING_SOURCE_HASH_PATHS.has(sourcePath)) continue;
      const absolute = relativeFromRoot(sourcePath, `${context}: source`);
      if (!absolute) continue;
      try {
        const actualSha = sha256(fs.readFileSync(absolute));
        if (actualSha !== expectedSha) fail(`${context}: stale source hash for ${sourcePath}`);
      } catch (error) {
        fail(`${context}: cannot hash source ${sourcePath} (${error.code || error.message})`);
      }
    }
  }

  const expectedOwnerRefs = [...PHASE_12_OWNER_FEEDBACK_REFS].sort();
  const actualOwnerRows = Array.isArray(ledger.owner_feedback_addenda) ? ledger.owner_feedback_addenda : [];
  const actualOwnerRefs = actualOwnerRows.map((row) => row.feedback_ref).sort();
  if (JSON.stringify(actualOwnerRefs) !== JSON.stringify(expectedOwnerRefs)) fail("owner addenda: assigned reference set differs from the five Phase 257.12 refs");
  for (const row of actualOwnerRows) {
    if (!row.observation || !row.owner_consequence || !row.uncertainty || !row.current_disposition?.summary) {
      fail(`${row.feedback_ref}: owner addendum needs observation, consequence, uncertainty and current disposition`);
    }
    for (const evidence of row.evidence_refs || []) verifyEvidence(evidence, `${row.feedback_ref}: evidence`);
    for (const sourcePath of row.source_paths || []) {
      relativeFromRoot(sourcePath, `${row.feedback_ref}: source`);
    }
  }
  const sourceOwnerAssignments = dispositions.owner_feedback_addenda_refs
    .filter((row) => PHASE_12_OWNER_FEEDBACK_REFS.includes(row.feedback_ref)).map((row) => row.feedback_ref).sort();
  if (JSON.stringify(sourceOwnerAssignments) !== JSON.stringify(expectedOwnerRefs)) fail("owner addenda: disposition assignment source differs from expected refs");
  for (const row of actualOwnerRows) {
    const source = findObjectsWithFeedbackRef(manifest, row.feedback_ref)[0];
    const expectedCases = (proposal.documentation_case_ids || []).filter((caseId) => {
      const parts = caseId.split("::");
      return source?.catalog_entries?.includes(parts[1]) && source.states.includes(parts[2]);
    });
    const expectedStates = source?.catalog_entries?.flatMap((entryId) => source.states.map((stateName) => `${entryId}::${stateName}`)) || [];
    const assignment = dispositions.owner_feedback_addenda_refs.find((candidate) => candidate.feedback_ref === row.feedback_ref);
    if (!source || !assignment) {
      fail(`${row.feedback_ref}: canonical owner addendum source is missing`);
      continue;
    }
    for (const [field, value] of Object.entries({
      assigned_phase_ids: assignment.assigned_phase_ids,
      catalog_entry_ids: source.catalog_entries,
      state_ids: expectedStates,
      scenario_routes: source.scenario_routes,
      source_paths: source.source_paths,
      observation: source.observation,
      owner_consequence: source.owner_consequence,
      uncertainty: source.uncertainty,
      canonical_documentation_case_ids: expectedCases,
    })) {
      if (JSON.stringify(row[field]) !== JSON.stringify(value)) fail(`${row.feedback_ref}: canonical ${field} binding differs`);
    }
    if (JSON.stringify(row.current_disposition) !== JSON.stringify(ADDENDUM_DISPOSITIONS[row.feedback_ref])) {
      fail(`${row.feedback_ref}: current disposition differs from the phase-owned reconciliation`);
    }
  }

  const connectRows = Array.isArray(ledger.connect_reviews) ? ledger.connect_reviews : [];
  const expectedConnectIds = ["F-257.9-01", "F-257.9-02"];
  if (JSON.stringify(connectRows.map((row) => row.finding_id).sort()) !== JSON.stringify(expectedConnectIds.sort())) fail("Connect reviews: expected F-257.9-01 and F-257.9-02");
  const connectReviewText = fs.readFileSync(resolveRepositoryPath(root, CONNECT_REVIEW_PATH), "utf8");
  const expectedConnectCases = [...new Set([...connectReviewText.matchAll(/`(257\.9\.connect_accounts\.[^`]+)`/g)].map((match) => match[1]))].sort();
  for (const row of connectRows) {
    const sourceDerivedReview = sourceDerivedLedger?.connect_reviews.find((candidate) => candidate.finding_id === row.finding_id);
    if (!sourceDerivedReview || JSON.stringify(row.current_disposition) !== JSON.stringify(sourceDerivedReview.current_disposition)) {
      fail(`${row.finding_id}: current disposition differs from source-derived Connect review`);
    }
    if (JSON.stringify([...(row.affected_case_ids || [])].sort()) !== JSON.stringify(expectedConnectCases)) fail(`${row.finding_id}: exact connected-account review case binding differs`);
    if (row.current_disposition?.status !== "closed_for_measured_scope") fail(`${row.finding_id}: measured review status is not explicit`);
    for (const evidence of row.current_disposition?.evidence_refs || []) verifyEvidence(evidence, `${row.finding_id}: evidence`);
    for (const sourcePath of row.source_paths || []) {
      relativeFromRoot(sourcePath, `${row.finding_id}: source`);
    }
  }
  const expectedReviewSha = sha256(fs.readFileSync(resolveRepositoryPath(root, CONNECT_REVIEW_PATH)));
  if (ledger.source_bindings?.connect_review?.sha256 !== expectedReviewSha) fail(`${CONNECT_REVIEW_PATH}: source review digest differs`);
  return {
    errors,
    inventoryCount: inventory.length,
    findingCount: currentFindings.length,
    uniqueCaseCount: actualCaseIds.length,
    ownerAddendumCount: actualOwnerRows.length,
    connectReviewCount: connectRows.length,
  };
}

function collectLedgerInputPaths(root, ledgerPath) {
  const paths = new Set([
    SCRIPT_REPO_PATH,
    ledgerPath,
    SPECIMENS_MD_PATH,
    CATALOG_PATH,
    DISPOSITIONS_PATH,
    FOLLOWUPS_PATH,
    OWNER_FEEDBACK_NOTE_PATH,
    CONNECT_REVIEW_PATH,
    BACKEND_PATH,
    COMMERCIAL_PATH,
    AREA_STORY_PATH,
    PAGE_STORY_PATH,
    FLOW_STORY_PATH,
    STORYBOOK_HOOKS_PATH,
    STORYBOOK_NAV_CSS_PATH,
    THEME_CSS_PATH,
    STORYBOOK_BUNDLE_PATH,
    ADMIN_CATALOG_STORY_PATH,
    CONNECT_ACCOUNTS_LIVE_PATH,
    COUPONS_LIVE_PATH,
    COUPON_LIVE_PATH,
    COMMERCIAL_E2E_PATH,
  ]);
  const addCanonicalEntryPaths = (entry) => {
    for (const source of entry.source_refs || []) if (source.path) paths.add(source.path);
    for (const ref of entry.story_refs || []) paths.add(ref);
    for (const state of entry.state_matrix || []) {
      if (state.source) paths.add(state.source);
      if (state.story) paths.add(state.story);
    }
  };
  const catalog = readJson(root, CATALOG_PATH);
  for (const entry of catalog.entries.filter((row) => row.tier === "Area" || row.tier === "Screen")) addCanonicalEntryPaths(entry);
  const ledger = JSON.parse(fs.readFileSync(resolveRepositoryPath(root, ledgerPath), "utf8"));
  for (const entry of ledger.assigned_findings || []) {
    if (entry.source_ledger?.path) paths.add(entry.source_ledger.path);
    for (const related of entry.affected_catalog_entries || []) addCanonicalEntryPaths(catalog.entries.find((row) => row.id === related.id) || {});
  }
  for (const evidence of [
    ...(ledger.inventory || []).flatMap((entry) => entry.current_evidence_refs || []),
    ...(ledger.owner_feedback_addenda || []).flatMap((row) => row.evidence_refs || []),
    ...(ledger.connect_reviews || []).flatMap((row) => row.current_disposition?.evidence_refs || []),
  ]) if (evidence.path) paths.add(evidence.path);
  for (const phaseEvidence of ledger.current_phase_evidence || []) {
    for (const sourcePath of Object.keys(phaseEvidence.source_sha256 || {})) paths.add(sourcePath);
    if (phaseEvidence.receipt) paths.add(phaseEvidence.receipt);
  }
  const commercialReceipt = readJson(root, COMMERCIAL_RECEIPT_PATH);
  for (const theme of Object.values(commercialReceipt.images || {})) {
    for (const image of Object.values(theme || {})) if (image.path) paths.add(image.path);
  }
  const connectReceipt = readJson(root, CONNECT_RECEIPT_PATH);
  for (const image of Object.values(connectReceipt.images || {})) {
    if (image.path) paths.add(`${path.posix.dirname(CONNECT_RECEIPT_PATH)}/${image.path}`);
  }
  for (const addendum of ledger.owner_feedback_addenda || []) for (const sourcePath of addendum.source_paths || []) paths.add(sourcePath);
  for (const review of ledger.connect_reviews || []) for (const sourcePath of review.source_paths || []) paths.add(sourcePath);
  return [...paths].sort().map((relativePath) => {
    if (!isNormalizedRepoPath(relativePath)) throw new Error(`disposable copy contains non-normalized input path ${String(relativePath)}`);
    resolveRepositoryPath(root, relativePath);
    return relativePath;
  });
}

function runLedgerCli(root, args) {
  const scriptPath = resolveRepositoryPath(root, "scripts/dev/phase25712-storybook-preflight.mjs");
  return spawnSync(process.execPath, [scriptPath, ...args], {
    cwd: root,
    encoding: "utf8",
    maxBuffer: 8 * 1024 * 1024,
  });
}

function runLedgerCorruptionSelfTest(ledgerPath = SPECIMENS_JSON_PATH) {
  const tempRoot = fs.mkdtempSync(path.join(os.tmpdir(), "phase25712-ledger-preflight-"));
  let outsideTemp = null;
  try {
    const baselineLedgerBytes = fs.readFileSync(resolveRepositoryPath(REPO_ROOT, ledgerPath));
    const inputPaths = collectLedgerInputPaths(REPO_ROOT, ledgerPath);
    for (const relativePath of inputPaths) {
      const source = resolveRepositoryPath(REPO_ROOT, relativePath);
      const destination = path.resolve(tempRoot, relativePath);
      fs.mkdirSync(path.dirname(destination), { recursive: true });
      fs.copyFileSync(source, destination);
      resolveRepositoryPath(tempRoot, relativePath);
    }
    const sourceBaselines = new Map(inputPaths.map((relativePath) => [relativePath, fs.readFileSync(resolveRepositoryPath(tempRoot, relativePath))]));
    const tempLedgerPath = path.resolve(tempRoot, ledgerPath);
    const baseline = runLedgerCli(tempRoot, ["--ledger", ledgerPath]);
    if (baseline.status !== 0) {
      throw new Error(`disposable-copy clean baseline failed before corruption tests:\n${baseline.stdout}\n${baseline.stderr}`);
    }
    const runCorruption = (mutate, expectedMessage, label) => {
      const copy = JSON.parse(baselineLedgerBytes.toString("utf8"));
      mutate(copy);
      writeRepositoryOutput(tempRoot, ledgerPath, `${JSON.stringify(copy, null, 2)}\n`);
      const result = runLedgerCli(tempRoot, ["--ledger", ledgerPath]);
      const output = `${result.stdout}\n${result.stderr}`;
      if (result.status === 0 || !output.includes(expectedMessage)) {
        throw new Error(`${label}: real CLI did not reject the corrupted disposable copy with ${expectedMessage}\n${output}`);
      }
    };
    const runSourceCorruption = (relativePath, mutate, expectedMessage, label) => {
      const original = sourceBaselines.get(relativePath);
      if (!original) throw new Error(`${label}: source path was not recursively bound: ${relativePath}`);
      writeRepositoryOutput(tempRoot, relativePath, mutate(Buffer.from(original)));
      const result = runLedgerCli(tempRoot, ["--ledger", ledgerPath]);
      const output = `${result.stdout}\n${result.stderr}`;
      writeRepositoryOutput(tempRoot, relativePath, original);
      if (result.status === 0 || !output.includes(expectedMessage)) {
        throw new Error(`${label}: real CLI did not reject the corrupted disposable copy with ${expectedMessage}\n${output}`);
      }
    };
    runCorruption((copy) => {
      copy.inventory = copy.inventory.filter((entry) => entry.id !== "screen.payment.detail");
    }, "inventory missing canonical entry screen.payment.detail", "missing inventory entry");
    runCorruption((copy) => {
      const payment = copy.inventory.find((entry) => entry.id === "screen.payment.detail");
      payment.canonical_entry.state_matrix[0].story = "storybook/pages/commercial.story.exs";
    }, "screen.payment.detail: canonical entry binding differs", "swapped source/story binding");
    let lostStateId = null;
    runCorruption((copy) => {
      const development = copy.inventory.find((entry) => entry.id === "screen.activity-development.dashboard");
      const removed = development.state_dispositions.find((row) => row.status === "unassessed");
      if (!removed) throw new Error("clean ledger has no unassessed Activity development state to test");
      lostStateId = removed.state_id;
      development.state_dispositions = development.state_dispositions.filter((row) => row !== removed);
      development.unassessed_state_ids = development.unassessed_state_ids.filter((id) => id !== lostStateId);
    }, "screen.activity-development.dashboard: missing state disposition", "lost unassessed case");

    let promotedStateId = null;
    runCorruption((copy) => {
      const payment = copy.inventory.find((entry) => entry.id === "screen.payment.detail");
      const promoted = payment.state_dispositions.find((row) => row.status === "unassessed");
      if (!promoted || !payment.current_evidence_refs.length) throw new Error("clean ledger lacks payment unassessed state or entry evidence");
      promotedStateId = promoted.state_id;
      promoted.status = "source_bound_evidence";
      promoted.evidence_refs = [payment.current_evidence_refs[0].path];
      payment.unassessed_state_ids = payment.unassessed_state_ids.filter((id) => id !== promotedStateId);
    }, "screen.payment.detail: state disposition", "false state promotion");

    let alteredFindingId = null;
    runCorruption((copy) => {
      const finding = copy.assigned_findings[0];
      alteredFindingId = finding.canonical_finding_id;
      finding.disposition.classification = finding.disposition.classification === "source_backed_gap"
        ? "missing_useful_story" : "source_backed_gap";
      finding.disposition.claim = "Forged finding claim.";
    }, "disposition differs from source-derived finding record", "altered finding disposition");

    let alteredConnectFindingId = null;
    runCorruption((copy) => {
      const review = copy.connect_reviews.find((candidate) => candidate.finding_id === "F-257.9-02");
      alteredConnectFindingId = review.finding_id;
      review.current_disposition.claim = "Forged Connect claim.";
      review.current_disposition.limits[0] = "Forged Connect limit.";
    }, "current disposition differs from source-derived Connect review", "altered Connect disposition");

    runCorruption((copy) => {
      const coupon = copy.inventory.find((entry) => entry.id === "screen.coupon.collection");
      const replacement = resolveRepositoryPath(tempRoot, AREA_STORY_PATH);
      coupon.current_evidence_refs = [{
        path: AREA_STORY_PATH,
        sha256: sha256(fs.readFileSync(replacement)),
        role: "substituted in-repository source",
      }];
    }, "screen.coupon.collection: current evidence refs differ from source-derived receipt/capture mapping", "substituted entry evidence");

    runSourceCorruption(FOLLOWUPS_PATH, (original) => {
      const text = original.toString("utf8");
      const startMarker = "<!-- phase-257.2-followups-json:start -->";
      const endMarker = "<!-- phase-257.2-followups-json:end -->";
      const start = text.indexOf(startMarker);
      const end = text.indexOf(endMarker, start + startMarker.length);
      const manifest = JSON.parse(text.slice(start + startMarker.length, end).trim());
      const proposal = manifest.proposals.find((row) => row.proposal_id === PHASE_12_PROPOSAL_ID);
      proposal.canonical_finding_ids[1] = proposal.canonical_finding_ids[0];
      return Buffer.from(`${text.slice(0, start + startMarker.length)}\n${JSON.stringify(manifest, null, 2)}\n${text.slice(end)}`);
    }, `${FOLLOWUPS_PATH}: duplicate canonical finding IDs`, "duplicate/missing proposal ID set");

    outsideTemp = fs.mkdtempSync(path.join(os.tmpdir(), "phase25712-outside-sentinel-"));
    const outsideSentinel = path.join(outsideTemp, "sentinel.json");
    fs.writeFileSync(outsideSentinel, JSON.stringify({ sentinel: "untouched" }));
    runSourceCorruption(DISPOSITIONS_PATH, (original) => {
      const dispositions = JSON.parse(original.toString("utf8"));
      const finding = dispositions.source_findings.find((row) => row.followup_proposal_id === PHASE_12_PROPOSAL_ID);
      finding.source_ledger_path = path.relative(path.resolve(tempRoot, PHASE_1_DIR), outsideSentinel).split(path.sep).join("/");
      return Buffer.from(`${JSON.stringify(dispositions, null, 2)}\n`);
    }, "non-normalized repository path", "source-ledger traversal");

    const currentPhaseEvidence = JSON.parse(baselineLedgerBytes.toString("utf8")).current_phase_evidence;
    const staleReceipt = currentPhaseEvidence[0];
    const staleSourcePath = Object.keys(staleReceipt.source_sha256).find((candidate) =>
      !NON_RENDERING_SOURCE_HASH_PATHS.has(candidate) && !POST_CAPTURE_SOURCE_CHANGES[staleReceipt.receipt]?.[candidate]);
    runSourceCorruption(staleSourcePath, (original) => Buffer.concat([original, Buffer.from("\n/* stale source verification negative */\n")]),
      `${staleReceipt.receipt}: current-phase source receipt: stale source hash for ${staleSourcePath}`, "stale receipt source hash");

    runCorruption((copy) => {
      copy.current_phase_evidence = copy.current_phase_evidence.filter((row) => row.receipt !== COMMERCIAL_RECEIPT_PATH);
    }, "current-phase evidence: receipt set differs from the three canonical source-bound receipts", "missing current receipt");
    runCorruption((copy) => {
      const commercial = copy.current_phase_evidence.find((row) => row.receipt === COMMERCIAL_RECEIPT_PATH);
      commercial.route_evidence.selected_return_route = "/billing/dev/storybook/pages/forged";
    }, "current-phase evidence: route/return/receipt metadata differs from the canonical receipt fields", "tampered route projection");

    const paymentEntry = JSON.parse(baselineLedgerBytes.toString("utf8")).inventory.find((entry) => entry.id === "screen.payment.detail");
    const symlinkEvidencePath = paymentEntry.current_evidence_refs.find((ref) => ref.path.endsWith(".png"))?.path;
    if (!symlinkEvidencePath) throw new Error("clean ledger has no payment image evidence for symlink test");
    const symlinkEvidenceAbsolute = resolveRepositoryPath(tempRoot, symlinkEvidencePath);
    const symlinkEvidenceBytes = fs.readFileSync(symlinkEvidenceAbsolute);
    fs.unlinkSync(symlinkEvidenceAbsolute);
    fs.symlinkSync(outsideSentinel, symlinkEvidenceAbsolute);
    const symlinkResult = runLedgerCli(tempRoot, ["--ledger", ledgerPath]);
    const symlinkOutput = `${symlinkResult.stdout}\n${symlinkResult.stderr}`;
    fs.unlinkSync(symlinkEvidenceAbsolute);
    writeRepositoryOutput(tempRoot, symlinkEvidencePath, symlinkEvidenceBytes);
    if (symlinkResult.status === 0 || !symlinkOutput.includes("path resolves outside repository root through symlink")) {
      throw new Error(`symlinked evidence escape: real CLI failed to reject the disposable copy\n${symlinkOutput}`);
    }

    const outsideBefore = fs.readFileSync(outsideSentinel);
    fs.unlinkSync(tempLedgerPath);
    fs.symlinkSync(outsideSentinel, tempLedgerPath);
    const outputSymlinkResult = runLedgerCli(tempRoot, ["--build-ledger"]);
    const outputSymlinkOutput = `${outputSymlinkResult.stdout}\n${outputSymlinkResult.stderr}`;
    const outsideAfter = fs.readFileSync(outsideSentinel);
    fs.unlinkSync(tempLedgerPath);
    writeRepositoryOutput(tempRoot, ledgerPath, baselineLedgerBytes);
    if (outputSymlinkResult.status === 0 || !outputSymlinkOutput.includes("output target is a symbolic link") || !outsideBefore.equals(outsideAfter)) {
      throw new Error(`symlinked output escape: builder did not reject the leaf or changed the outside sentinel\n${outputSymlinkOutput}`);
    }
    return [
      `PASS disposable-copy clean baseline: ${inputPaths.length} recursively bound files copied`,
      "PASS real CLI negative control: missing Area/Screen entry rejected",
      "PASS real CLI negative control: swapped canonical source/story binding rejected",
      `PASS real CLI negative control: lost unassessed state ${lostStateId} rejected`,
      `PASS real CLI negative control: false evidence promotion rejected for ${promotedStateId}`,
      `PASS real CLI negative control: altered finding disposition rejected for ${alteredFindingId}`,
      `PASS real CLI negative control: altered Connect disposition rejected for ${alteredConnectFindingId}`,
      "PASS real CLI negative control: substituted in-repository entry evidence rejected",
      "PASS real CLI negative control: duplicate/missing proposal finding ID rejected",
      "PASS real CLI negative control: source-ledger traversal path rejected before outside read",
      "PASS real CLI negative control: symlinked evidence escape rejected",
      "PASS real CLI negative control: symlinked output rejected and outside sentinel unchanged",
      `PASS real CLI negative control: stale receipt source hash rejected for ${staleSourcePath}`,
      "PASS real CLI negative control: tampered route/return projection rejected",
    ];
  } finally {
    fs.rmSync(tempRoot, { recursive: true, force: true });
    if (outsideTemp) fs.rmSync(outsideTemp, { recursive: true, force: true });
  }
}

function runSelfTest() {
  const tempRoot = fs.mkdtempSync(path.join(os.tmpdir(), "phase25712-preflight-"));
  try {
    const catalog = readJson(REPO_ROOT, CATALOG_PATH);
    const pageSource = fs.readFileSync(resolveRepositoryPath(REPO_ROOT, PAGE_STORY_PATH), "utf8");
    const previewAssets = {
      hooks: fs.readFileSync(resolveRepositoryPath(REPO_ROOT, STORYBOOK_HOOKS_PATH), "utf8"),
      css: fs.readFileSync(resolveRepositoryPath(REPO_ROOT, STORYBOOK_NAV_CSS_PATH), "utf8"),
      bundle: fs.readFileSync(resolveRepositoryPath(REPO_ROOT, STORYBOOK_BUNDLE_PATH), "utf8"),
      theme: fs.readFileSync(resolveRepositoryPath(REPO_ROOT, THEME_CSS_PATH), "utf8"),
      connectLive: fs.readFileSync(resolveRepositoryPath(REPO_ROOT, CONNECT_ACCOUNTS_LIVE_PATH), "utf8"),
    };
    if (previewAssetErrors(previewAssets).length > 0) {
      throw new Error("self-test baseline is not clean across all preview source and bundle bindings");
    }
    const tempCatalog = path.join(tempRoot, "257.1-CATALOG.json");
    const tempPages = path.join(tempRoot, "commercial.story.exs");
    const runCopy = (entry, mutateCatalog, pageText = pageSource) => {
      const copy = structuredClone(catalog);
      mutateCatalog(copy);
      fs.writeFileSync(tempCatalog, `${JSON.stringify(copy)}\n`);
      fs.writeFileSync(tempPages, pageText);
      return audit({
        root: REPO_ROOT,
        catalogPath: tempCatalog,
        pageStoryPath: tempPages,
      });
    };
    const collection = catalog.entries.find((row) => row.id === "screen.coupon.collection");

    const missing = runCopy("missing reference", (copy) => {
      copy.entries.find((row) => row.id === "screen.coupon.collection").story_refs = ["storybook/pages/__missing__.story.exs"];
      for (const state of copy.entries.find((row) => row.id === "screen.coupon.collection").state_matrix) {
        state.story = "storybook/pages/__missing__.story.exs";
      }
    });
    if (!missing.errors.some((error) => error.includes(`${collection.id}: missing story path storybook/pages/__missing__.story.exs`))) {
      throw new Error("self-test did not reject the missing canonical story path with its exact ID and path");
    }

    const wrongRoot = runCopy("wrong root", (copy) => {
      copy.entries.find((row) => row.id === "screen.coupon.collection").story_refs = ["accrue_admin/storybook/pages/commercial.story.exs"];
    });
    if (!wrongRoot.errors.some((error) => error.includes(`${collection.id}: wrong-root story path accrue_admin/storybook/pages/commercial.story.exs`))) {
      throw new Error("self-test did not reject the wrong-root reference with its exact ID and path");
    }

    const unknownBinding = runCopy("unknown binding", (copy) => copy, pageSource.replaceAll('"screen.coupon.collection"', '"screen.coupon.unknown"'));
    if (!unknownBinding.errors.some((error) => error.includes("screen.coupon.unknown: unknown Commercial Screen binding"))) {
      throw new Error("self-test did not reject the unknown Commercial binding");
    }

    const staleBundle = previewAssetErrors({
      ...previewAssets,
      bundle: previewAssets.bundle.replaceAll("ax-storybook-shell-nav", "storybook-shell-stale"),
    });
    if (!staleBundle.some((error) => error === `${STORYBOOK_BUNDLE_PATH}: missing preview style marker`)) {
      throw new Error("self-test did not reject the stale Storybook bundle with its exact asset path and binding");
    }

    const missingRule = previewAssetErrors({
      ...previewAssets,
      css: previewAssets.css.replace("ax-sidebar-mobile-close", "ax-sidebar-close-missing"),
    });
    if (!missingRule.some((error) => error === `${STORYBOOK_NAV_CSS_PATH}: missing compact close control rule scoped to the Accrue preview`)) {
      throw new Error("self-test did not reject the missing preview rule with its exact asset path and binding");
    }

    const missingConnectOptIn = previewAssetErrors({
      ...previewAssets,
      connectLive: previewAssets.connectLive.replace(`ax-link ${CONNECT_ACCOUNT_LINK_CLASS}`, "ax-link"),
    });
    const missingConnectOptInError = `${CONNECT_ACCOUNTS_LIVE_PATH}: missing Connect primary destination opts into ${CONNECT_ACCOUNT_LINK_CLASS}`;
    if (!missingConnectOptIn.some((error) => error === missingConnectOptInError)) {
      throw new Error(`self-test did not reject the missing Connect source opt-in ${CONNECT_ACCOUNT_LINK_CLASS}`);
    }

    const missingMountedNonceStyle = previewAssetErrors({
      ...previewAssets,
      connectLive: previewAssets.connectLive.replace("nonce={@csp_nonce}", "nonce={nil}"),
    });
    const missingMountedNonceStyleError = `${CONNECT_ACCOUNTS_LIVE_PATH}: missing nonce-authorized mounted Connect link style`;
    if (!missingMountedNonceStyle.some((error) => error === missingMountedNonceStyleError)) {
      throw new Error("self-test did not reject a missing mounted Connect style nonce binding");
    }

    const missingConnectRule = previewAssetErrors({
      ...previewAssets,
      css: previewAssets.css.replaceAll(CONNECT_ACCOUNT_LINK_CLASS, "ax-connect-account-link-missing"),
    });
    const missingConnectSelectorError = `${STORYBOOK_NAV_CSS_PATH}: missing Connect preview selector ${CONNECT_ACCOUNT_LINK_SELECTORS[0]}`;
    if (!missingConnectRule.some((error) => error === missingConnectSelectorError)) {
      throw new Error("self-test did not reject a missing Connect preview selector with its exact selector");
    }

    const staleConnectBundle = previewAssetErrors({
      ...previewAssets,
      bundle: previewAssets.bundle.replaceAll(CONNECT_ACCOUNT_LINK_CLASS, "ax-connect-account-link-stale"),
    });
    const staleConnectBundleError = `${STORYBOOK_BUNDLE_PATH}: missing Connect preview selector ${CONNECT_ACCOUNT_LINK_SELECTORS[0]}`;
    if (!staleConnectBundle.some((error) => error === staleConnectBundleError)) {
      throw new Error("self-test did not reject a stale Connect preview bundle with its exact selector");
    }

    const missingResetToken = "--ax-base";
    const missingReset = previewAssetErrors({
      ...previewAssets,
      css: previewAssets.css.replace(`${missingResetToken}: inherit;`, `${missingResetToken}: initial;`),
    });
    if (!missingReset.some((error) => error === `${STORYBOOK_NAV_CSS_PATH}: missing effective-Light token reset ${missingResetToken} to inherit`)) {
      throw new Error(`self-test did not reject the missing effective-Light reset ${missingResetToken}`);
    }

    const extraResetToken = "--ax-phase25712-unexpected-reset";
    const extraReset = previewAssetErrors({
      ...previewAssets,
      css: previewAssets.css.replace(`${EFFECTIVE_LIGHT_SELECTOR} {`, `${EFFECTIVE_LIGHT_SELECTOR} {\n  ${extraResetToken}: inherit;`),
    });
    const extraResetError = `${STORYBOOK_NAV_CSS_PATH}: unexpected effective-Light token reset ${extraResetToken}`;
    if (!extraReset.some((error) => error === extraResetError) || extraReset.some((error) => error.includes("missing effective-Light token reset --ax-base"))) {
      throw new Error(`self-test did not reject the unexpected reset ${extraResetToken} by exact token while retaining required bindings`);
    }

    const corruptedSelectorText = EFFECTIVE_LIGHT_SELECTOR.replace(':not([class~="psb:dark"])', ".psb-corrupted-effective-light");
    const corruptedSelector = previewAssetErrors({
      ...previewAssets,
      css: previewAssets.css.replaceAll(EFFECTIVE_LIGHT_SELECTOR, corruptedSelectorText),
    });
    if (!corruptedSelector.some((error) => error === `${STORYBOOK_NAV_CSS_PATH}: missing effective-Light System selector ${EFFECTIVE_LIGHT_SELECTOR}`)) {
      throw new Error("self-test did not reject a corrupted effective-Light selector");
    }

    return [
      "PASS negative control: missing repository-root story path reports exact ID and path",
      "PASS negative control: wrong-root story reference is rejected",
      "PASS negative control: unknown Commercial Screen binding is rejected",
      "PASS clean asset bindings: hook initializer, nonce style, preview CSS and served bundle",
      `PASS negative control: stale bundle reports ${STORYBOOK_BUNDLE_PATH} and its missing marker`,
      `PASS negative control: missing CSS rule reports ${STORYBOOK_NAV_CSS_PATH} and its missing binding`,
      `PASS negative control: missing Connect source class reports ${CONNECT_ACCOUNTS_LIVE_PATH} and ${CONNECT_ACCOUNT_LINK_CLASS}`,
      `PASS negative control: missing mounted Connect style nonce reports ${CONNECT_ACCOUNTS_LIVE_PATH}`,
      `PASS negative control: missing Connect preview selector reports ${STORYBOOK_NAV_CSS_PATH}`,
      `PASS negative control: stale Connect bundle reports ${STORYBOOK_BUNDLE_PATH}`,
      `PASS negative control: missing effective-Light reset reports exact token ${missingResetToken}`,
      `PASS negative control: extra effective-Light reset reports exact token ${extraResetToken}`,
      "PASS negative control: corrupted effective-Light selector is rejected",
    ];
  } finally {
    fs.rmSync(tempRoot, { recursive: true, force: true });
  }
}

const cliArgs = process.argv.slice(2);
const selfTest = cliArgs.includes("--self-test");
const buildLedger = cliArgs.includes("--build-ledger");
const ledgerIndex = cliArgs.indexOf("--ledger");
const ledgerArgument = ledgerIndex >= 0 ? cliArgs[ledgerIndex + 1] : null;
let selectedLedgerPath = SPECIMENS_JSON_PATH;
if (ledgerIndex >= 0) {
  if (!ledgerArgument || !isNormalizedRepoPath(ledgerArgument)) {
    console.error("FAIL --ledger requires a normalized repository-relative JSON path");
    process.exitCode = 1;
  } else {
    selectedLedgerPath = ledgerArgument;
  }
}

const result = audit();
if (result.errors.length > 0) {
  for (const error of result.errors) console.error(`FAIL ${error}`);
  process.exitCode = 1;
} else {
  console.log(`PASS canonical Area/Screen source audit: ${result.areaScreenCount} entries, ${result.distinctStoryCount} distinct repository-root stories`);
  console.log(`PASS Commercial bindings: ${result.commercialCounts.entries} entries, ${result.commercialCounts.screenStates} applicable Screen states, ${result.commercialCounts.tabs} literal tabs`);
  console.log(`Catalog SHA-256: ${result.catalogDigest}`);
  console.log("Limit: path/binding consistency does not prove a story renders or is visually complete.");
  for (const note of result.notes) console.log(`NOTE ${note}`);
}

if (buildLedger && process.exitCode !== 1) {
  try {
    const ledger = buildPhase12Ledger();
    const ledgerMarkdown = renderSpecimensMarkdown(ledger);
    assertMarkdownTableColumns(ledgerMarkdown, "## November 13 owner addenda", 5);
    writeRepositoryOutput(REPO_ROOT, SPECIMENS_JSON_PATH, `${JSON.stringify(ledger, null, 2)}\n`);
    writeRepositoryOutput(REPO_ROOT, SPECIMENS_MD_PATH, ledgerMarkdown);
    console.log(`WROTE ${SPECIMENS_JSON_PATH} (${ledger.inventory.length} entries, ${ledger.assigned_findings.length} findings, ${ledger.source_bindings.assigned_case_count} unique cases)`);
    console.log(`WROTE ${SPECIMENS_MD_PATH}`);
    selectedLedgerPath = SPECIMENS_JSON_PATH;
  } catch (error) {
    console.error(`FAIL build ledger: ${error.message}`);
    process.exitCode = 1;
  }
}

if ((ledgerIndex >= 0 || buildLedger) && process.exitCode !== 1) {
  const ledgerPath = path.resolve(REPO_ROOT, selectedLedgerPath);
  const ledgerResult = auditPhase12Ledger({ root: REPO_ROOT, ledgerPath });
  if (ledgerResult.errors.length > 0) {
    for (const error of ledgerResult.errors) console.error(`FAIL ${error}`);
    process.exitCode = 1;
  } else {
    console.log(`PASS Phase 257.12 ledger: ${ledgerResult.inventoryCount} entries, ${ledgerResult.findingCount} findings, ${ledgerResult.uniqueCaseCount} unique cases, ${ledgerResult.ownerAddendumCount} owner addenda, ${ledgerResult.connectReviewCount} Connect reviews`);
  }
}

if (selfTest && process.exitCode !== 1) {
  try {
    for (const line of runSelfTest()) console.log(line);
    if (ledgerIndex >= 0 || buildLedger) {
      for (const line of runLedgerCorruptionSelfTest(selectedLedgerPath)) console.log(line);
    }
  } catch (error) {
    console.error(`FAIL self-test: ${error.message}`);
    process.exitCode = 1;
  }
}
