// @ts-check
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { execFileSync } = require("node:child_process");

const defaultFixturePath = path.join(os.tmpdir(), "accrue-host-e2e-fixture.json");

function readFixture() {
  const fixturePath = process.env.ACCRUE_HOST_E2E_FIXTURE || defaultFixturePath;

  if (!fs.existsSync(fixturePath)) {
    throw new Error(`ACCRUE_HOST_E2E_FIXTURE is missing at ${fixturePath}`);
  }

  return JSON.parse(fs.readFileSync(path.resolve(fixturePath), "utf8"));
}

function reseedFixture() {
  // No-op: tests now use Ecto Sandbox for isolation.
  // The database is seeded once globally in global-setup.js.
}

/**
 * @param {import('@playwright/test').Page} page
 */
function workspaceBillingLink(page) {
  return page.getByTestId("workspace-billing-link");
}

/**
 * @param {import('@playwright/test').Page} page
 * @param {Record<string, unknown>} fixture
 * @param {string} email
 */
async function login(page, fixture, email, sandboxId = null) {
  await page.goto("/users/log-in");

  const csrfToken = await page.locator("meta[name='csrf-token']").getAttribute("content");

  if (!csrfToken) {
    throw new Error(`missing CSRF token on login page for ${email}`);
  }

  const response = await page.request.post("/users/log-in", {
    headers: sandboxId ? { "x-sandbox-id": sandboxId } : undefined,
    form: {
      _csrf_token: csrfToken,
      "user[email]": email,
      "user[password]": fixture.password
    }
  });

  if (!response.ok()) {
    throw new Error(`login POST failed for ${email}: ${response.status()} ${response.statusText()}`);
  }

  await page.goto("/");

  try {
    await workspaceBillingLink(page).waitFor({ state: "visible", timeout: 10_000 });
  } catch (error) {
    console.error(`login did not reach authenticated home for ${email}`);
    console.error(`url: ${page.url()}`);
    console.error((await page.locator("body").innerText()).slice(0, 2000));
    throw error;
  }
}

/**
 * @param {import('@playwright/test').Page} page
 */
async function waitForLiveView(page) {
  try {
    await page.waitForFunction(
      () => {
        const root = document.querySelector("[data-phx-main].phx-connected");
        if (root) return true;

        const hostSocketConnected =
          typeof window.liveSocket?.isConnected === "function" && window.liveSocket.isConnected();
        const portalSocketConnected =
          typeof window.accruePortalLiveSocket?.isConnected === "function" &&
          window.accruePortalLiveSocket.isConnected();

        return Boolean(hostSocketConnected || portalSocketConnected);
      },
      null,
      { timeout: 5_000 }
    );
  } catch (error) {
    console.error("LiveView client did not connect");
    console.error(
      await page.evaluate(async () => {
        const scripts = Array.from(document.scripts)
          .map((script) => script.src)
          .filter(Boolean);
        const served = await Promise.all(
          scripts.map((src) =>
            fetch(src, { cache: "no-store" })
              .then(async (response) => ({
                src,
                status: response.status,
                bytes: (await response.text()).length
              }))
              .catch((error) => ({ src, error: String(error) }))
          )
        );

        return {
          classes: document.documentElement.className,
          liveSocket: Boolean(window.liveSocket),
          accruePortalLiveSocket: Boolean(window.accruePortalLiveSocket),
          scripts: Array.from(document.scripts).map((script) => script.src || "[inline]"),
          served
        };
      })
    );
    throw error;
  }
}

module.exports = {
  defaultFixturePath,
  readFixture,
  reseedFixture,
  login,
  workspaceBillingLink,
  waitForLiveView
};
