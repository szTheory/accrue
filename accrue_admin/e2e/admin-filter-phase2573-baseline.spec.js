const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");

// Baseline capture is observational and does not need the interaction trace kept
// by admin-interactions.spec.js. Keeping it in a focused spec also lets the
// complete fixed-input capture finish without the trace recorder holding the
// browser worker open after its artifacts are written.
test.use({ trace: "off" });
test.describe.configure({ timeout: 180_000 });

async function reset(request) {
  const response = await request.post("/__e2e__/reset");
  expect(response.ok()).toBeTruthy();
}

async function seed(request, fixture) {
  const response = await request.post(`/__e2e__/seed/${fixture}`);
  expect(response.ok()).toBeTruthy();
  return response.json();
}

async function login(page, target = "/billing", scenario = null) {
  const scenarioParam = scenario ? `&scenario=${encodeURIComponent(scenario)}` : "";
  await page.goto(`/__e2e__/login?to=${encodeURIComponent(target)}${scenarioParam}`);
}

test.describe("Phase 257.3 Customer filter baseline", () => {
  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.3 baseline Customer: capture All and On file at the fixed review inputs", async ({ page, request }, testInfo) => {
    const phase191 = await seed(request, "phase191-matrix");
    const investigation = await seed(request, "customer-investigation");
    expect(investigation.customer_id).toBeTruthy();
    expect(investigation.organization?.slug).toBeTruthy();

    const repoRoot = path.resolve(__dirname, "..");
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repoRoot,
      encoding: "utf8",
    }).trim();
    const sourceFiles = [
      "lib/accrue_admin/data_table_nav.ex",
      "lib/accrue_admin/live/customers_live.ex",
      "assets/css/app.css",
    ];
    const sourceHashes = Object.fromEntries(
      sourceFiles.map((relativePath) => {
        const bytes = fs.readFileSync(path.join(repoRoot, relativePath));
        return [relativePath, crypto.createHash("sha256").update(bytes).digest("hex")];
      })
    );
    const captures = [];
    const widths = [1280, 320, 321];
    const themes = ["light", "dark"];
    const route = `/billing/customers?org=${encodeURIComponent(investigation.organization.slug)}`;

    for (const theme of themes) {
      await page.emulateMedia({ colorScheme: theme });

      for (const width of widths) {
        await page.setViewportSize({ width, height: 900 });
        await login(page, "/billing", "customer-investigation");
        await page.goto(route);
        await expect(page.locator("#main-content h1")).toHaveText("Find a customer");
        await expect(page.locator('[data-ax-list="customers"]')).toBeVisible();
        await expect(page).toHaveURL(route);
        await expect(page.locator('[name="owner_type"]')).toHaveCount(0);
        await page.evaluate(async () => {
          if (document.fonts) await document.fonts.ready;
          await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
        });

        expect(
          await page.locator("html").getAttribute("data-admin-profile"),
          "the baseline must use the Accrue Admin brand profile"
        ).toBe("accrue");
        expect(
          await page.locator("html").getAttribute("data-theme"),
          "the saved theme mode must remain System while media selects light/dark"
        ).toBe("system");
        const visibleResults = page.locator('[data-ax-list="customers"] [data-row-id]:visible');
        await expect(visibleResults).toHaveCount(1);
        await expect(visibleResults.first()).toHaveAttribute("data-row-id", String(investigation.customer_id));
        await expect(page.locator('[name="has_default_payment_method"][value="true"]')).toBeAttached();

        for (const state of ["all", "on-file"]) {
          if (state === "on-file") {
            await page.getByText(/^On file \(1\)$/).click();
            await expect(page).toHaveURL(/has_default_payment_method=true/);
            await expect(page.locator('[name="has_default_payment_method"][value="true"]')).toBeChecked();
            await expect(visibleResults).toHaveCount(1);
            await expect(visibleResults.first()).toHaveAttribute("data-row-id", String(investigation.customer_id));
          }

          await page.evaluate(async () => {
            if (document.fonts) await document.fonts.ready;
            await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
          });
          const imagePath = testInfo.outputPath(`customer-${state}-${theme}-${width}x900.png`);
          await page.screenshot({ path: imagePath, fullPage: true });
          const imageHash = crypto.createHash("sha256").update(fs.readFileSync(imagePath)).digest("hex");
          const anchors = await page.evaluate(() => {
            const selectors = {
              search: "#customers-filter-q",
              payment_method: ".ax-segmented:has([name='has_default_payment_method'])",
              results: ".ax-data-table-list-status",
              result_count: "[data-ax-result-count]",
              reset: "[data-role='clear-filters']",
              first_result: "[data-ax-list='customers'] [data-row-id]",
            };
            return Object.fromEntries(
              Object.entries(selectors).map(([name, selector]) => {
                const elements = [...document.querySelectorAll(selector)];
                const element = name === "first_result"
                  ? elements.find((candidate) => {
                    const rect = candidate.getBoundingClientRect();
                    return rect.width > 0 && rect.height > 0;
                  })
                  : elements[0];
                if (!element) return [name, null];
                const rect = element.getBoundingClientRect();
                return [name, {
                  x: rect.x,
                  y: rect.y,
                  width: rect.width,
                  height: rect.height,
                }];
              })
            );
          });
          captures.push({
            path: path.relative(repoRoot, imagePath),
            sha256: imageHash,
            route: new URL(page.url()).pathname + new URL(page.url()).search,
            scenario: "customer-investigation / scoped Northstar Research billing customer",
            state,
            viewport: { width, height: 900 },
            theme,
            saved_theme: "system",
            zoom: 1,
            fixture_customer_id: String(investigation.customer_id),
            phase191_fixture_customer_id: String(phase191.customer_id),
            anchors,
            claim: "observation-only baseline; no behavior or design pass claimed",
          });
        }
      }
    }

    const manifestPath = testInfo.outputPath("customer-baseline-manifest.json");
    fs.writeFileSync(
      manifestPath,
      JSON.stringify({ source_revision: sourceRevision, source_sha256: sourceHashes, captures }, null, 2) + "\n"
    );
    expect(captures).toHaveLength(12);
  });
});

