// @ts-check
const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const { execFileSync } = require("node:child_process");
const { test, expect } = require("./support/test.js");
const { readFixture, login, waitForLiveView } = require("./support/fixture.js");

const repoRoot = path.resolve(__dirname, "../../..");
const orgQuery = (fixture) => `org=${encodeURIComponent(fixture.admin_org_alpha_slug)}`;

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function seedCustomerUpdatedEvent(fixture) {
  const customerId = fixture.admin_denial_customer_id;
  const script = `
    alias Accrue.Events.Event
    alias Accrue.Repo
    event = Repo.insert!(%Event{
      type: "customer.updated",
      schema_version: 1,
      actor_type: "admin",
      actor_id: "phase244-browser",
      subject_type: "Customer",
      subject_id: "${customerId}",
      data: %{"phase244" => "disclosure proof"},
      inserted_at: ~U[2026-10-10 23:59:59.123456Z]
    })
    IO.write(event.id)
  `;
  const output = execFileSync("mix", ["run", "-e", script], {
    cwd: path.join(repoRoot, "examples/accrue_host"),
    encoding: "utf8",
    env: { ...process.env, MIX_ENV: "test" }
  }).trim();
  return output.split(/\s+/).at(-1);
}

function seedRelatedWebhookEvent(fixture) {
  const script = `
    alias Accrue.Events.Event
    alias Accrue.Repo
    event = Repo.insert!(%Event{
      type: "customer.updated",
      schema_version: 1,
      actor_type: "webhook",
      actor_id: "phase244-webhook-evidence",
      subject_type: "Customer",
      subject_id: "${fixture.admin_denial_customer_id}",
      caused_by_webhook_event_id: "${fixture.webhook_id}",
      data: %{},
      inserted_at: ~U[2026-10-10 23:59:59.123456Z]
    })
    IO.write(event.id)
  `;
  const output = execFileSync("mix", ["run", "-e", script], {
    cwd: path.join(repoRoot, "examples/accrue_host"),
    encoding: "utf8",
    env: { ...process.env, MIX_ENV: "test" }
  }).trim();
  return output.split(/\s+/).at(-1);
}

function seedAdversarialEventRows(fixture) {
  const rawKey = "customer.updated / 非常に長いイベントキー 🧾" + "x".repeat(96);
  const longActor = "actor_" + "名".repeat(96) + "_🔐";
  const longSubject = "external_" + "界".repeat(96) + "_📎";
  const script = `
    alias Accrue.Events.Event
    alias Accrue.Repo
    [webhook_id, raw_key, actor_id, subject_id] = System.argv()
    attrs = %{
      type: raw_key, schema_version: 1, actor_type: "webhook", actor_id: actor_id,
      subject_type: "WebhookEvent", subject_id: webhook_id,
      caused_by_webhook_event_id: webhook_id, data: %{},
      inserted_at: ~U[2026-10-10 23:59:59.123456Z]
    }
    first = Repo.insert!(struct(Event, attrs))
    second = Repo.insert!(struct(Event, attrs))
    long = Repo.insert!(%Event{
      type: raw_key, schema_version: 1, actor_type: "webhook", actor_id: actor_id,
      subject_type: "External reference", subject_id: subject_id,
      caused_by_webhook_event_id: webhook_id,
      data: %{}, inserted_at: ~U[2026-10-10 23:59:59.123457Z]
    })
    IO.write(Jason.encode!([first.id, second.id, long.id]))
  `;
  const output = execFileSync("mix", ["run", "-e", script, "--", fixture.webhook_id, rawKey, longActor, longSubject], {
    cwd: path.join(repoRoot, "examples/accrue_host"), encoding: "utf8", env: { ...process.env, MIX_ENV: "test" }
  });
  const match = output.match(/\[\d+,\d+,\d+\]/);
  if (!match) throw new Error(`missing adversarial event IDs in Mix output: ${output.slice(-1000)}`);
  return { ids: JSON.parse(match[0]).map(String), rawKey, longActor, longSubject };
}

