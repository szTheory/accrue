const fs = require("fs");
const path = require("path");

const { SURFACES, OVERLAY_TAGS, cellsForSurface } = require("./baseline-manifest.js");

const REPO_ROOT = path.resolve(__dirname, "..", "..");
const PHASE191_DEFECTS_PATH = [
  ".planning/phases/187-audit-baseline/defects.ndjson",
  ".planning/milestones/v1.53-phases/187-audit-baseline/defects.ndjson",
]
  .map((relativePath) => path.join(REPO_ROOT, relativePath))
  .find((candidate) => fs.existsSync(candidate)) || path.join(REPO_ROOT, ".planning/phases/187-audit-baseline/defects.ndjson");

const PHASE191_VIEWPORTS = Object.freeze([
  { name: "phone-320", width: 320, height: 844 },
  { name: "phone-375", width: 375, height: 844 },
  { name: "tablet-768", width: 768, height: 1024 },
  { name: "desktop-1024", width: 1024, height: 900 },
  { name: "desktop-1440", width: 1440, height: 1000 },
]);

const PHASE191_STATES = Object.freeze([
  "default-populated",
  "empty",
  "loading",
  "error",
  "permission-denied",
  "disconnected-reconnecting",
  "overflow",
  "long-content",
  "interactive-open",
]);

const TAG_ALIASES = Object.freeze({
  "liveview-patch-focus": "live-focus",
  "live-patch-focus": "live-focus",
  "focus-semantics": "focus-trap",
  "copy": "microcopy",
  "copy-recovery": "copy-recovery",
  "copy-specificity": "copy-specificity",
});

function normalizeTag(value) {
  if (!value) return null;

  const normalized = String(value)
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "");

  return TAG_ALIASES[normalized] || normalized || null;
}

function readNdjson(filePath) {
  return fs
    .readFileSync(filePath, "utf8")
    .split(/\r?\n/)
    .filter(Boolean)
    .map((line, index) => {
      try {
        return JSON.parse(line);
      } catch (error) {
        throw new Error(`${filePath}:${index + 1}: ${error.message}`);
      }
    });
}

function stateFromCellId(cellId) {
  return String(cellId || "").split("__")[4] || null;
}

function normalizeDefect(row) {
  const overlayTags = Array.from(
    new Set([...(row.overlay_tags || []), ...(row.tags || [])].map(normalizeTag).filter(Boolean))
  );

  return {
    ...row,
    id: row.id || row.defect_id || row.ax187_id,
    owner_phase: String(row.owner_phase),
    state: row.state || stateFromCellId(row.cell_id),
    overlay_tags: overlayTags,
  };
}

function loadPhase191Defects(filePath = PHASE191_DEFECTS_PATH) {
  return readNdjson(filePath)
    .filter((row) => String(row.owner_phase) === "191")
    .map(normalizeDefect);
}

function phase191PageFlows() {
  return SURFACES.filter((surface) => surface.surface_type === "page-flow");
}

function coercePageFlow(surface) {
  if (typeof surface !== "string") return surface;

  const found = phase191PageFlows().find((flow) => flow.surface === surface);
  if (!found) throw new Error(`Unknown Phase 191 page-flow surface: ${surface}`);
  return found;
}

function seedScenarioForSurface(surface) {
  const flow = coercePageFlow(surface);
  return flow.routeBuilder?.fixture || "dashboard";
}

function resolvePhase191Route(surface, fixtureData = {}) {
  const flow = coercePageFlow(surface);
  const scenario = seedScenarioForSurface(flow);

  return flow.route.replace(/:([a-z_]+)/g, (_match, key) => {
    const value = fixtureData[key] ?? fixtureData[scenario]?.[key] ?? fixtureData[flow.surface]?.[key];
    if (!value) {
      throw new Error(`Missing fixture value "${key}" for Phase 191 route ${flow.surface}`);
    }

    return encodeURIComponent(String(value));
  });
}

