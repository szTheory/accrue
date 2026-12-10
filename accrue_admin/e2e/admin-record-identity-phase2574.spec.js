const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { discoverStorybookStoryUrls } = require("./phase200-storybook-helpers");

const REPO_ROOT = path.resolve(__dirname, "../..");
const CAPTURE_ROOT = path.join(
  REPO_ROOT,
  ".planning/phases/257.4-record-identity-and-copy-affordances/identity-captures"
);
const INVOICE_ENTRY = "screen.invoice.detail";
const INVOICE_STORY_ROUTE = "/billing/dev/storybook/pages/billing_records";
const INVOICE_CASE_ID =
  "billing-records::screen.invoice.detail::boundary::light::embedded-320";
const PAYMENT_ENTRY = "screen.payment.collection";
const PAYMENT_CASE_ID =
  "billing-records::screen.payment.collection::duplicate_labels::light::viewport-1280";
const PAYMENT_DUPLICATE_ROWS = [
  {
    id: "1ccf269a-1c2c-4824-819c-ca3b29e693f5",
    processor_id: "ch_T5nR8kM2pV6qL9",
    amount: "$126.40",
    email: "billing@riverside-dental.example",
  },
  {
    id: "1d9392b9-fae0-4ed6-9464-3e87f8957348",
    processor_id: "ch_duplicate_customer_label",
    amount: "$50.00",
    email: "accounts@riverside-labs.example",
  },
];
const CONNECT_ENTRY = "screen.connected-account.detail";
const CONNECT_STORY_ROUTE = "/billing/dev/storybook/pages/connected_accounts";
const CONNECT_CASE_ID =
  "connected-accounts::screen.connected-account.detail::long_content::light::viewport-1280";
const CONNECT_LOCAL_ACCOUNT_ID = "6f0aa424-1b70-4af8-ba7c-ff432b14de6d";
const CONNECT_LONG_ACCOUNT_ID =
  "acct_<script>phase256-connected-account" + "顧客🧾-".repeat(8) + "</script>";

test.use({ trace: "off" });

