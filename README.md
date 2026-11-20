# Accrue

Billing state, modeled clearly.

Accrue is an open-source Elixir billing library for Ecto and Phoenix applications. It brings subscriptions, invoices, payments, recovery, entitlements, and signed webhooks into a reusable local billing model, with mounted Admin and customer Portal interfaces. Your app owns its billing facade, routes, authentication, authorization policy, sessions, and runtime configuration.

For canonical product scope and ownership boundaries, see the [product overview](PRODUCT.md).

Provider and operation availability varies; check the [processor support matrix](.planning/processor-support-matrix.md) for current boundaries.

**For developers:** follow the [First Hour guide](accrue/guides/first_hour.md) from package installation and host-owned setup through a Fake-backed subscription and signed-webhook proof. **For evaluators:** start the [Cadence example host](examples/accrue_host/README.md), a fictional task-tracking SaaS that shows customer billing alongside Accrue Admin.

Cadence uses `Accrue.Processor.Fake` for repeatable local scenarios. That evidence does not establish live-provider outcomes; Stripe test-mode parity is a separate proof path.

## Proof path (VERIFY-01)

Fake-first evaluation runs from **`examples/accrue_host`** (no live Stripe keys). Pull requests are merge-blocked on GitHub Actions job `host-integration` (see `.github/workflows/ci.yml`). The `docs-contracts-shift-left` job checks Cadence/VERIFY-01 identity immediately after checkout, before Node or BEAM setup; other package-documentation checks follow. The [CI guide](scripts/ci/README.md) lists its commands and ownership. Job `host-integration` runs the full host proof (`mix verify.full`) and an eligible Hex smoke check. Use `mix verify` for a faster bounded Fake slice that is not CI-complete. Stripe test-mode parity uses job id `live-stripe` on manual runs and the daily schedule; that lane is advisory and not merge-blocking on PRs.

For a **fixture-only** Playwright smoke on `accrue_admin` (not the merge-blocking VERIFY-01 host contract), see [`.github/workflows/accrue_admin_browser.yml`](.github/workflows/accrue_admin_browser.yml).

> **Hex vs `main`:** This repository’s `mix.exs` `@version` values are the numeric SSOT for the `accrue` / `accrue_admin` pair on the branch you are reading. [Hex.pm](https://hex.pm/packages/accrue) lists published artifacts when you are consuming from Hex rather than `main`.

> **`.planning/` milestone labels (`v1.14`, `v1.15`, …):** those names track **maintainer shipping cadence** in Git + planning docs only. They are **not** the public package major line; the public Hex line tracks the `mix.exs` `@version` values on the branch you are reading. See [`RELEASING.md`](RELEASING.md) and [`accrue/guides/upgrade.md`](accrue/guides/upgrade.md).

## Maintenance posture

Accrue now follows a **stable-core / demand-driven expansion** posture: the canonical SaaS billing loop is complete for the declared scope, and we reopen expansion only when evidence shows a concrete adopter failure mode. The **`1.0.x`** line treats the public facade, Fake-backed proofs, and merge-blocking CI contracts as the stability boundary; post-1.0 cadence follows semver discipline (deprecation cycle for breaking changes, see [`RELEASING.md`](RELEASING.md#post-1-0-cadence-maintainer-intent)), and new work is **intake-gated** (security, correctness, linked Hex publishes, or **sourced** friction in the maintainer inventory), not open-ended feature expansion. Read [`accrue/guides/maturity-and-maintenance.md`](accrue/guides/maturity-and-maintenance.md) for the doctrine and explicit reopen triggers: **repeated support issue**, **operational failure**, or **explicit strategy change**.

```bash
# CI-equivalent local gate
cd examples/accrue_host && mix verify.full
```

[Merge-blocking proof, VERIFY-01 commands, and Playwright entry points](examples/accrue_host/README.md#proof-and-verification).

The [CI guide](scripts/ci/README.md) covers required jobs, local commands, and fast failure checks.

## Start here

- [Architecture](accrue/guides/architecture.md) for the outside-in model of host ownership, processor authority, local projections, webhooks, entitlements, Admin, and Portal.
- [Code walkthrough](accrue/guides/code-walkthrough.md) for the same direct-subscribe and webhook route through representative current source.
- [Canonical local demo: Fake](examples/accrue_host/README.md) for the checked-in host app and the shortest path to a first subscription, signed webhook, admin inspection, and focused proof run.
- [Visual walkthrough (Fake screenshots)](examples/accrue_host/README.md#visual-walkthrough-fake-backed) for full-page PNGs of host + mounted admin via Playwright (`npm run e2e:visuals` in `examples/accrue_host`).
- [Package tutorial](accrue/guides/first_hour.md) for the same host-first story in package-facing terms.
- [Core package landing page](accrue/README.md) for install, guide index, and public setup boundaries.
- [Admin package landing page](accrue_admin/README.md) for the downstream admin mount, auth/session, and asset path.

## Packages

- `accrue` is the core billing library. Start there for generated `MyApp.Billing`, webhook wiring, test helpers, and upgrade guidance.
- `accrue_admin` is the mounted LiveView admin UI. Add it after the core billing and signed-webhook path is in place.
- `accrue_portal` is the mounted customer portal UI. Checkout and billing portal stay on one shared facade with provider-honest behavior: Stripe returns upstream hosted URLs, while Braintree returns mounted first-party local checkout and portal URLs through `accrue_portal`.

## Stable first-time setup surface

Supported public setup surfaces for first-time integration:

- `MyApp.Billing`
- `use Accrue.Webhook.Handler`
- `use Accrue.Test`
- `AccrueAdmin.Router.accrue_admin/2`
- `Accrue.Auth`
- `Accrue.ConfigError`

Generated files are host-owned after install. Accrue may refresh pristine stamped files on installer reruns, but user-edited generated files are left alone. Internal schemas, webhook/event structs, reducer modules, worker internals, and demo-only helpers are not app-facing APIs.

## Validation modes

- `Canonical local demo: Fake` keeps the front door deterministic and credential-free.
- `Provider parity: Stripe test mode` proves hosted Checkout behavior, signed Stripe webhook delivery, SCA/3DS branches, and response-shape drift that Fake does not cover.
- `Advisory/manual: live Stripe` is for final app-specific confidence before shipping your own product, not for evaluating Accrue or passing the normal release lane.

## Where to go next

- [Production readiness — ship checklist (before live Stripe / production)](accrue/guides/production-readiness.md)
- [examples/accrue_host/README.md](examples/accrue_host/README.md)
- [accrue/guides/first_hour.md](accrue/guides/first_hour.md)
- [accrue/README.md](accrue/README.md)
- [accrue_admin/README.md](accrue_admin/README.md)
- [CONTRIBUTING.md](CONTRIBUTING.md)
- [SECURITY.md](SECURITY.md)
- [RELEASING.md](RELEASING.md)