async function setPhase191Theme(page, theme) {
  if (!["light", "dark"].includes(theme)) {
    throw new Error(`Unsupported Phase 191 theme: ${theme}`);
  }

  await page.evaluate((value) => {
    document.documentElement.setAttribute("data-theme", value);
    document.documentElement.dataset.theme = value;
    window.localStorage?.setItem("accrue_admin_theme", value);
  }, theme);

  if (typeof page.waitForTimeout === "function") await page.waitForTimeout(50);
}

async function assertNoBodyFocus(page, label = "active element") {
  await page.waitForFunction(() => document.activeElement && document.activeElement !== document.body, null, {
    timeout: 5_000,
  });

  const active = await page.evaluate(() => {
    const element = document.activeElement;
    return {
      isBody: element === document.body,
      tagName: element?.tagName || "none",
      id: element?.id || "",
      role: element?.getAttribute?.("role") || "",
      text: (element?.textContent || "").trim().replace(/\s+/g, " ").slice(0, 80),
    };
  });

  if (active.isBody) {
    throw new Error(`Phase 191 focus assertion failed: ${label} resolved to document.body`);
  }

  return active;
}

async function assertFocusWithin(page, target, label = "active overlay") {
  const evaluate =
    typeof target === "string"
      ? (callback) => page.locator(target).first().evaluate(callback)
      : (callback) => target.evaluate(callback);

  const result = await evaluate((element) => {
    const active = document.activeElement;
    return {
      containsActive: Boolean(active && element.contains(active)),
      activeLabel: active
        ? `${active.tagName.toLowerCase()}${active.id ? `#${active.id}` : ""}`
        : "none",
    };
  });

  if (!result.containsActive) {
    throw new Error(
      `Phase 191 focus assertion failed: ${label} does not contain active element ${result.activeLabel}`
    );
  }

  return result;
}

async function assertTopPointerTarget(locator, label = "primary control") {
  const result = await locator.evaluate((element) => {
    const rect = element.getBoundingClientRect();
    const style = window.getComputedStyle(element);
    const visible =
      style.display !== "none" &&
      style.visibility !== "hidden" &&
      rect.width > 0 &&
      rect.height > 0;
    const offscreen =
      rect.left < 0 ||
      rect.top < 0 ||
      rect.right > window.innerWidth ||
      rect.bottom > window.innerHeight;

    if (!visible || offscreen) {
      return {
        visible,
        offscreen,
        receivesEvents: false,
        rect: { left: rect.left, top: rect.top, right: rect.right, bottom: rect.bottom },
        topLabel: "not-tested",
      };
    }

    const x = rect.left + rect.width / 2;
    const y = rect.top + rect.height / 2;
    const top = document.elementFromPoint(x, y);

    return {
      visible,
      offscreen,
      receivesEvents: top === element || element.contains(top),
      rect: { left: rect.left, top: rect.top, right: rect.right, bottom: rect.bottom },
      topLabel: top
        ? `${top.tagName.toLowerCase()}${top.id ? `#${top.id}` : ""}`
        : "none",
    };
  });

  if (!result.visible || result.offscreen || !result.receivesEvents) {
    throw new Error(
      `Phase 191 pointer assertion failed: ${label} is not the top reachable target (${JSON.stringify(result)})`
    );
  }

  return result;
}

async function assertScrollReachable(locator, label = "scroll container") {
  const result = await locator.evaluate((element) => {
    const before = {
      top: element.scrollTop,
      left: element.scrollLeft,
    };
    const overflowY = element.scrollHeight > element.clientHeight;
    const overflowX = element.scrollWidth > element.clientWidth;

    element.scrollTop = element.scrollHeight;
    element.scrollLeft = element.scrollWidth;

    const after = {
      top: element.scrollTop,
      left: element.scrollLeft,
    };

    return {
      before,
      after,
      overflowY,
      overflowX,
      scrollHeight: element.scrollHeight,
      clientHeight: element.clientHeight,
      scrollWidth: element.scrollWidth,
      clientWidth: element.clientWidth,
    };
  });

  if (result.overflowY && result.after.top <= result.before.top) {
    throw new Error(`Phase 191 scroll assertion failed: ${label} cannot scroll vertically`);
  }

  if (result.overflowX && result.after.left <= result.before.left) {
    throw new Error(`Phase 191 scroll assertion failed: ${label} cannot scroll horizontally`);
  }

  return result;
}