function setWebhookProcessorEventId(webhookId, value) {
  const script = `
    alias Accrue.Repo
    alias Accrue.Webhook.WebhookEvent
    [webhook_id, processor_event_id] = System.argv()
    webhook = Repo.get!(WebhookEvent, webhook_id)
    webhook |> Ecto.Changeset.change(processor_event_id: processor_event_id) |> Repo.update!()
    IO.write("updated")
  `;
  execFileSync("mix", ["run", "-e", script, "--", webhookId, value], {
    cwd: path.join(repoRoot, "examples/accrue_host"), encoding: "utf8", env: { ...process.env, MIX_ENV: "test" }
  });
}

function readWebhookReplayFacts(webhookId) {
  const script = `
    import Ecto.Query
    alias Accrue.Events.Event
    alias Accrue.Repo
    alias Accrue.Webhook.WebhookEvent
    alias Oban.Job

    [webhook_id] = System.argv()
    webhook = Repo.get!(WebhookEvent, webhook_id)
    jobs = Repo.all(
      from job in Job,
        where:
          job.worker == "Accrue.Webhook.DispatchWorker" and
            fragment("?->>'webhook_event_id' = ?", job.args, ^webhook_id),
        order_by: [asc: job.inserted_at, asc: job.id],
        select: %{id: job.id, state: job.state}
    )
    events = Repo.all(
      from event in Event,
        where:
          event.caused_by_webhook_event_id == ^webhook_id and
            event.type in ["webhook.replay_requested", "admin.webhook.replay.completed"],
        order_by: [asc: event.inserted_at, asc: event.id],
        select: event.type
    )

    IO.write("[phase244-replay-facts]" <> Jason.encode!(%{
      webhook_status: Atom.to_string(webhook.status),
      dispatch_jobs: jobs,
      replay_and_audit_events: events
    }))
  `;
  const output = execFileSync("mix", ["run", "-e", script, "--", webhookId], {
    cwd: path.join(repoRoot, "examples/accrue_host"),
    encoding: "utf8",
    env: { ...process.env, MIX_ENV: "test" }
  });
  const match = output.match(/\[phase244-replay-facts\](\{[^\n]+\})/);
  if (!match) throw new Error(`missing replay fact record in Mix output: ${output.slice(-1000)}`);
  return JSON.parse(match[1]);
}

async function captureAdminAssets(page) {
  const entries = [
    ["css", 'link[rel="stylesheet"][href*="/admin/assets/css-"]', "accrue_admin/priv/static/accrue_admin.css"],
    ["js", 'script[src*="/admin/assets/js-"]', "accrue_admin/priv/static/accrue_admin.js"]
  ];
  const rows = [];

  for (const [kind, selector, packagePath] of entries) {
    const href = await page.locator(selector).getAttribute(kind === "css" ? "href" : "src");
    expect(href).toMatch(new RegExp(`/admin/assets/${kind}-[a-f0-9]{32}$`));
    const response = await page.request.get(href);
    expect(response.status()).toBe(200);
    const served = await response.body();
    const packageBytes = fs.readFileSync(path.join(repoRoot, packagePath));
    const compiledPath = path.join(
      process.env.MIX_BUILD_PATH,
      "lib/accrue_admin/priv",
      packagePath.replace("accrue_admin/priv/", "")
    );
    const compiledBytes = fs.readFileSync(compiledPath);
    expect(sha256(served)).toBe(sha256(packageBytes));
    expect(sha256(compiledBytes)).toBe(sha256(packageBytes));
    rows.push({ kind, url: new URL(href, page.url()).href, sha256: sha256(served), bytes: served.length });
  }
  return rows;
}