test.describe("Phase 257.4 record identity", () => {
  test.describe.configure({ timeout: 120_000 });

  test("257.4 identity Invoice boundary stays readable in an embedded 320px shell", async (
    { page, request },
    testInfo
  ) => {
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });

    const seedResponse = await request.post("/__e2e__/seed/admin-catalog-storybook");
    expect(seedResponse.status(), "the static catalog fixture should seed successfully").toBe(200);

    const storyUrls = await discoverStorybookStoryUrls(page, {
      rootPath: "/billing/dev/storybook",
      loginPath: "/__e2e__/login",
    });
    const storyRoute = storyUrls.find(
      (route) => new URL(route, page.url()).pathname.replace(/\/$/, "") === INVOICE_STORY_ROUTE
    );
    expect(storyRoute, "native Storybook exposes the billing-records page").toBeTruthy();

    const targetRoute = await openCatalogPair(page, storyRoute, INVOICE_ENTRY, "boundary");
    const sandbox = page.locator("#psb-story-live .psb-sandbox.accrue-admin").first();
    const marker = sandbox.locator(
      `[data-catalog-entry="${INVOICE_ENTRY}"][data-catalog-state="boundary"]`
    );
    await expect(marker, "the exact Invoice boundary state is visible").toBeVisible();

    await page.evaluate(() => document.fonts.ready);
    await sandbox.evaluate((element) => {
      element.style.inlineSize = "320px";
      element.style.maxInlineSize = "320px";
      element.style.boxSizing = "border-box";
      element.style.marginInlineStart = "0";
    });
    await expect.poll(() => sandbox.evaluate((element) => element.getBoundingClientRect().width)).toBe(320);

    const geometry = await page.evaluate(() => {
      const sandbox = document.querySelector("#psb-story-live .psb-sandbox.accrue-admin");
      const shellHost = sandbox?.querySelector(".ax-shell-host");
      const shell = sandbox?.querySelector(".ax-shell");
      const page = shell?.querySelector(".ax-page");
      const sidebar = shell?.querySelector(".ax-sidebar");
      const menu = shell?.querySelector(".ax-icon-button");
      const org = shell?.querySelector(".ax-active-org-name");
      const breadcrumb = page?.querySelector(".ax-breadcrumbs-current");
      const title = page?.querySelector("h1");
      const rect = (element) => {
        if (!element) return null;
        const bounds = element.getBoundingClientRect();
        return {
          x: bounds.x,
          y: bounds.y,
          width: bounds.width,
          height: bounds.height,
          display: getComputedStyle(element).display,
        };
      };
      const textBounds = (element) => {
        if (!element) return null;
        const range = document.createRange();
        range.selectNodeContents(element);
        return [...range.getClientRects()].map((bounds) => ({
          x: bounds.x,
          y: bounds.y,
          width: bounds.width,
          height: bounds.height,
        }));
      };
      const shellHostStyle = shellHost ? getComputedStyle(shellHost) : null;
      let probeSidebarDisplay = null;
      if (shell) {
        const probe = document.createElement("div");
        probe.className = "ax-sidebar";
        probe.setAttribute("data-phase2574-container-probe", "");
        shell.append(probe);
        probeSidebarDisplay = getComputedStyle(probe).display;
        probe.remove();
      }
      const stylesheetRules = [...document.styleSheets].map((sheet) => {
        let hostContainerQuery = false;
        try {
          const visit = (rules) => {
            for (const rule of rules) {
              if (rule.cssText?.includes("ax-shell-host")) hostContainerQuery = true;
              if (rule.cssRules) visit(rule.cssRules);
            }
          };
          visit(sheet.cssRules);
        } catch {
          // Cross-origin sheets are reported by URL without inspecting their rules.
        }
        return { href: sheet.href, host_container_query: hostContainerQuery };
      });
      return {
        viewport: { width: innerWidth, height: innerHeight, device_pixel_ratio: devicePixelRatio },
        zoom: window.visualViewport?.scale || 1,
        sandbox: rect(sandbox),
        workbench_card: rect(sandbox?.parentElement),
        shell_host: {
          ...rect(shellHost),
          inline_size: shellHostStyle?.inlineSize || null,
          container_name: shellHostStyle?.containerName || null,
          container_type: shellHostStyle?.containerType || null,
        },
        shell: rect(shell),
        shell_grid_template_columns: shell ? getComputedStyle(shell).gridTemplateColumns : null,
        probe_sidebar_display: probeSidebarDisplay,
        storybook_stylesheets: stylesheetRules,
        page: rect(page),
        sidebar: rect(sidebar),
        menu: rect(menu),
        organization_text: org?.innerText || null,
        organization_bounds: rect(org),
        organization_text_fragments: textBounds(org),
        breadcrumb_text: breadcrumb?.innerText || null,
        breadcrumb_bounds: rect(breadcrumb),
        breadcrumb_text_fragments: textBounds(breadcrumb),
        title_text: title?.innerText || null,
        title_bounds: rect(title),
      };
    });

    console.log(
      "[phase2574-invoice-shell-diagnostic]",
      JSON.stringify({
        shell_host: geometry.shell_host,
        shell_grid_template_columns: geometry.shell_grid_template_columns,
        sidebar_display: geometry.sidebar?.display,
        probe_sidebar_display: geometry.probe_sidebar_display,
        storybook_stylesheets: geometry.storybook_stylesheets,
      })
    );

    expect(geometry.viewport.width).toBe(1280);
    expect(geometry.sandbox.width).toBe(320);
    expect(geometry.shell?.width, "the production AppShell fills the embedded host width").toBe(320);

    const captureDirectory = path.join(CAPTURE_ROOT, "task1-invoice-before");
    fs.mkdirSync(captureDirectory, { recursive: true });
    const imagePath = path.join(captureDirectory, "invoice-boundary-light-embedded-320.png");
    const manifestPath = path.join(captureDirectory, "manifest.json");

    const sourcePaths = [
      "accrue_admin/assets/css/app.css",
      "accrue_admin/lib/accrue_admin/components/app_shell.ex",
      "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
      "accrue_admin/e2e/admin-record-identity-phase2574.spec.js",
      "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    ];
    const sha256 = (filePath) =>
      crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: REPO_ROOT,
      encoding: "utf8",
    }).trim();
    if (!fs.existsSync(imagePath) && !fs.existsSync(manifestPath)) {
      await page.screenshot({ path: imagePath, fullPage: true, animations: "disabled" });
      const manifest = {
        phase: "257.4-03",
        side: "before",
        case_id: INVOICE_CASE_ID,
        finding_id: "billing-records::BR-EXCEPTION-INVOICE-DETAIL-CORE-02",
        source_revision: sourceRevision,
        source_sha256: Object.fromEntries(
          sourcePaths.map((sourcePath) => [sourcePath, sha256(path.join(REPO_ROOT, sourcePath))])
        ),
        capture: {
          path: path.relative(REPO_ROOT, imagePath),
          sha256: sha256(imagePath),
          route: targetRoute,
          entry_id: INVOICE_ENTRY,
          state: "boundary",
          fixture: "admin-catalog-storybook static Invoice boundary fixture",
          viewport: geometry.viewport,
          container_width: 320,
          theme: "light",
          zoom: geometry.zoom,
          brand_profile: "accrue",
          geometry,
        },
        claim_limits: [
          "This static Storybook fixture does not establish mounted authorization or provider outcomes.",
          "Automated rendering does not measure operator comprehension or adopter fit.",
        ],
        captured_from_test_output: path.relative(REPO_ROOT, testInfo.outputDir),
      };
      fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, { flag: "wx" });
    } else {
      if (!fs.existsSync(imagePath) || !fs.existsSync(manifestPath)) {
        throw new Error("The existing baseline image and its manifest must both be present.");
      }
      const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
      expect(manifest.case_id).toBe(INVOICE_CASE_ID);
      expect(manifest.side).toBe("before");
      expect(manifest.capture.route).toBe(targetRoute);
      expect(manifest.capture.container_width).toBe(320);
      expect(manifest.capture.theme).toBe("light");
      expect(sha256(imagePath)).toBe(manifest.capture.sha256);
    }

    const regionDirectory = path.join(captureDirectory, "regions");
    fs.mkdirSync(regionDirectory, { recursive: true });
    const regionImagePath = path.join(regionDirectory, "invoice-boundary-shell-light-embedded-320.png");
    const regionManifestPath = path.join(regionDirectory, "manifest.json");
    if (!fs.existsSync(regionImagePath) && !fs.existsSync(regionManifestPath)) {
      await sandbox.locator(".ax-shell").screenshot({ path: regionImagePath, animations: "disabled" });
      const regionManifest = {
        phase: "257.4-03",
        side: "before",
        case_id: INVOICE_CASE_ID,
        finding_id: "billing-records::BR-EXCEPTION-INVOICE-DETAIL-CORE-02",
        source_revision: sourceRevision,
        source_sha256: Object.fromEntries(
          sourcePaths.map((sourcePath) => [sourcePath, sha256(path.join(REPO_ROOT, sourcePath))])
        ),
        capture: {
          path: path.relative(REPO_ROOT, regionImagePath),
          sha256: sha256(regionImagePath),
          region: "production .ax-shell, including actual .ax-page and navigation rail",
          route: targetRoute,
          entry_id: INVOICE_ENTRY,
          state: "boundary",
          fixture: "admin-catalog-storybook static Invoice boundary fixture",
          viewport: geometry.viewport,
          container_width: 320,
          theme: "light",
          zoom: geometry.zoom,
          brand_profile: "accrue",
          geometry,
        },
        claim_limits: [
          "This static Storybook fixture does not establish mounted authorization or provider outcomes.",
          "Automated rendering does not measure operator comprehension or adopter fit.",
        ],
      };
      fs.writeFileSync(regionManifestPath, `${JSON.stringify(regionManifest, null, 2)}\n`, {
        flag: "wx",
      });
    } else {
      if (!fs.existsSync(regionImagePath) || !fs.existsSync(regionManifestPath)) {
        throw new Error("The existing shell-region image and its manifest must both be present.");
      }
      const manifest = JSON.parse(fs.readFileSync(regionManifestPath, "utf8"));
      expect(manifest.case_id).toBe(INVOICE_CASE_ID);
      expect(manifest.side).toBe("before");
      expect(manifest.capture.route).toBe(targetRoute);
      expect(manifest.capture.container_width).toBe(320);
      expect(manifest.capture.theme).toBe("light");
      expect(sha256(regionImagePath)).toBe(manifest.capture.sha256);
    }

    const focusedSide = geometry.sidebar?.display === "none" ? "after" : "before";
    const focusedCaptureDirectory = path.join(
      CAPTURE_ROOT,
      `task1-invoice-${focusedSide}`,
      "regions"
    );
    fs.mkdirSync(focusedCaptureDirectory, { recursive: true });
    const focusedImagePath = path.join(
      focusedCaptureDirectory,
      "invoice-identity-overflow-view-light-embedded-320x900.png"
    );
    const focusedManifestPath = path.join(
      focusedCaptureDirectory,
      "invoice-identity-overflow-view-light-embedded-320x900.manifest.json"
    );
    if (!fs.existsSync(focusedImagePath) && !fs.existsSync(focusedManifestPath)) {
      const desiredTitleY = 600;
      const focusedGeometry = await page.evaluate((titleY) => {
        const shell = document.querySelector("#psb-story-live .psb-sandbox.accrue-admin .ax-shell");
        const org = shell?.querySelector(".ax-active-org-name");
        const title = shell?.querySelector(".ax-page h1");
        title?.scrollIntoView({ block: "center", inline: "nearest" });
        const scrollContainers = [];
        for (let element = title?.parentElement; element; element = element.parentElement) {
          if (element.scrollHeight > element.clientHeight + 1) scrollContainers.push(element);
        }
        if (document.scrollingElement && !scrollContainers.includes(document.scrollingElement)) {
          scrollContainers.push(document.scrollingElement);
        }
        for (const element of scrollContainers) {
          const before = title?.getBoundingClientRect().y;
          if (before == null || Math.abs(before - titleY) < 1) break;
          const previousScrollTop = element.scrollTop;
          element.scrollTop += before - titleY;
          const after = title?.getBoundingClientRect().y;
          if (previousScrollTop === element.scrollTop && Math.abs(after - before) < 1) continue;
          if (Math.abs(after - titleY) < 1) break;
        }
        const rect = (element) => {
          if (!element) return null;
          const bounds = element.getBoundingClientRect();
          return {
            x: bounds.x,
            y: bounds.y,
            width: bounds.width,
            height: bounds.height,
            text: element.innerText,
          };
        };
        return {
          scroll_y: window.scrollY,
          scroll_containers: scrollContainers.map((element) => ({
            tag: element.tagName.toLowerCase(),
            id: element.id,
            class_name: typeof element.className === "string" ? element.className : "",
            scroll_top: element.scrollTop,
            client_height: element.clientHeight,
            scroll_height: element.scrollHeight,
          })),
          shell: rect(shell),
          organization: rect(org),
          title: rect(title),
        };
      }, desiredTitleY);
      expect(focusedGeometry.organization?.y).toBeGreaterThanOrEqual(0);
      expect(focusedGeometry.title?.y).toBeGreaterThanOrEqual(0);
      expect(focusedGeometry.title?.y + focusedGeometry.title?.height).toBeLessThanOrEqual(900);
      await page.screenshot({
        path: focusedImagePath,
        clip: { x: geometry.shell.x, y: 0, width: 320, height: 900 },
        animations: "disabled",
      });
      const focusedManifest = {
        phase: "257.4-03",
        side: focusedSide,
        case_id: INVOICE_CASE_ID,
        finding_id: "billing-records::BR-EXCEPTION-INVOICE-DETAIL-CORE-02",
        source_revision: sourceRevision,
        source_sha256: Object.fromEntries(
          sourcePaths.map((sourcePath) => [sourcePath, sha256(path.join(REPO_ROOT, sourcePath))])
        ),
        capture: {
          path: path.relative(REPO_ROOT, focusedImagePath),
          sha256: sha256(focusedImagePath),
          region: "320px-wide viewport crop of the production embedded AppShell",
          clip: { x: geometry.shell.x, y: 0, width: 320, height: 900 },
          visible_geometry: focusedGeometry,
          route: targetRoute,
          entry_id: INVOICE_ENTRY,
          state: "boundary",
          fixture: "admin-catalog-storybook static Invoice boundary fixture",
          viewport: geometry.viewport,
          container_width: 320,
          theme: "light",
          zoom: geometry.zoom,
          brand_profile: "accrue",
        },
        claim_limits: [
          "This static Storybook fixture does not establish mounted authorization or provider outcomes.",
          "Automated rendering does not measure operator comprehension or adopter fit.",
        ],
      };
      fs.writeFileSync(focusedManifestPath, `${JSON.stringify(focusedManifest, null, 2)}\n`, {
        flag: "wx",
      });
    } else {
      if (!fs.existsSync(focusedImagePath) || !fs.existsSync(focusedManifestPath)) {
        throw new Error("The focused viewport image and its manifest must both be present.");
      }
      const manifest = JSON.parse(fs.readFileSync(focusedManifestPath, "utf8"));
      expect(manifest.case_id).toBe(INVOICE_CASE_ID);
      expect(manifest.side).toBe(focusedSide);
      expect(manifest.capture.route).toBe(targetRoute);
      expect(manifest.capture.clip).toEqual({ x: geometry.shell.x, y: 0, width: 320, height: 900 });
      expect(manifest.capture.container_width).toBe(320);
      expect(manifest.capture.theme).toBe("light");
      expect(sha256(focusedImagePath)).toBe(manifest.capture.sha256);
    }

    const sourceLabels = await page.locator(".ax-page .ax-id-badge[data-clipboard-text]").evaluateAll((buttons) =>
      buttons.map((button) => ({
        label: button.getAttribute("data-clipboard-label"),
        accessible_name: button.getAttribute("aria-label"),
        value: button.getAttribute("data-clipboard-text"),
      }))
    );
    expect(geometry.sidebar?.display, "the wide-viewport rail does not fragment this embedded invoice").toBe("none");
    expect(geometry.menu?.display, "compact navigation remains available inside the embedded shell").not.toBe("none");
    expect(geometry.page?.width).toBeGreaterThan(220);
    expect(sourceLabels.some(({ label }) => /invoice ID/i.test(label || ""))).toBeTruthy();
  });

  test("257.4 identity Payment duplicate labels keep separate exact records and destinations", async (
    { page, request },
    testInfo
  ) => {
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });

    const seedResponse = await request.post("/__e2e__/seed/admin-catalog-storybook");
    expect(seedResponse.status(), "the static catalog fixture should seed successfully").toBe(200);

    const storyUrls = await discoverStorybookStoryUrls(page, {
      rootPath: "/billing/dev/storybook",
      loginPath: "/__e2e__/login",
    });
    const storyRoute = storyUrls.find(
      (route) => new URL(route, page.url()).pathname.replace(/\/$/, "") === INVOICE_STORY_ROUTE
    );
    expect(storyRoute, "native Storybook exposes the billing-records page").toBeTruthy();

    const targetRoute = await openCatalogPair(page, storyRoute, PAYMENT_ENTRY, "duplicate_labels");
    const sandbox = page.locator("#psb-story-live .psb-sandbox.accrue-admin").first();
    const marker = sandbox.locator(
      `[data-catalog-entry="${PAYMENT_ENTRY}"][data-catalog-state="duplicate_labels"]`
    );
    await expect(marker, "the exact duplicate-label payment state is visible").toBeVisible();
    await page.evaluate(() => document.fonts.ready);

    const rows = PAYMENT_DUPLICATE_ROWS.map((record) =>
      sandbox.locator(`tr[data-row-id="${record.id}"]`)
    );
    for (let index = 0; index < rows.length; index += 1) {
      const row = rows[index];
      const expected = PAYMENT_DUPLICATE_ROWS[index];
      await expect(row, `payment ${expected.processor_id} remains a distinct row`).toBeVisible();
      await expect(row).toContainText("Riverside Dental");
      await expect(row).toContainText(expected.processor_id);
      await expect(row).toContainText("Succeeded");
      await expect(row).toContainText(expected.amount);
      await expect(row).toContainText(expected.email);
    }

    const tableRegion = sandbox.locator(".ax-data-table-shell").first();
    await expect(tableRegion, "the saved region contains the real table rows").toBeVisible();
    for (const expected of PAYMENT_DUPLICATE_ROWS) {
      await expect(tableRegion.locator(`tr[data-row-id="${expected.id}"]`)).toBeVisible();
    }
    await capturePaymentDuplicateRows({
      page,
      sandbox,
      tableRegion,
      targetRoute,
      rows,
      side: "before",
    });

    const facts = rows.map((row) => row.locator(".ax-id-badge-plain[data-clipboard-text]").first());
    for (let index = 0; index < facts.length; index += 1) {
      const expected = PAYMENT_DUPLICATE_ROWS[index];
      await expect(facts[index], `${expected.processor_id}: visible source-kind label`).toHaveAttribute(
        "data-clipboard-label",
        "Processor payment ID"
      );
      await expect(facts[index]).toHaveAttribute("data-clipboard-text", expected.processor_id);
      await expect(facts[index]).toHaveAttribute("aria-label", "Copy processor payment ID");
      await expect(rows[index]).not.toContainText(
        "Processor payment ID"
      );

      const paymentLink = rows[index].locator('[data-role="payment-detail-link"]');
      await expect(paymentLink).toHaveText(expected.amount);
      await expect(paymentLink).toHaveAttribute(
        "aria-label",
        `View ${expected.amount} payment for Riverside Dental, ID ${expected.processor_id}`
      );
      const paymentUrl = new URL(await paymentLink.getAttribute("href"), page.url());
      expect(paymentUrl.pathname).toBe(`/billing/payments/${expected.id}`);

      const customerLink = rows[index].locator('[data-role="payment-customer-link"]');
      await expect(customerLink).toHaveText("Riverside Dental");
      await expect(customerLink).toHaveAttribute("aria-label", "Customer details for Riverside Dental");
      const customerUrl = new URL(await customerLink.getAttribute("href"), page.url());
      expect(customerUrl.pathname).toBe(
        `/billing/customers/${index === 0 ? "00660654-9a85-43ce-967f-a9fb0510b410" : "088a50d4-030e-43d1-96b7-f1f55edf396d"}`
      );
    }

    const after = await capturePaymentDuplicateRows({
      page,
      sandbox,
      tableRegion,
      targetRoute,
      rows,
      side: "after",
      testInfo,
    });
    expect(after.case_id).toBe(PAYMENT_CASE_ID);
  });

  test("257.4 identity Connect long account ID stays secondary and copyable", async (
    { page, request },
    testInfo
  ) => {
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });

    const seedResponse = await request.post("/__e2e__/seed/admin-catalog-storybook");
    expect(seedResponse.status(), "the static catalog fixture should seed successfully").toBe(200);

    const storyUrls = await discoverStorybookStoryUrls(page, {
      rootPath: "/billing/dev/storybook",
      loginPath: "/__e2e__/login",
    });
    const storyRoute = storyUrls.find(
      (route) => new URL(route, page.url()).pathname.replace(/\/$/, "") === CONNECT_STORY_ROUTE
    );
    expect(storyRoute, "native Storybook exposes the connected-accounts page").toBeTruthy();

    const targetRoute = await openCatalogPair(page, storyRoute, CONNECT_ENTRY, "long_content");
    const sandbox = page.locator("#psb-story-live .psb-sandbox.accrue-admin").first();
    const marker = sandbox.locator(
      `[data-catalog-entry="${CONNECT_ENTRY}"][data-catalog-state="long_content"]`
    );
    await expect(marker, "the exact long-content account state is visible").toBeVisible();
    await page.evaluate(() => document.fonts.ready);

    const summaryCard = sandbox.locator(".ax-page .ax-summary-card").first();
    await expect(summaryCard, "the actual connected-account summary card is visible").toBeVisible();
    await captureConnectLongAccountSummary({
      page,
      sandbox,
      summaryCard,
      targetRoute,
      side: "before",
    });

    await expect(summaryCard.locator("h1.ax-summary-title")).toHaveText("Connected account");
    // The long-content account belongs to the stress-fixture organization.
    await expect(summaryCard).toContainText("Local owner reference: Organization 584bea71-96b0-4939-b135-61467c4c54b5");
    await expect(summaryCard).toContainText("Express");

    const idLabel = summaryCard.locator('[data-role="connect-account-identity"]');
    await expect(idLabel.locator(".ax-data-table-identity-kind")).toHaveText("Stripe account ID");
    const badge = idLabel.locator(".ax-id-badge");
    await expect(badge).toHaveAttribute("data-clipboard-label", "Stripe account ID");
    await expect(badge).toHaveAttribute("aria-label", "Copy Stripe account ID");
    await expect(badge).toHaveAttribute("data-clipboard-text", CONNECT_LONG_ACCOUNT_ID);
    await expect(badge.locator(".ax-id-badge-text")).toHaveText(CONNECT_LONG_ACCOUNT_ID);
    await expect(idLabel.locator("script")).toHaveCount(0);
    await expect(
      sandbox.locator('.ax-page [data-role="connect-provider-snapshot-note"]')
    ).toBeVisible();

    const after = await captureConnectLongAccountSummary({
      page,
      sandbox,
      summaryCard,
      targetRoute,
      side: "after",
      testInfo,
    });
    expect(after.case_id).toBe(CONNECT_CASE_ID);
    expect(after.capture.records[0].local_id).toBe(CONNECT_LOCAL_ACCOUNT_ID);
  });
});