test.describe("Phase 257.3 Subscription toolbar baseline", () => {
  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.3 baseline Subscription: capture closed and open Filters at the fixed review inputs", async ({ page, request }, testInfo) => {
    const fixture = await seed(request, "phase191-matrix");
    expect(fixture.at_risk_sub_id).toBeTruthy();

    const repoRoot = path.resolve(__dirname, "..");
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repoRoot,
      encoding: "utf8",
    }).trim();
    const sourceFiles = [
      "lib/accrue_admin/components/data_table.ex",
      "lib/accrue_admin/data_table_nav.ex",
      "lib/accrue_admin/live/subscriptions_live.ex",
      "assets/css/app.css",
      "priv/static/accrue_admin.css",
      "assets/css/theme.css",
      "assets/js/hooks/preserve_disclosure.js",
      "test/support/e2e_fixtures.ex",
      "e2e/admin-filter-phase2573-baseline.spec.js",
    ];
    const sourceHashes = Object.fromEntries(
      sourceFiles.map((relativePath) => {
        const bytes = fs.readFileSync(path.join(repoRoot, relativePath));
        return [relativePath, crypto.createHash("sha256").update(bytes).digest("hex")];
      })
    );
    const captures = [];
    const widths = [1280, 320, 321];
    const themes = ["light", "dark"];
    const route = "/billing/subscriptions";

    for (const theme of themes) {
      await page.emulateMedia({ colorScheme: theme });

      for (const width of widths) {
        await page.setViewportSize({ width, height: 900 });
        await login(page, route);
        await expect(page.locator('[data-ax-list="subscriptions"]')).toBeVisible();
        await expect(page.locator(`[data-ax-list="subscriptions"] [data-row-id="${fixture.at_risk_sub_id}"]:visible`)).toBeVisible();
        await expect(page.locator("#subscriptions-filter-q")).toBeVisible();
        await expect(page.locator("#subscriptions-filter-customer_id")).toHaveCount(1);
        await expect(page.locator("#subscriptions-filter-status-picker")).toBeVisible();
        await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("past_due,canceling");
        await page.evaluate(async () => {
          if (document.fonts) await document.fonts.ready;
          await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
        });

        expect(
          await page.locator("html").getAttribute("data-admin-profile"),
          "the baseline must use the Accrue Admin brand profile"
        ).toBe("accrue");
        expect(
          await page.locator("html").getAttribute("data-theme"),
          "the saved theme mode must remain System while media selects light/dark"
        ).toBe("system");

        for (const state of ["closed", "open"]) {
          const disclosure = page.locator(".ax-data-table-filter-disclosure").first();
          if (state === "open") {
            await disclosure.locator(":scope > summary").click();
            await expect(disclosure).toHaveAttribute("open", "");
            await expect(page.locator("#subscriptions-filter-customer_id")).toBeVisible();
          } else {
            await expect(disclosure).not.toHaveAttribute("open", "");
          }

          await page.evaluate(async () => {
            if (document.fonts) await document.fonts.ready;
            await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
          });
          const imagePath = testInfo.outputPath(`subscription-toolbar-${state}-${theme}-${width}x900.png`);
          await page.screenshot({ path: imagePath, fullPage: true });
          const imageHash = crypto.createHash("sha256").update(fs.readFileSync(imagePath)).digest("hex");
          const observation = await page.evaluate(() => {
            const selectors = {
              search: "#subscriptions-filter-q",
              status: "#subscriptions-filter-status-picker > summary",
              customer_id: "#subscriptions-filter-customer_id",
              primary_form: ".ax-data-table-filters",
              disclosure: ".ax-data-table-filter-disclosure",
              first_result: "[data-ax-list='subscriptions'] [data-row-id]",
            };
            const box = (element) => {
              if (!element) return null;
              const rect = element.getBoundingClientRect();
              return { x: rect.x, y: rect.y, width: rect.width, height: rect.height };
            };
            const style = (element) => {
              if (!element) return null;
              const computed = getComputedStyle(element);
              return {
                background_color: computed.backgroundColor,
                color: computed.color,
                border_color: computed.borderColor,
                border_width: computed.borderWidth,
                min_height: computed.minHeight,
                padding: computed.padding,
                font_family: computed.fontFamily,
                box_sizing: computed.boxSizing,
              };
            };
            const elements = Object.fromEntries(
              Object.entries(selectors).map(([name, selector]) => {
                const element = document.querySelector(selector);
                return [name, { box: box(element), style: style(element) }];
              })
            );
            return {
              elements,
              status_picker_open: document.querySelector("#subscriptions-filter-status-picker")?.open ?? null,
              secondary_disclosure_open: document.querySelector(".ax-data-table-filter-disclosure")?.open ?? null,
              theme_tokens: {
                base: getComputedStyle(document.documentElement).getPropertyValue("--ax-base").trim(),
                elevated: getComputedStyle(document.documentElement).getPropertyValue("--ax-elevated").trim(),
                border: getComputedStyle(document.documentElement).getPropertyValue("--ax-border").trim(),
                primary: getComputedStyle(document.documentElement).getPropertyValue("--ax-primary").trim(),
              },
            };
          });
          captures.push({
            path: path.relative(repoRoot, imagePath),
            sha256: imageHash,
            route: new URL(page.url()).pathname + new URL(page.url()).search,
            scenario: "phase191-matrix / at-risk past-due Subscription and its Customer ID filter",
            state,
            viewport: { width, height: 900 },
            theme,
            saved_theme: "system",
            zoom: 1,
            fixture_subscription_id: String(fixture.at_risk_sub_id),
            fixture_customer_id: String(fixture.customer_id),
            observation,
            claim: "observation-only baseline; no behavior or design pass claimed",
          });
        }
      }
    }

    const manifestPath = testInfo.outputPath("subscription-toolbar-baseline-manifest.json");
    fs.writeFileSync(
      manifestPath,
      JSON.stringify({ source_revision: sourceRevision, source_sha256: sourceHashes, captures }, null, 2) + "\n"
    );
    expect(captures).toHaveLength(12);
  });
});