async function assertEventDisclosures(page, activation) {
  // The event detail page carries one disclosure, the exact payload. It is open by default and must
  // collapse and reopen by keyboard (Enter) or by touch (tap) without losing focus or content.
  const payload = page.locator("details[data-ax-event-payload]");
  const summary = payload.locator("summary.ax-detail-section-head");
  await expect(payload).toHaveAttribute("open", "");
  await expect(payload.locator("#event-payload")).toBeVisible();

  const toggle = async () => {
    if (activation === "keyboard") {
      await summary.focus();
      await expect(summary).toBeFocused();
      await page.keyboard.press("Enter");
      await expect(summary).toBeFocused();
    } else {
      await summary.tap();
    }
  };

  await toggle();
  await expect(payload).not.toHaveAttribute("open", "");
  await toggle();
  await expect(payload).toHaveAttribute("open", "");
  await expect(payload.locator("#event-payload")).toBeVisible();
}

test("Phase 244 customer update retains exact scoped event evidence @phase244-desktop", async ({ page, sandboxId }, testInfo) => {
  const fixture = readFixture();
  const eventId = seedCustomerUpdatedEvent(fixture);
  expect(eventId).toMatch(/^\d+$/);

  await login(page, fixture, fixture.admin_email, sandboxId);
  await page.goto("/app/billing");
  await waitForLiveView(page);
  await page.locator(`button[data-organization-slug="${fixture.admin_org_alpha_slug}"]`).click();
  await waitForLiveView(page);
  await page.goto(`/admin?${orgQuery(fixture)}`, { waitUntil: "domcontentloaded" });
  await waitForLiveView(page);

  const viewEvents = page.getByRole("link", { name: "View full history in Audit Events" });
  await expect(viewEvents).toHaveAttribute("href", `/admin/events?${orgQuery(fixture)}`);
  await viewEvents.click();
  await waitForLiveView(page);
  await expect(page).toHaveURL(new RegExp(`/admin/events\\?org=${fixture.admin_org_alpha_slug}$`));
  await page.goto(`/admin?${orgQuery(fixture)}`, { waitUntil: "domcontentloaded" });
  await waitForLiveView(page);

  const eventRow = page.locator(".ax-timeline-item").filter({ hasText: "Customer updated" });
  await expect(eventRow).toBeVisible();
  await expect(eventRow).toContainText(fixture.admin_denial_customer_id);
  const eventLink = eventRow.getByRole("link", { name: /^Open Customer updated event \d+$/ });
  await expect(eventLink).toHaveAttribute("href", new RegExp(`/admin/events/${eventId}\\?org=`));
  await eventLink.click();
  await waitForLiveView(page);
  await expect(page).toHaveURL(new RegExp(`/admin/events/${eventId}\\?org=`));
  await expect(page.getByText("customer.updated", { exact: true }).first()).toBeVisible();
  await expect(page.getByText(fixture.admin_denial_customer_id, { exact: true }).first()).toBeVisible();
  // The exact recorded instant is the <time datetime> and the copy control's accessible name; the
  // visible text is the formatted local time (the TimeDisplay hook).
  await expect(page.locator('time[datetime="2026-10-10T23:59:59.123456Z"]').first()).toBeVisible();
  await expect(page.getByRole("button", { name: "Copy timestamp 2026-10-10T23:59:59.123456Z" }).first()).toBeVisible();
  await assertEventDisclosures(page, "keyboard");

  const assets = await captureAdminAssets(page);
  const evidence = {
    checkoutHead: execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(),
    fixture: "disposable HOST-BROWSER-VERIFY01 fixture; scoped customer.updated event",
    route: page.url(),
    viewport: page.viewportSize(),
    theme: await page.locator("html").getAttribute("data-theme"),
    assets
  };
  console.log(`[phase244-asset-evidence] ${JSON.stringify(evidence)}`);
  await testInfo.attach("phase244-asset-evidence.json", {
    body: Buffer.from(JSON.stringify(evidence, null, 2)),
    contentType: "application/json"
  });
});