async function capturePaymentDuplicateRows({
  page,
  sandbox,
  tableRegion,
  targetRoute,
  rows,
  side,
  testInfo,
}) {
  const directory = path.join(CAPTURE_ROOT, `task2-payment-${side}`, "regions");
  const filename = "payment-duplicate-rows-light-viewport-1280.png";
  const imagePath = path.join(directory, filename);
  const manifestPath = path.join(directory, filename.replace(/\.png$/, ".manifest.json"));
  const sourcePaths = [
    "accrue_admin/assets/css/app.css",
    "accrue_admin/priv/static/accrue_admin.css",
    "accrue_admin/priv/static/storybook.css",
    "accrue_admin/lib/accrue_admin/live/charges_live.ex",
    "accrue_admin/lib/accrue_admin/components/data_table.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
    "accrue_admin/e2e/admin-record-identity-phase2574.spec.js",
  ];
  const sha256 = (filePath) =>
    crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");

  fs.mkdirSync(directory, { recursive: true });
  const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
    cwd: REPO_ROOT,
    encoding: "utf8",
  }).trim();
  await tableRegion.scrollIntoViewIfNeeded();
  const geometry = await tableRegion.boundingBox();
  expect(geometry, "the payment row region has measurable bounds").toBeTruthy();
  const scroll = await page.evaluate(() => ({
    page_y: window.scrollY,
    story_y: document.querySelector("#psb-live-container")?.scrollTop ?? null,
  }));
  const rowText = await Promise.all(rows.map((row) => row.innerText()));
  const context = {
    route: targetRoute,
    entry_id: PAYMENT_ENTRY,
    state: "duplicate_labels",
    fixture: "admin-catalog-storybook static payment duplicate_labels fixture",
    viewport: page.viewportSize(),
    sandbox_width: await sandbox.evaluate((element) => element.getBoundingClientRect().width),
    container_width: geometry.width,
    region: "actual payment collection table with both same-name rows, facts, IDs, and links",
    region_bounds: geometry,
    scroll,
    theme: "light",
    zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
    brand_profile: await sandbox
      .locator(".ax-shell")
      .getAttribute("data-admin-profile"),
    records: PAYMENT_DUPLICATE_ROWS.map((record, index) => ({
      local_id: record.id,
      processor_id: record.processor_id,
      row_text: rowText[index],
    })),
  };

  if (fs.existsSync(imagePath) || fs.existsSync(manifestPath)) {
    if (!fs.existsSync(imagePath) || !fs.existsSync(manifestPath)) {
      throw new Error(`Incomplete immutable payment capture pair: ${imagePath}`);
    }
    const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
    expect(manifest.case_id).toBe(PAYMENT_CASE_ID);
    expect(manifest.side).toBe(side);
    expect(manifest.capture.route).toBe(targetRoute);
    expect(manifest.capture.viewport).toEqual(context.viewport);
    expect(manifest.capture.theme).toBe("light");
    expect(sha256(imagePath)).toBe(manifest.capture.sha256);
    return manifest;
  }

  await tableRegion.screenshot({ path: imagePath, animations: "disabled" });
  const manifest = {
    phase: "257.4-03",
    task: 2,
    side,
    case_id: PAYMENT_CASE_ID,
    finding_id: "billing-records::BR-EXCEPTION-PAYMENT-COLLECTIONS-01",
    source_revision: sourceRevision,
    source_sha256: Object.fromEntries(
      sourcePaths.map((sourcePath) => [sourcePath, sha256(path.join(REPO_ROOT, sourcePath))])
    ),
    capture: {
      ...context,
      path: path.relative(REPO_ROOT, imagePath),
      sha256: sha256(imagePath),
    },
    claim_limits: [
      "The static Storybook fixture does not establish mounted authorization or live provider outcomes.",
      "One visible duplicate-row state does not cover the other assigned theme and width variants.",
      "Automated rendering does not measure operator comprehension or adopter fit.",
    ],
    captured_from_test_output: path.relative(REPO_ROOT, testInfo?.outputDir || directory),
  };
  fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, { flag: "wx" });
  return manifest;
}