test.describe("Phase 257.3 Customer result stability", () => {
  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.3 filter Customer: keeps primary and result anchors stable when choosing All", async ({ page, request }, testInfo) => {
    const phase191 = await seed(request, "phase191-matrix");
    const investigation = await seed(request, "customer-investigation");
    const repoRoot = path.resolve(__dirname, "..");
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repoRoot,
      encoding: "utf8",
    }).trim();
    const sourceFiles = [
      "lib/accrue_admin/data_table_nav.ex",
      "lib/accrue_admin/live/customers_live.ex",
      "assets/css/app.css",
    ];
    const sourceHashes = Object.fromEntries(
      sourceFiles.map((relativePath) => {
        const bytes = fs.readFileSync(path.join(repoRoot, relativePath));
        return [relativePath, crypto.createHash("sha256").update(bytes).digest("hex")];
      })
    );
    const captures = [];
    const manifestPath = testInfo.outputPath("customer-filter-anchor-manifest.json");
    const route = `/billing/customers?org=${encodeURIComponent(investigation.organization.slug)}`;
    const widths = [1280, 320, 321];
    const themes = ["light", "dark"];
    const stableAnchors = ["search", "payment_method", "results", "result_count", "first_result"];

    const capture = async (theme, width, state) => {
      await page.evaluate(async () => {
        if (document.fonts) await document.fonts.ready;
        await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
      });
      const imagePath = testInfo.outputPath(`customer-filter-${state}-${theme}-${width}x900.png`);
      await page.screenshot({ path: imagePath, fullPage: true });
      const imageHash = crypto.createHash("sha256").update(fs.readFileSync(imagePath)).digest("hex");
      const anchors = await page.evaluate(() => {
        const selectors = {
          search: "#customers-filter-q",
          payment_method: ".ax-segmented:has([name='has_default_payment_method'])",
          results: ".ax-data-table-list-status",
          result_count: "[data-ax-result-count]",
          first_result: "[data-ax-list='customers'] [data-row-id]",
        };
        return Object.fromEntries(
          Object.entries(selectors).map(([name, selector]) => {
            const elements = [...document.querySelectorAll(selector)];
            const element = name === "first_result"
              ? elements.find((candidate) => {
                const rect = candidate.getBoundingClientRect();
                return rect.width > 0 && rect.height > 0;
              })
              : elements[0];
            if (!element) return [name, null];
            const rect = element.getBoundingClientRect();
            return [name, { x: rect.x, y: rect.y, width: rect.width, height: rect.height }];
          })
        );
      });
      captures.push({
        path: path.relative(repoRoot, imagePath),
        sha256: imageHash,
        route: new URL(page.url()).pathname + new URL(page.url()).search,
        scenario: "customer-investigation / scoped Northstar Research billing customer",
        fixture_customer_id: String(investigation.customer_id),
        phase191_fixture_customer_id: String(phase191.customer_id),
        state,
        viewport: { width, height: 900 },
        theme,
        saved_theme: "system",
        zoom: 1,
        anchors,
      });
      fs.writeFileSync(
        manifestPath,
        JSON.stringify({ source_revision: sourceRevision, source_sha256: sourceHashes, captures }, null, 2) + "\n"
      );
      return anchors;
    };

    for (const theme of themes) {
      await page.emulateMedia({ colorScheme: theme });
      for (const width of widths) {
        await page.setViewportSize({ width, height: 900 });
        await login(page, "/billing", "customer-investigation");
        await page.goto(route);
        expect(await page.locator("html").getAttribute("data-admin-profile")).toBe("accrue");
        await expect(page.locator(".ax-active-org-name")).toHaveText("Northstar Research");
        const visibleRows = page.locator('[data-ax-list="customers"] [data-row-id]:visible');
        await expect(visibleRows).toHaveCount(1);
        await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(investigation.customer_id));
        await expect(page.locator("[data-ax-result-count]")).toHaveCount(1);

        const allAnchors = await capture(theme, width, "all");

        await page.getByText(/^On file \(1\)$/).click();
        await expect.poll(() => new URL(page.url()).searchParams.get("has_default_payment_method")).toBe("true");
        await expect(page.getByRole("radio", { name: /^On file/ })).toBeChecked();
        await expect(page.locator("[data-ax-result-count]")).toHaveCount(1);
        await expect(page.locator("[data-role='clear-filters']")).toHaveCount(0);
        await expect(visibleRows).toHaveCount(1);
        await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(investigation.customer_id));
        const onFileAnchors = await capture(theme, width, "on-file");

        await page.getByRole("radiogroup", { name: "Default payment method" })
          .getByText("All", { exact: true }).click();
        await expect(page).toHaveURL(route);
        await expect(page.getByRole("radio", { name: /^All/ })).toBeChecked();
        await expect(page.locator("[data-ax-result-count]")).toHaveCount(1);
        await expect(page.locator("[data-role='clear-filters']")).toHaveCount(0);
        await expect(visibleRows).toHaveCount(1);
        await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(investigation.customer_id));
        const returnedAnchors = await capture(theme, width, "back-to-all");

        for (const anchor of stableAnchors) {
          for (const state of ["on-file", "back-to-all"]) {
            for (const coordinate of ["x", "y", "width", "height"]) {
              expect(
                Math.abs(allAnchors[anchor][coordinate] - (state === "on-file" ? onFileAnchors : returnedAnchors)[anchor][coordinate]),
                `${theme} ${width}px ${anchor}.${coordinate} changed between All and ${state}`
              ).toBeLessThanOrEqual(1);
            }
          }
        }
      }
    }

    expect(captures).toHaveLength(18);
  });
});