async function assertRelatedWebhookEvidence(page, fixture, sandboxId, testInfo, activation) {
  const eventId = seedRelatedWebhookEvent(fixture);
  expect(eventId).toMatch(/^\d+$/);

  await login(page, fixture, fixture.admin_email, sandboxId);
  await page.goto("/app/billing");
  await waitForLiveView(page);
  await page.locator(`button[data-organization-slug="${fixture.admin_org_alpha_slug}"]`).click();
  await waitForLiveView(page);
  const webhookRoute = `/admin/webhooks/${fixture.webhook_id}?${orgQuery(fixture)}`;
  await page.goto(webhookRoute, { waitUntil: "domcontentloaded" });
  await waitForLiveView(page);

  await expect(page.locator('[data-role="webhook-page-header"] h1').getByText("Invoice payment failed", { exact: true })).toBeVisible();
  await expect(page.locator('[data-role="webhook-observed-status"]')).toHaveText(/^\s*Retries exhausted\s*$/);

  const replayFactsBefore = readWebhookReplayFacts(fixture.webhook_id);
  await page.getByRole("button", { name: "Replay webhook" }).click();
  const replayForm = page.locator("[data-ax-action-drawer-form]:visible");
  await expect(replayForm).toContainText("evt_host_browser_replay");
  await replayForm.getByRole("button", { name: "Confirm replay" }).click();
  const stepUp = page.getByRole("dialog", { name: "Step-up required" });
  await expect(stepUp).toBeVisible();
  expect(readWebhookReplayFacts(fixture.webhook_id)).toEqual(replayFactsBefore);
  await stepUp.getByRole("button", { name: "Cancel" }).click();
  await expect(stepUp).toBeHidden();

  // Webhook activity is an always-rendered "Delivery history" timeline (attempts and the audit events
  // this delivery caused); each audit event discloses its exact evidence behind "Audit event details".
  const activity = page.locator('[data-role="webhook-activity"]');
  await expect(activity).toBeVisible();
  const history = activity.locator("section[aria-label='Delivery history']");
  await expect(history).toBeVisible();
  const attempts = history.locator(".ax-timeline-item").filter({ hasText: /Attempt \d+ of \d+/ });
  await expect(attempts.first()).toContainText("Discarded");
  const eventItem = history.locator(".ax-timeline-item").filter({ has: page.locator(`a[href^='/admin/events/${eventId}?']`) });
  await expect(eventItem).toBeVisible();
  await expect(eventItem.locator(".ax-label")).toHaveText("Customer updated");
  await expect(page.locator('[data-role="webhook-observed-status"]')).toHaveText(/^\s*Retries exhausted\s*$/);

  const evidence = eventItem.locator("details.ax-timeline-details").first();
  const evidenceSummary = evidence.locator("summary").first();
  await expect(evidenceSummary).toHaveText("Audit event details");
  if (activation === "keyboard") {
    await evidenceSummary.focus();
    await expect(evidenceSummary).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(evidenceSummary).toBeFocused();
  } else {
    await evidenceSummary.tap();
  }
  await expect(evidence).toHaveAttribute("open", "");

  const evidenceText = evidence.locator(".ax-timeline-evidence");
  await expect(evidenceText).toContainText("customer.updated");
  await expect(evidenceText).toContainText(`Event ID ${eventId}`);
  await expect(evidenceText).toContainText("phase244-webhook-evidence");
  await expect(evidenceText).toContainText(fixture.admin_denial_customer_id);
  await expect(evidenceText).toContainText('"subject_type": "Customer"');
  await expect(evidenceText).toContainText(`"subject_id": "${fixture.admin_denial_customer_id}"`);
  // The audit JSON carries the exact delivery link and recorded instant.
  await expect(evidenceText).toContainText(`"caused_by_webhook_event_id": "${fixture.webhook_id}"`);
  await expect(evidenceText).toContainText('"inserted_at": "2026-10-10T23:59:59.123456Z"');
  // The exact JSON sits behind a nested "View JSON" disclosure; open it so the evidence is selectable.
  const jsonDisclosure = evidence.locator("details").filter({ has: page.locator("summary", { hasText: "View JSON" }) }).first();
  await jsonDisclosure.locator("summary").first().click();
  await expect(jsonDisclosure).toHaveAttribute("open", "");
  await evidenceText.selectText();
  const selectedText = await page.evaluate(() => window.getSelection()?.toString() || "");
  expect(selectedText).toContain(fixture.webhook_id);
  expect(selectedText).toContain("2026-10-10T23:59:59.123456Z");

  const dimensions = await page.evaluate(() => ({
    viewport: document.documentElement.clientWidth,
    document: document.documentElement.scrollWidth,
    evidence: document.querySelector("[aria-label='Delivery history'] .ax-timeline-evidence")?.getBoundingClientRect().width
  }));
  expect(dimensions.document, `horizontal overflow at ${dimensions.viewport}px`).toBeLessThanOrEqual(dimensions.viewport);
  expect(dimensions.evidence).toBeGreaterThan(0);

  const themeEvidence = [];
  for (const theme of ["light", "dark"]) {
    await page.locator("html").evaluate((element, value) => element.setAttribute("data-theme", value), theme);
    const computed = await page.locator("html").evaluate((element) => ({
      theme: element.getAttribute("data-theme"),
      canvas: getComputedStyle(element).getPropertyValue("--ax-base").trim(),
      primary: getComputedStyle(element).getPropertyValue("--ax-primary").trim()
    }));
    expect(computed.theme).toBe(theme);
    expect(computed.canvas).toBeTruthy();
    expect(computed.primary).toBeTruthy();
    await expect(evidenceText).toContainText(fixture.webhook_id);
    themeEvidence.push(computed);
  }

  // The payload viewer is rendered independently of the activity timeline.
  await expect(page.locator("#webhook-payload")).toBeVisible();

  const assets = await captureAdminAssets(page);
  const eventLink = eventItem.getByRole("link", { name: "Open event" });
  const eventHref = await eventLink.getAttribute("href");
  expect(new URL(eventHref, page.url()).pathname).toBe(`/admin/events/${eventId}`);
  expect(new URL(eventHref, page.url()).searchParams.get("org")).toBe(fixture.admin_org_alpha_slug);
  await eventLink.click();
  await waitForLiveView(page);
  await expect(page).toHaveURL(new RegExp(`/admin/events/${eventId}\\?org=`));
  await expect(page.getByText("customer.updated", { exact: true }).first()).toBeVisible();
  const sourceWebhook = page.getByRole("link", { name: new RegExp(`^Source webhook ${fixture.webhook_id}`) });
  await expect(sourceWebhook).toBeVisible();
  expect(new URL(await sourceWebhook.getAttribute("href"), page.url()).pathname).toBe(`/admin/webhooks/${fixture.webhook_id}`);
  expect(new URL(await sourceWebhook.getAttribute("href"), page.url()).searchParams.get("org")).toBe(fixture.admin_org_alpha_slug);

  const proof = {
    checkoutHead: execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(),
    ownerSpecSha256: sha256(fs.readFileSync(__filename)),
    fixture: "disposable HOST-BROWSER-VERIFY01 fixture; one customer.updated event linked to the existing scoped webhook; no delivery mutation",
    replayConfirmation: { result: "step-up required; no job, status, replay-request, or audit change", facts: replayFactsBefore },
    webhookRoute: new URL(webhookRoute, page.url()).href,
    eventRoute: page.url(),
    viewport: page.viewportSize(),
    themes: themeEvidence,
    assets
  };
  console.log(`[phase244-webhook-evidence] ${JSON.stringify(proof)}`);
  await testInfo.attach("phase244-webhook-evidence.json", {
    body: Buffer.from(JSON.stringify(proof, null, 2)),
    contentType: "application/json"
  });
}