async function captureConnectLongAccountSummary({
  page,
  sandbox,
  summaryCard,
  targetRoute,
  side,
  testInfo,
}) {
  const directory = path.join(CAPTURE_ROOT, `task3-connect-${side}`, "regions");
  const filename = "connect-account-long-id-light-viewport-1280.png";
  const imagePath = path.join(directory, filename);
  const manifestPath = path.join(directory, filename.replace(/\.png$/, ".manifest.json"));
  const sourcePaths = [
    "accrue_admin/lib/accrue_admin/live/connect_account_live.ex",
    "accrue_admin/lib/accrue_admin/components/detail.ex",
    "accrue_admin/lib/accrue_admin/components/id_badge.ex",
    "accrue_admin/storybook/_support/admin_catalog_connected_accounts_scenarios.ex",
    "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
    "accrue_admin/e2e/admin-record-identity-phase2574.spec.js",
  ];
  const sha256 = (filePath) =>
    crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");

  fs.mkdirSync(directory, { recursive: true });
  const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
    cwd: REPO_ROOT,
    encoding: "utf8",
  }).trim();
  await summaryCard.scrollIntoViewIfNeeded();
  const summaryBounds = await summaryCard.boundingBox();
  const note = sandbox.locator('.ax-page [data-role="connect-provider-snapshot-note"]');
  expect(summaryBounds, "the account identity region has measured bounds").toBeTruthy();
  const container = sandbox.locator(".ax-page").first();
  const context = {
    route: targetRoute,
    entry_id: CONNECT_ENTRY,
    state: "long_content",
    fixture: "admin-catalog-storybook long_account_id static connected-account fixture",
    viewport: page.viewportSize(),
    sandbox_width: await sandbox.evaluate((element) => element.getBoundingClientRect().width),
    container_width: await container.evaluate((element) => element.getBoundingClientRect().width),
    region: "actual connected-account summary card",
    region_bounds: summaryBounds,
    snapshot_note_visible_in_image: false,
    theme: "light",
    zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
    brand_profile: await sandbox.locator(".ax-shell").getAttribute("data-admin-profile"),
    records: [
      {
        local_id: CONNECT_LOCAL_ACCOUNT_ID,
        stripe_account_id: CONNECT_LONG_ACCOUNT_ID,
        visible_summary_text: await summaryCard.innerText(),
        snapshot_note: await note.innerText(),
        snapshot_note_visible_in_image: false,
      },
    ],
  };

  if (fs.existsSync(imagePath) || fs.existsSync(manifestPath)) {
    if (!fs.existsSync(imagePath) || !fs.existsSync(manifestPath)) {
      throw new Error(`Incomplete immutable connected-account capture pair: ${imagePath}`);
    }
    const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
    expect(manifest.case_id).toBe(CONNECT_CASE_ID);
    expect(manifest.side).toBe(side);
    expect(manifest.capture.route).toBe(targetRoute);
    expect(manifest.capture.viewport).toEqual(context.viewport);
    expect(manifest.capture.theme).toBe("light");
    expect(sha256(imagePath)).toBe(manifest.capture.sha256);
    return manifest;
  }

  await summaryCard.screenshot({ path: imagePath, animations: "disabled" });
  const image = fs.readFileSync(imagePath);
  const manifest = {
    phase: "257.4-03",
    task: 3,
    side,
    case_id: CONNECT_CASE_ID,
    finding_ids: [
      "connected-accounts::BR-EXCEPTIONAL-DETAIL-02",
      "connected-accounts::BR-SUPPLEMENTAL-EXCEPTIONAL-DETAIL-02",
    ],
    shared_source_finding_id: "CO-DETAIL-LONG-STRESS-01",
    source_revision: sourceRevision,
    source_sha256: Object.fromEntries(
      sourcePaths.map((sourcePath) => [sourcePath, sha256(path.join(REPO_ROOT, sourcePath))])
    ),
    capture: {
      ...context,
      image_dimensions: { width: image.readUInt32BE(16), height: image.readUInt32BE(20) },
      path: path.relative(REPO_ROOT, imagePath),
      sha256: sha256(imagePath),
    },
    claim_limits: [
      "The static Storybook fixture does not establish mounted authorization or live provider outcomes.",
      "One light 1280px detail state does not assess the other nine assigned theme and width variants.",
      "The adjacent provider-snapshot note is outside the captured region; active authorization status and owner record remain visible in the summary card.",
      "Automated rendering does not measure operator comprehension or adopter fit.",
    ],
    captured_from_test_output: path.relative(REPO_ROOT, testInfo?.outputDir || directory),
  };
  fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, { flag: "wx" });
  return manifest;
}

