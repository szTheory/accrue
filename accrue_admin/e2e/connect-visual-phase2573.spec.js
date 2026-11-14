const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");

// Keep this bounded capture separate from the traced interaction suite. The six
// screenshots and source-bound geometry manifest are the durable evidence here.
test.use({ trace: "off" });

test.describe("Phase 257.3 Connect grouped toolbar evidence", () => {
  test.describe.configure({ timeout: 120_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.3 filter Connect: captures grouped toolbar geometry", async ({ page, request }, testInfo) => {
    const fixture = await seed(request, "phase191-matrix");
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light" });
    await login(page, "/billing/connect");
    await page.waitForFunction(() => Boolean(window.liveSocket && window.liveSocket.isConnected()), null, { timeout: 15_000 });
    await expect.poll(() => new URL(page.url()).searchParams.get("needs_attention")).toBe("true");

    const visibleRows = page.locator('[data-ax-list="connect-accounts"] [data-row-id]:visible');
    await expect(visibleRows).toHaveCount(1);
    await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.phase191_connect_account_id));

    const repoRoot = path.resolve(__dirname, "..");
    const sourceFiles = [
      "lib/accrue_admin/live/connect_accounts_live.ex",
      "lib/accrue_admin/components/data_table.ex",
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
          const renderedRows = Array.from(document.querySelectorAll('[data-ax-list="connect-accounts"] [data-row-id]'))
            .filter((element) => {
              const style = getComputedStyle(element);
              const box = element.getBoundingClientRect();
              return style.display !== "none" && style.visibility !== "hidden" && box.width > 0 && box.height > 0;
            });
          const row = renderedRows[0];
          const rowRect = rect(row);
          return {
            viewport: { width: window.innerWidth, height: window.innerHeight, devicePixelRatio: window.devicePixelRatio },
            document_scroll_width: document.documentElement.scrollWidth,
            search_label: document.querySelector('label[for="connect-accounts-filter-q"]')?.innerText?.trim() || null,
            controls: {
              search: rect(document.querySelector("#connect-accounts-filter-q")),
              type: rect(document.querySelector("#connect-accounts-filter-type")),
              secondary_summary: rect(document.querySelector("#connect-accounts-filter-secondary summary")),
              charges: rect(document.querySelector("#connect-accounts-filter-charges_enabled")),
              payouts: rect(document.querySelector("#connect-accounts-filter-payouts_enabled")),
              submitted: rect(document.querySelector("#connect-accounts-filter-details_submitted")),
              authorization: rect(document.querySelector("#connect-accounts-filter-deauthorized")),
              reset: rect(document.querySelector('[data-role="filter-form"] [data-role="clear-filters"]')),
            },
            result: {
              row_count: renderedRows.length,
              row_id: row?.getAttribute("data-row-id") || null,
              row_rect: rowRect,
              row_intersects_viewport: Boolean(rowRect && rowRect.y < window.innerHeight && rowRect.y + rowRect.height > 0),
              row_fully_visible_in_viewport: Boolean(rowRect && rowRect.y >= 0 && rowRect.y + rowRect.height <= window.innerHeight),
            },
          };
        });

        expect(geometry.search_label).toBe("Search connected accounts");
        expect(geometry.document_scroll_width).toBeLessThanOrEqual(width);
        expect(geometry.controls.search.y).toBeLessThan(900);
        expect(geometry.controls.type.y).toBeLessThan(900);
        expect(geometry.controls.secondary_summary.y).toBeLessThan(900);
        expect(geometry.controls.reset.y).toBeLessThan(900);
        expect(geometry.result.row_count).toBe(1);
        expect(geometry.result.row_id).toBe(String(fixture.phase191_connect_account_id));
        for (const [left, right] of [
          [geometry.controls.search, geometry.controls.type],
          [geometry.controls.search, geometry.controls.reset],
          [geometry.controls.type, geometry.controls.reset],
        ]) {
          const overlaps = left.x < right.x + right.width && right.x < left.x + left.width &&
            left.y < right.y + right.height && right.y < left.y + left.height;
          expect(overlaps).toBe(false);
        }

        measurements.push({ theme, viewport: { width, height: 900 }, zoom: 1, geometry });
        const screenshotPath = testInfo.outputPath(`connect-after-${theme}-${width}x900.png`);
        await page.screenshot({ path: screenshotPath, animations: "disabled" });
        captures.push({
          path: path.relative(repoRoot, screenshotPath),
          sha256: crypto.createHash("sha256").update(fs.readFileSync(screenshotPath)).digest("hex"),
          route: new URL(page.url()).pathname + new URL(page.url()).search,
          scenario: "phase191-matrix / Connect Needs attention queue with one attention account",
          fixture_connect_account_id: String(fixture.phase191_connect_account_id),
          viewport: { width, height: 900 },
          theme,
          zoom: 1,
          capture_mode: "viewport screenshot",
        });
      }
    }

    fs.writeFileSync(testInfo.outputPath("connect-after-manifest.json"), JSON.stringify({
      source_revision: sourceRevision,
      source_sha256: sourceHashes,
      observations: measurements,
      captures,
      claim: "matched bounded viewport evidence; 1280 captures show the whole toolbar and result; narrow captures show no horizontal overflow and record partial/below-fold result visibility explicitly",
    }, null, 2) + "\n");
  });
});