test("Phase 244 webhook activity exposes exact related event evidence @phase244-desktop", async ({ page, sandboxId }, testInfo) => {
  await assertRelatedWebhookEvidence(page, readFixture(), sandboxId, testInfo, "keyboard");
});

test("Phase 244 duplicate event rows retain their own scoped destinations @phase244-desktop", async ({ page, sandboxId }, testInfo) => {
  const fixture = readFixture();
  const adversarial = seedAdversarialEventRows(fixture);
  await login(page, fixture, fixture.admin_email, sandboxId);
  await page.goto("/app/billing");
  await waitForLiveView(page);
  await page.locator(`button[data-organization-slug="${fixture.admin_org_alpha_slug}"]`).click();
  await waitForLiveView(page);
  await page.goto(`/admin/webhooks/${fixture.webhook_id}?${orgQuery(fixture)}`);
  await waitForLiveView(page);
  // Delivery history is always rendered; each audit event row is identified by its own scoped event link.
  const derived = page.locator('[data-role="webhook-activity"] section[aria-label="Delivery history"]');
  await expect(derived).toBeVisible();
  const eventRowFor = (id) => derived.locator(".ax-timeline-item").filter({ has: page.locator(`a[href^='/admin/events/${id}?']`) });
  const rows = [];
  for (const id of adversarial.ids.slice(0, 2)) {
    const row = eventRowFor(id);
    await expect(row).toBeVisible();
    await expect(row.locator(".ax-label")).toHaveText("Billing event");
    const evidenceDetails = row.locator("details.ax-timeline-details").first();
    await evidenceDetails.locator("summary").first().click();
    await expect(evidenceDetails.locator(".ax-timeline-evidence")).toContainText(adversarial.rawKey);
    const link = row.getByRole("link", { name: "Open event" });
    const href = await link.getAttribute("href");
    expect(new URL(href, page.url()).pathname).toBe(`/admin/events/${id}`);
    expect(new URL(href, page.url()).searchParams.get("org")).toBe(fixture.admin_org_alpha_slug);
    rows.push({ id, href });
  }
  const eventHrefs = await derived.locator("a[href^='/admin/events/']").evaluateAll((links) => links.map((link) => link.getAttribute("href")));
  const firstPosition = eventHrefs.findIndex((value) => value.startsWith(`/admin/events/${adversarial.ids[0]}?`));
  const secondPosition = eventHrefs.findIndex((value) => value.startsWith(`/admin/events/${adversarial.ids[1]}?`));
  expect(firstPosition).toBeGreaterThanOrEqual(0);
  expect(secondPosition).toBeGreaterThan(firstPosition);
  await derived.locator(`a[href^='/admin/events/${adversarial.ids[1]}?']`).click();
  await waitForLiveView(page);
  await expect(page).toHaveURL(new RegExp(`/admin/events/${adversarial.ids[1]}\\?org=`));
  const evidence = { checkoutHead: execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(), ownerSpecSha256: sha256(fs.readFileSync(__filename)), fixture: "existing scoped webhook with duplicate Unicode-key events", rows, route: page.url(), viewport: page.viewportSize(), assets: await captureAdminAssets(page) };
  console.log(`[phase244-duplicate-event-evidence] ${JSON.stringify(evidence)}`);
  await testInfo.attach("phase244-duplicate-event-evidence.json", { body: Buffer.from(JSON.stringify(evidence, null, 2)), contentType: "application/json" });
});