async function assertNoHorizontalClip(page, selector = "body", label = selector) {
  const result = await page.evaluate((targetSelector) => {
    const failures = [];
    const documentOverflow = document.documentElement.scrollWidth - document.documentElement.clientWidth;

    for (const element of document.querySelectorAll(targetSelector)) {
      const rect = element.getBoundingClientRect();
      const style = window.getComputedStyle(element);
      if (style.display === "none" || style.visibility === "hidden" || rect.width === 0 || rect.height === 0) {
        continue;
      }

      if (rect.left < -1 || rect.right > window.innerWidth + 1) {
        failures.push({
          text: (element.textContent || element.getAttribute("aria-label") || element.tagName)
            .trim()
            .replace(/\s+/g, " ")
            .slice(0, 80),
          left: rect.left,
          right: rect.right,
          viewport: window.innerWidth,
        });
      }
    }

    return { documentOverflow, failures };
  }, selector);

  if (result.documentOverflow > 1 || result.failures.length > 0) {
    throw new Error(`Phase 191 clipping assertion failed for ${label}: ${JSON.stringify(result)}`);
  }

  return result;
}

async function assertNoBodyFocusAfterNavigation(page, label = "route transition") {
  return assertNoBodyFocus(page, `${label}: active element`);
}

async function assertRouteFocusAndScroll(page, label, options = {}) {
  await assertNoBodyFocusAfterNavigation(page, label);
  await assertNoHorizontalClip(
    page,
    options.clipSelector || "#main-content, main, .ax-page",
    `${label}: route clipping`
  );

  const scrollContainers = page.locator(
    options.scrollSelector ||
      ".ax-detail-drawer-body:visible, .ax-data-table-shell:visible, [data-role='card-list']:visible, main:visible"
  );
  const first = scrollContainers.first();
  if ((await first.count()) > 0) {
    await assertScrollReachable(first, `${label}: primary scroll container`);
  }
}

async function currentOverlayState(page) {
  return page.evaluate(() => {
    const shell = document.querySelector("#accrue-admin-shell");
    const root = document.documentElement;
    const body = document.body;

    return {
      overlayShells: document.querySelectorAll("#ax-overlay-root [data-ax-overlay-shell]").length,
      overlayBackdrops: document.querySelectorAll("#ax-overlay-root [data-ax-overlay-backdrop]").length,
      activeScrollLocks: document.querySelectorAll("[data-scroll-lock]").length,
      shellInert: Boolean(shell?.hasAttribute("inert") || shell?.inert),
      rootPosition: root?.style?.position || "",
      rootOverflow: root?.style?.overflow || "",
      bodyOverflow: body?.style?.overflow || "",
    };
  });
}

function hasStaleOverlayState(result) {
  return (
    result.overlayShells > 0 ||
    result.overlayBackdrops > 0 ||
    result.activeScrollLocks > 0 ||
    result.shellInert ||
    result.rootPosition === "fixed" ||
    result.rootOverflow === "hidden" ||
    result.bodyOverflow === "hidden"
  );
}

