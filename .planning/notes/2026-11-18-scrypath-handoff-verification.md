---
date: "2026-11-18 19:22"
promoted: false
---

# Scrypath handoff: verified Accrue takeaways

Provenance for the handoff claims below: **Scrypath handoff, 2026-11-18**. Evidence grades are V (run/fetch), R (read local source/history), W (primary web source), and U (not verified). “Confirmed,” “hypothesis,” and “rejected” describe the result for this repository, not the truth of the survey's other-project claims.

## Confirmed

- **R — Confirmed; drift-detection bug, tracked in the pending backlog.** `brandbook/tokens/harness/parity-check.mjs` reads the v1 `brandbook/tokens/tokens.json` and scopes only `html.accrue-admin` / `[data-theme="dark"]`. The Accrue v2 light/dark/system profile palettes are embedded under `data-admin-profile="accrue"` in `accrue_admin/assets/css/theme.css`; `theme_test.exs` checks selected hex strings and contrast but does not compare them with `brandbook-v2/tokens.json`. The parity check can therefore pass while the v2 palette drifts. See [token parity todo](../todos/pending/2026-11-18-add-admin-brand-v2-token-parity.md).
- **R/W — Confirmed affected dependency locks; coordinated upgrade is tracked.** All four Elixir lockfiles pin Plug 1.20.3, below the OSV fix at 1.20.4; the host example enables `Plug.Parsers` with `:multipart` in `examples/accrue_host/lib/accrue_host_web/endpoint.ex`. All four lock Ecto versions in the EEF advisory's affected range (`accrue` 3.14.2; the other three 3.13.6). The advisory fixes at 3.14.3. Local source has no `json_extract_path` / `splice` call, so the Ecto package exposure is confirmed but that query-cache trigger is not demonstrated here. See [Plug advisory](https://osv.dev/vulnerability/EEF-CVE-2026-120287), [Ecto advisory](https://osv.dev/vulnerability/EEF-CVE-2026-118391), and [dependency todo](../todos/pending/2026-11-18-update-advisory-affected-hex-dependencies.md).
- **R — Confirmed safe local macro pattern; no fix needed.** `AccrueAdmin.Router` calls `Code.ensure_loaded?(PhoenixStorybook.Router)` in the macro helper before constructing the quoted AST that imports and mounts Storybook. Keep optional module checks outside returned quotes when adding optional compile-time routes. This guard is already explained in `accrue_admin/lib/accrue_admin/router.ex`.
- **R — Confirmed Storybook capability; no bug implied.** The installed phoenix_storybook 1.2.0 page-story contract accepts ordinary `render/1` returning `~H`; `Phoenix.LiveViewTest.__render_component__/4` is an Accrue implementation choice, not a library requirement. See `accrue_admin/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex` and `storybook/pages/`.

## Hypothesis to test

- **R/U — Hypothesis; do not backlog the estimate yet.** Literal UI strings outside `AccrueAdmin.Copy` exist and no repository-wide AST-based copy gate was found, but the handoff's 40–45% estimate and proposed scanner aren't established against current sources. Quantify a representative scope and exception policy before choosing a scanner.
- **R/U — Hypothesis; do not add a generic hard gate yet.** The survey's progress guard and gate-cap proposals are not verified by Accrue's cross-project evidence. Local Admin policy already requires inventory-first work, bounded evidence and measured iteration. Add a new stop rule only if a local cycle shows a repeatable failure that existing policy misses.
- **R/W — Hypothesis; no actionable issue established.** `cloak` 1.1.4 and `cloak_ecto` 1.3.0 are in the host example lock, but repository source does not configure or call the cited AES-CTR / password-hash paths. Presence in a lockfile alone does not establish use of the affected routines. Recheck if those paths become explicit in local code.
- **U — Not checkable from this checkout.** Repository-level default Actions permissions and remote Dependabot coverage are GitHub settings; local workflow files cannot establish them.

## Rejected or already covered

- **R/W — Rejected as an active Storybook advisory concern.** Accrue locks phoenix_storybook 1.2.0 and declares it `only: [:dev, :test]`; the cited GHSA advisories are fixed from 1.1.0. The E2E server binds loopback. See [RCE advisory](https://github.com/phenixdigital/phoenix_storybook/security/advisories/GHSA-55hg-8qxv-qj4p), [atom exhaustion advisory](https://github.com/phenixdigital/phoenix_storybook/security/advisories/GHSA-833p-95jq-929q), `accrue_admin/mix.exs`, and `accrue_admin/test/support/e2e_server.ex`.
- **R — Contradicted for this repository.** No workflow uses `ubuntu-latest`; browser jobs pin `ubuntu-24.04`. The action-pin checker accepts both `uses:` list items and named-step `uses:` entries (`scripts/ci/verify_ci_efficiency_contract.mjs`).
- **R — Rejected as a reliable cost argument.** The handoff calls the root `admin_catalog.ex` a ~9,000-line file, but it is 979 lines; the split catalog modules total 10,143 lines. Local Phase 256.1 records a complete lane near 12 minutes and tracked evidence around 113 MB, not the handoff's 17 minutes / 46 MB. Use the existing phase records for current cost decisions.
- **R — Confirmed but already captured; no duplicate lesson added.** Phase 257 customer-first implementation preceded the inventory/design review by five days. Existing ROADMAP and durable Admin instructions already make the inventory a prerequisite to polish; see commits `1deb0671d`, `cec59c321`, and the Phase 256.1/257 planning records.