test.describe("Phase 244 webhook activity on touch viewport", () => {
  test.use({ viewport: { width: 320, height: 800 }, isMobile: true, hasTouch: true });

  test("Phase 244 event detail keeps exact recorded time readable at 320px @phase244-mobile", async ({ page, sandboxId }, testInfo) => {
    const fixture = readFixture();
    const eventId = seedCustomerUpdatedEvent(fixture);
    expect(eventId).toMatch(/^\d+$/);

    await login(page, fixture, fixture.admin_email, sandboxId);
    await page.goto("/app/billing");
    await waitForLiveView(page);
    await page.locator(`button[data-organization-slug="${fixture.admin_org_alpha_slug}"]`).click();
    await waitForLiveView(page);
    await page.goto(`/admin/events/${eventId}?${orgQuery(fixture)}`, { waitUntil: "domcontentloaded" });
    await waitForLiveView(page);

    await expect(page.getByText("customer.updated", { exact: true }).first()).toBeVisible();
    // The exact recorded instant is carried by the timestamp copy control (data-clipboard-text and
    // accessible name); the visible text is the formatted local time.
    const recordedField = page.getByRole("button", { name: "Copy timestamp 2026-10-10T23:59:59.123456Z" }).first();
    await expect(recordedField).toHaveAttribute("data-clipboard-text", "2026-10-10T23:59:59.123456Z");
    await expect(recordedField).toBeVisible();

    await assertEventDisclosures(page, "touch");

    const dimensions = await recordedField.evaluate((value) => {
      const field = value;
      return {
        viewport: document.documentElement.clientWidth,
        document: document.documentElement.scrollWidth,
        valueWidth: field.clientWidth,
        valueScrollWidth: field.scrollWidth
      };
    });
    expect(dimensions.viewport).toBe(320);
    expect(dimensions.document).toBeLessThanOrEqual(dimensions.viewport);
    expect(dimensions.valueWidth).toBeGreaterThan(0);
    expect(dimensions.valueScrollWidth).toBeLessThanOrEqual(dimensions.valueWidth);

    const assets = await captureAdminAssets(page);
    const evidence = {
      checkoutHead: execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(),
      ownerSpecSha256: sha256(fs.readFileSync(__filename)),
      fixture: "disposable HOST-BROWSER-VERIFY01 fixture; scoped customer.updated event",
      route: page.url(),
      viewport: page.viewportSize(),
      exactRecordedTime: await recordedField.getAttribute("data-clipboard-text"),
      dimensions,
      assets
    };
    console.log(`[phase244-event-mobile-evidence] ${JSON.stringify(evidence)}`);
    await testInfo.attach("phase244-event-mobile-evidence.json", {
      body: Buffer.from(JSON.stringify(evidence, null, 2)),
      contentType: "application/json"
    });
  });

  test("Phase 244 webhook activity disclosure works by touch @phase244-mobile", async ({ page, sandboxId }, testInfo) => {
    await assertRelatedWebhookEvidence(page, readFixture(), sandboxId, testInfo, "touch");
  });

  test("Phase 244 long Unicode evidence and adjacent actions fit touch viewport @phase244-mobile", async ({ page, sandboxId }, testInfo) => {
    const fixture = readFixture();
    const adversarial = seedAdversarialEventRows(fixture);
    const longDeliveryKey = `evt_長い配信キー_${"界".repeat(80)}_🧾`;
    const originalFacts = readWebhookReplayFacts(fixture.webhook_id);
    const oldKeyScript = `
      alias Accrue.Repo
      alias Accrue.Webhook.WebhookEvent
      [webhook_id] = System.argv()
      IO.write(Repo.get!(WebhookEvent, webhook_id).processor_event_id)
    `;
    const oldKeyOutput = execFileSync("mix", ["run", "-e", oldKeyScript, "--", fixture.webhook_id], { cwd: path.join(repoRoot, "examples/accrue_host"), encoding: "utf8", env: { ...process.env, MIX_ENV: "test" } });
    const originalKey = oldKeyOutput.trim().split(/\s+/).at(-1);
    try {
      setWebhookProcessorEventId(fixture.webhook_id, longDeliveryKey);
      await login(page, fixture, fixture.admin_email, sandboxId);
      await page.goto("/app/billing");
      await waitForLiveView(page);
      await page.locator(`button[data-organization-slug="${fixture.admin_org_alpha_slug}"]`).click();
      await waitForLiveView(page);
      await page.goto(`/admin/webhooks/${fixture.webhook_id}?${orgQuery(fixture)}`);
      await waitForLiveView(page);
      // The header title is the event label; the exact delivery key is a header fact (Event ID).
      const deliveryKeyField = page.locator('[data-role="webhook-page-header"]').getByText(longDeliveryKey, { exact: true });
      await expect(deliveryKeyField).toBeVisible();
      const derived = page.locator('[data-role="webhook-activity"] section[aria-label=\'Delivery history\']');
      await expect(derived).toBeVisible();
      const eventRowFor = (id) => derived.locator(".ax-timeline-item").filter({ has: page.locator(`a[href^='/admin/events/${id}?']`) });
      const longEvidenceRow = eventRowFor(adversarial.ids[2]);
      const evidenceDetails = longEvidenceRow.locator("details.ax-timeline-details").first();
      await evidenceDetails.locator("summary").first().tap();
      const jsonDisclosure = evidenceDetails.locator("details").filter({ has: page.locator("summary", { hasText: "View JSON" }) }).first();
      await jsonDisclosure.locator("summary").first().tap();
      const evidence = evidenceDetails.locator(".ax-timeline-evidence");
      await expect(evidence).toContainText(adversarial.rawKey);
      await expect(evidence).toContainText(adversarial.longActor);
      await expect(evidence).toContainText(adversarial.longSubject);
      await evidence.selectText();
      const selected = await page.evaluate(() => window.getSelection()?.toString() || "");
      for (const value of [adversarial.rawKey, adversarial.longActor, adversarial.longSubject]) expect(selected).toContain(value);
      const dimensions = await page.evaluate(() => ({ viewport: document.documentElement.clientWidth, document: document.documentElement.scrollWidth, evidence: document.querySelector("[aria-label='Delivery history'] .ax-timeline-evidence")?.getBoundingClientRect().width }));
      expect(dimensions.viewport).toBe(320);
      expect(dimensions.document).toBeLessThanOrEqual(320);
      expect(dimensions.evidence).toBeGreaterThan(0);
      const relatedRow = eventRowFor(adversarial.ids[0]);
      const eventLink = relatedRow.getByRole("link", { name: "Open event" });
      const eventHref = await eventLink.getAttribute("href");
      expect(new URL(eventHref, page.url()).pathname).toBe(`/admin/events/${adversarial.ids[0]}`);
      expect(new URL(eventHref, page.url()).searchParams.get("org")).toBe(fixture.admin_org_alpha_slug);
      await eventLink.tap();
      await waitForLiveView(page);
      await expect(page).toHaveURL(new RegExp(`/admin/events/${adversarial.ids[0]}\\?org=`));
      const relatedBilling = page.getByRole("region", { name: "Related billing" });
      // The webhook actor and the source webhook resolve to the same destination, so Related billing
      // lists it once as the "Source webhook" link; the long actor id stays readable in the event facts.
      await expect(page.getByText(adversarial.longActor, { exact: true }).first()).toBeVisible();
      const relatedWebhook = relatedBilling.getByRole("link", { name: new RegExp(`^Source webhook ${fixture.webhook_id}`) });
      await expect(relatedWebhook).toBeVisible();
      const relatedHref = await relatedWebhook.getAttribute("href");
      expect(new URL(relatedHref, page.url()).pathname).toBe(`/admin/webhooks/${fixture.webhook_id}`);
      expect(new URL(relatedHref, page.url()).searchParams.get("org")).toBe(fixture.admin_org_alpha_slug);
      const actionBox = await relatedWebhook.boundingBox();
      expect(actionBox?.width).toBeGreaterThan(0);
      expect(actionBox?.height).toBeGreaterThan(0);
      await relatedWebhook.tap();
      await waitForLiveView(page);
      await expect(page).toHaveURL(new RegExp(`/admin/webhooks/${fixture.webhook_id}\\?org=`));
      const proof = { checkoutHead: execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(), ownerSpecSha256: sha256(fs.readFileSync(__filename)), fixture: "disposable scoped long-key delivery and Unicode evidence rows", route: page.url(), viewport: page.viewportSize(), dimensions, selectedExactEvidence: [adversarial.rawKey, adversarial.longActor, adversarial.longSubject], assets: await captureAdminAssets(page) };
      console.log(`[phase244-mobile-adversarial-evidence] ${JSON.stringify(proof)}`);
      await testInfo.attach("phase244-mobile-adversarial-evidence.json", { body: Buffer.from(JSON.stringify(proof, null, 2)), contentType: "application/json" });
      expect(readWebhookReplayFacts(fixture.webhook_id)).toEqual(originalFacts);
    } finally {
      setWebhookProcessorEventId(fixture.webhook_id, originalKey);
    }
  });
});