async function assertNoStaleOverlayState(page, label = "overlay close") {
  try {
    await page.waitForFunction(
      () => {
        const shell = document.querySelector("#accrue-admin-shell");
        const root = document.documentElement;
        const body = document.body;
        const result = {
          overlayShells: document.querySelectorAll("#ax-overlay-root [data-ax-overlay-shell]").length,
          overlayBackdrops: document.querySelectorAll("#ax-overlay-root [data-ax-overlay-backdrop]").length,
          activeScrollLocks: document.querySelectorAll("[data-scroll-lock]").length,
          shellInert: Boolean(shell?.hasAttribute("inert") || shell?.inert),
          rootPosition: root?.style?.position || "",
          rootOverflow: root?.style?.overflow || "",
          bodyOverflow: body?.style?.overflow || "",
        };

        return (
          result.overlayShells === 0 &&
          result.overlayBackdrops === 0 &&
          result.activeScrollLocks === 0 &&
          !result.shellInert &&
          result.rootPosition !== "fixed" &&
          result.rootOverflow !== "hidden" &&
          result.bodyOverflow !== "hidden"
        );
      },
      null,
      { timeout: 5_000 }
    );
  } catch (_error) {
    const result = await currentOverlayState(page);

    throw new Error(`Phase 191 overlay assertion failed for ${label}: ${JSON.stringify(result)}`);
  }

  const result = await currentOverlayState(page);

  if (hasStaleOverlayState(result)) {
    throw new Error(`Phase 191 overlay assertion failed for ${label}: ${JSON.stringify(result)}`);
  }

  return result;
}

async function assertFloatingAdjacentToTrigger(page, trigger, panel, label = "floating panel") {
  const result = await page.evaluate(
    ({ triggerSelector, panelSelector }) => {
      const triggerElement = document.querySelector(triggerSelector);
      const panelElement = document.querySelector(panelSelector);

      if (!triggerElement || !panelElement) {
        return { found: false };
      }

      const triggerRect = triggerElement.getBoundingClientRect();
      const panelRect = panelElement.getBoundingClientRect();
      const verticalGap = Math.min(
        Math.abs(panelRect.top - triggerRect.bottom),
        Math.abs(triggerRect.top - panelRect.bottom)
      );
      const horizontalGap = Math.min(
        Math.abs(panelRect.left - triggerRect.right),
        Math.abs(triggerRect.left - panelRect.right)
      );
      const overlapsX = panelRect.left <= triggerRect.right && panelRect.right >= triggerRect.left;
      const overlapsY = panelRect.top <= triggerRect.bottom && panelRect.bottom >= triggerRect.top;

      return {
        found: true,
        adjacent: (overlapsX && verticalGap <= 16) || (overlapsY && horizontalGap <= 16),
        verticalGap,
        horizontalGap,
        overlapsX,
        overlapsY,
        transformOrigin: window.getComputedStyle(panelElement).transformOrigin,
        trigger: {
          left: triggerRect.left,
          top: triggerRect.top,
          right: triggerRect.right,
          bottom: triggerRect.bottom,
        },
        panel: {
          left: panelRect.left,
          top: panelRect.top,
          right: panelRect.right,
          bottom: panelRect.bottom,
        },
      };
    },
    {
      triggerSelector: typeof trigger === "string" ? trigger : await trigger.evaluate((node) => {
        node.dataset.phase191FloatingTrigger = "true";
        return "[data-phase191-floating-trigger='true']";
      }),
      panelSelector: typeof panel === "string" ? panel : await panel.evaluate((node) => {
        node.dataset.phase191FloatingPanel = "true";
        return "[data-phase191-floating-panel='true']";
      }),
    }
  );

  if (!result.found || !result.adjacent || !result.transformOrigin) {
    throw new Error(`Phase 191 floating assertion failed for ${label}: ${JSON.stringify(result)}`);
  }

  return result;
}

function phase191CoverageRows(defects = loadPhase191Defects()) {
  return defects.map((defect) => ({
    id: defect.id,
    severity: defect.severity,
    surface: defect.surface,
    state: defect.state,
    rubric_dimension: defect.rubric_dimension,
    direct_marker: defect.id,
    overlay_tags: defect.overlay_tags,
    normalized_overlay_tags: defect.overlay_tags.filter((tag) => OVERLAY_TAGS.includes(tag) || tag === "microcopy"),
    source_cell: defect.cell_id,
  }));
}

