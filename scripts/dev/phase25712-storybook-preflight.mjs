#!/usr/bin/env node

import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SCRIPT_PATH = fileURLToPath(import.meta.url);
const REPO_ROOT = path.resolve(path.dirname(SCRIPT_PATH), "../..");
const CATALOG_PATH = ".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json";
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
      return fs.readFileSync(filePath, "utf8");
    } catch (error) {
      errors.push(`${label}: cannot read ${path.relative(root, filePath)} (${error.code || error.message})`);
      return "";
    }
  };

  let catalog;
  try {
    catalog = JSON.parse(fs.readFileSync(catalogPath, "utf8"));
  } catch (error) {
    errors.push(`catalog: cannot parse ${path.relative(root, catalogPath)} (${error.message})`);
    return { errors, notes, areaScreenCount: 0, distinctStoryCount: 0, catalogDigest: null };
  }

  const entries = Array.isArray(catalog.entries) ? catalog.entries : [];
  if (entries.length === 0) errors.push("catalog: entries must be a non-empty array");
  const ids = new Set();
  const catalogRoot = path.resolve(root, typeof catalog.source_root === "string" ? catalog.source_root : ".");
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
      } else if (!fs.existsSync(path.resolve(root, sourcePath))) {
        errors.push(`${entry.id}: missing source path ${sourcePath}`);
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
      const absolutePath = path.resolve(root, ref);
      if (!absolutePath.startsWith(`${EXPECTED_CONTENT_PATH}${path.sep}`)) {
        errors.push(`${entry.id}: story path resolves outside the configured content root: ${ref}`);
      } else if (!fs.existsSync(absolutePath)) {
        errors.push(`${entry.id}: missing story path ${ref}`);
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
      } else if (!fs.existsSync(path.resolve(root, state.story))) {
        errors.push(`${entry.id}::${state.name}: missing state story path ${state.story}`);
      }
      if (!state.source && state.applicable) {
        errors.push(`${entry.id}::${state.name}: applicable state needs a source path`);
      } else if (state.source && !isNormalizedRepoPath(state.source)) {
        errors.push(`${entry.id}::${state.name}: non-normalized state source path ${state.source}`);
      } else if (state.source && !fs.existsSync(path.resolve(root, state.source))) {
        errors.push(`${entry.id}::${state.name}: missing state source path ${state.source}`);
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
    else if (!isNormalizedRepoPath(expected) || !expected.startsWith("storybook/") || !fs.existsSync(path.resolve(root, expected))) {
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

  const catalogBytes = fs.readFileSync(catalogPath);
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

function runSelfTest() {
  const tempRoot = fs.mkdtempSync(path.join(os.tmpdir(), "phase25712-preflight-"));
  try {
    const catalog = JSON.parse(fs.readFileSync(path.join(REPO_ROOT, CATALOG_PATH), "utf8"));
    const pageSource = fs.readFileSync(path.join(REPO_ROOT, PAGE_STORY_PATH), "utf8");
    const previewAssets = {
      hooks: fs.readFileSync(path.join(REPO_ROOT, STORYBOOK_HOOKS_PATH), "utf8"),
      css: fs.readFileSync(path.join(REPO_ROOT, STORYBOOK_NAV_CSS_PATH), "utf8"),
      bundle: fs.readFileSync(path.join(REPO_ROOT, STORYBOOK_BUNDLE_PATH), "utf8"),
      theme: fs.readFileSync(path.join(REPO_ROOT, THEME_CSS_PATH), "utf8"),
      connectLive: fs.readFileSync(path.join(REPO_ROOT, CONNECT_ACCOUNTS_LIVE_PATH), "utf8"),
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

const selfTest = process.argv.includes("--self-test");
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

if (selfTest && result.errors.length === 0) {
  try {
    for (const line of runSelfTest()) console.log(line);
  } catch (error) {
    console.error(`FAIL self-test: ${error.message}`);
    process.exitCode = 1;
  }
}
