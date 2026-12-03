const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");

test.use({ trace: "off" });

async function captureWebhooksState(page, request, testInfo, { prefix, phase }) {
  const fixture = await seed(request, "phase191-matrix");
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light" });
  await login(page, "/billing/webhooks?status=failed%2Cdead&livemode=false");
  await page.waitForFunction(() => Boolean(window.liveSocket && window.liveSocket.isConnected()), null, { timeout: 15_000 });
  await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("failed,dead");

  const visibleRows = page.locator('[data-ax-list="webhooks"] tr[data-row-id]:visible, [data-ax-list="webhooks"] article[data-row-id]:visible');
  await expect(visibleRows).toHaveCount(1);
  await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.phase191_webhook_id));
  await expect(visibleRows.first().getByText("evt_e2e_phase191_dead")).toBeVisible();

  const repoRoot = path.resolve(__dirname, "..");
  const sourceFiles = [
    "lib/accrue_admin/live/webhooks_live.ex",
    "lib/accrue_admin/components/data_table.ex",
    "lib/accrue_admin/components/filter_chip_bar.ex",
    "assets/css/app.css",
  ];
  const sourceHashes = Object.fromEntries(sourceFiles.map((relativePath) => [
    relativePath,
    crypto.createHash("sha256").update(fs.readFileSync(path.join(repoRoot, relativePath))).digest("hex"),
  ]));
  const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim();
  const measurements = [];
  const captures = [];

  for (const theme of ["light", "dark"]) {
    for (const width of [1280, 320, 321]) {
      await page.emulateMedia({ colorScheme: theme });
      await page.setViewportSize({ width, height: 900 });
      await page.evaluate(() => document.fonts.ready);

      const geometry = await page.evaluate(() => {
        const rect = (element) => {
          if (!element) return null;
          const box = element.getBoundingClientRect();
          return { x: box.x, y: box.y, width: box.width, height: box.height };
        };
        const renderedRows = Array.from(document.querySelectorAll('[data-ax-list="webhooks"] tr[data-row-id], [data-ax-list="webhooks"] article[data-row-id]'))
          .filter((element) => {
            const style = getComputedStyle(element);
            const box = element.getBoundingClientRect();
            return style.display !== "none" && style.visibility !== "hidden" && box.width > 0 && box.height > 0;
          });
        const row = renderedRows[0];
        const rowRect = rect(row);
        const status = document.querySelector("#webhooks-filter-status");
        return {
          viewport: { width: window.innerWidth, height: window.innerHeight, devicePixelRatio: window.devicePixelRatio },
          document_scroll_width: document.documentElement.scrollWidth,
          filter_controls: {
            status: rect(status),
            status_options: status ? Array.from(status.options).map((option) => ({
              value: option.value,
              label: option.textContent.trim(),
              selected: option.selected,
              disabled: option.disabled,
            })) : [],
            type: rect(document.querySelector("#webhooks-filter-type")),
            livemode: rect(document.querySelector('[data-phase191-focus="filter-livemode"]')),
            reset: rect(document.querySelector('[data-role="filter-form"] [data-role="clear-filters"]')),
          },
          active_filter_chips: Array.from(document.querySelectorAll("[data-ax-filter-chips] [data-filter]"))
            .map((chip) => ({ key: chip.getAttribute("data-filter"), text: chip.textContent.trim() })),
          result: {
            row_count: renderedRows.length,
            row_id: row?.getAttribute("data-row-id") || null,
            row_rect: rowRect,
            row_intersects_viewport: Boolean(rowRect && rowRect.y < window.innerHeight && rowRect.y + rowRect.height > 0),
            row_fully_visible_in_viewport: Boolean(rowRect && rowRect.y >= 0 && rowRect.y + rowRect.height <= window.innerHeight),
          },
        };
      });

      expect(geometry.document_scroll_width).toBeLessThanOrEqual(width);
      expect(geometry.filter_controls.status.y).toBeLessThan(900);
      expect(geometry.filter_controls.type.y).toBeLessThan(900);
      expect(geometry.filter_controls.livemode.y).toBeLessThan(900);
      expect(geometry.result.row_count).toBe(1);
      expect(geometry.result.row_id).toBe(String(fixture.phase191_webhook_id));

      measurements.push({ theme, viewport: { width, height: 900 }, zoom: 1, geometry });
      const screenshotPath = testInfo.outputPath(`${prefix}-${theme}-${width}x900.png`);
      await page.screenshot({ path: screenshotPath, animations: "disabled" });
      captures.push({
        path: path.relative(repoRoot, screenshotPath),
        sha256: crypto.createHash("sha256").update(fs.readFileSync(screenshotPath)).digest("hex"),
        route: new URL(page.url()).pathname + new URL(page.url()).search,
        scenario: "phase191-matrix / Webhooks failed/dead queue with one dead delivery",
        fixture_webhook_id: String(fixture.phase191_webhook_id),
        viewport: { width, height: 900 },
        theme,
        zoom: 1,
        capture_mode: "viewport screenshot",
      });
    }
  }

  fs.writeFileSync(testInfo.outputPath(`${prefix}-manifest.json`), JSON.stringify({
    phase,
    source_revision: sourceRevision,
    source_sha256: sourceHashes,
    observations: measurements,
    captures,
    claim: "bounded viewport evidence; desktop images show the complete Webhooks toolbar and one row; narrow captures record the same controls and explicitly bound below-fold result visibility",
  }, null, 2) + "\n");
}

test.describe("Phase 257.3 Webhooks bounded evidence", () => {
  test.describe.configure({ timeout: 120_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.3 baseline Webhooks before preset history", async ({ page, request }, testInfo) => {
    await captureWebhooksState(page, request, testInfo, {
      prefix: "webhooks-before",
      phase: "before Webhooks preset/history edits",
    });
  });

  test("257.3 after Webhooks preset history", async ({ page, request }, testInfo) => {
    await captureWebhooksState(page, request, testInfo, {
      prefix: "webhooks-after",
      phase: "after Webhooks preset/history edits",
    });
  });
});