function validatePhase191ResumeInterruption(interruption, progressRows, expected) {
  const validSha256 = (value) => typeof value === "string" && /^[a-f0-9]{64}$/.test(value);
  const nonEmpty = (value) => typeof value === "string" && value.trim().length > 0;

  if (!interruption || interruption.schema_version !== 1 || interruption.status !== "interrupted") {
    throw new Error("resume interruption record schema or status is invalid");
  }
  if (!nonEmpty(expected?.runId) || interruption.run_id !== expected.runId) {
    throw new Error("resume interruption run ID is invalid");
  }
  if (!validSha256(expected?.inputSha256) || interruption.input_sha256 !== expected.inputSha256) {
    throw new Error("resume interruption input hash is invalid");
  }
  if (!nonEmpty(interruption.interruption_point) || !nonEmpty(interruption.interrupted_at)) {
    throw new Error("resume interruption metadata is invalid");
  }
  const interruptedAt = new Date(interruption.interrupted_at);
  if (Number.isNaN(interruptedAt.getTime()) || interruptedAt.toISOString() !== interruption.interrupted_at) {
    throw new Error("resume interruption timestamp is invalid");
  }

  const retainedIds = interruption.retained_capture_ids;
  const retainedHashes = interruption.retained_capture_sha256;
  if (!Array.isArray(retainedIds) || retainedIds.length === 0 || !retainedIds.every(nonEmpty) || new Set(retainedIds).size !== retainedIds.length) {
    throw new Error("resume interruption retained capture IDs are invalid");
  }
  if (!Array.isArray(retainedHashes) || retainedHashes.length !== retainedIds.length) {
    throw new Error("resume interruption retained capture hashes are invalid");
  }
  const interruptionHashes = retainedHashes.map((row) => {
    if (!row || !nonEmpty(row.id) || !validSha256(row.sha256)) {
      throw new Error("resume interruption retained capture hash row is invalid");
    }
    return { id: row.id, sha256: row.sha256 };
  }).sort((left, right) => left.id.localeCompare(right.id));
  if (new Set(interruptionHashes.map((row) => row.id)).size !== interruptionHashes.length) {
    throw new Error("resume interruption contains duplicate retained capture hashes");
  }

  if (!Array.isArray(progressRows) || progressRows.length === 0) {
    throw new Error("resume requires retained progress rows");
  }
  const progressHashes = progressRows.map((row) => {
    if (!row || !nonEmpty(row.id) || !nonEmpty(row.path) || !validSha256(row.sha256) || row.input_sha256 !== expected.inputSha256) {
      throw new Error("resume progress capture row is invalid");
    }
    return { id: row.id, sha256: row.sha256 };
  }).sort((left, right) => left.id.localeCompare(right.id));
  if (new Set(progressHashes.map((row) => row.id)).size !== progressHashes.length) {
    throw new Error("resume progress contains duplicate capture IDs");
  }

  const sortedRetainedIds = [...retainedIds].sort((left, right) => left.localeCompare(right));
  const sortedProgressIds = progressHashes.map((row) => row.id);
  if (JSON.stringify(sortedProgressIds) !== JSON.stringify(sortedRetainedIds)) {
    throw new Error("resume progress capture IDs differ from the retained interruption set");
  }
  if (JSON.stringify(progressHashes) !== JSON.stringify(interruptionHashes)) {
    throw new Error("resume progress ID/hash set differs from retained interruption hashes");
  }
  return true;
}

module.exports = {
  PHASE191_VIEWPORTS,
  PHASE191_STATES,
  loadPhase191Defects,
  phase191PageFlows,
  resolvePhase191Route,
  seedScenarioForSurface,
  setPhase191Theme,
  assertNoBodyFocus,
  assertFocusWithin,
  assertTopPointerTarget,
  assertScrollReachable,
  assertNoHorizontalClip,
  assertNoBodyFocusAfterNavigation,
  assertRouteFocusAndScroll,
  assertNoStaleOverlayState,
  assertFloatingAdjacentToTrigger,
  phase191CoverageRows,
  validatePhase191ResumeInterruption,
  normalizeTag,
  cellsForSurface,
};