async function openCatalogPair(page, route, entryId, state) {
  const markerSelector = `[data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`;
  const base = new URL(route, page.url());
  await page.goto(`${base.pathname}${base.search}`);
  await waitForStory(page);

  let marker = page.locator(`#psb-story-live ${markerSelector}`).first();
  if (await marker.isVisible().catch(() => false)) return `${base.pathname}${base.search}`;

  const tabs = await page.locator("#psb-story-live .psb-story-nav-form select option").evaluateAll((options) =>
    options.map((option) => option.value).filter(Boolean)
  );
  const links = await page.locator('#psb-story-live nav a[phx-click="psb-set-tab"][phx-value-tab]').evaluateAll((anchors) =>
    anchors.map((anchor) => anchor.getAttribute("phx-value-tab")).filter(Boolean)
  );

  for (const tab of new Set([...tabs, ...links])) {
    const url = new URL(base);
    url.searchParams.set("tab", tab);
    await page.goto(`${url.pathname}${url.search}`);
    await waitForStory(page);
    marker = page.locator(`#psb-story-live ${markerSelector}`).first();
    if (await marker.isVisible().catch(() => false)) return `${url.pathname}${url.search}`;
  }

  throw new Error(`Storybook did not render ${entryId}/${state} on ${base.pathname}`);
}

async function waitForStory(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live .psb-sandbox.accrue-admin").first()).toBeVisible();
}
