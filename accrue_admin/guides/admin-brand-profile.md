# Accrue Admin brand profile

The `:accrue` Admin profile is an opt-in package identity for the mounted
operator shell. It applies a scoped palette and type roles to the existing Admin
surface. It does not change the customer-facing `:branding` configuration, the
Portal's shared brand stylesheet, route content, or the default identity of
hosts that have not opted in.

```elixir
config :accrue,
  admin_branding: [profile: :accrue]
```

The schema accepts `profile: :accrue` plus `app_name`, `logo_url`,
`accent_color`, and `theme`. The selected root is
`html.accrue-admin[data-admin-profile="accrue"]`; palette and typography
overrides stay inside that Admin root. Source paths below identify the approved
`brandbook-v2` provenance. Runtime requests use only package-owned files.

For opaque Admin accent colors, filled controls choose the higher-contrast
foreground between white and `#111418` using WCAG relative luminance. The
selected `profile: :accrue` accepts explicit opaque `#rgb` and `#rrggbb` accent
overrides. It rejects eight-digit alpha overrides because the contrast
calculation does not composite them against every possible theme surface. The
shared `:branding` schema and no-profile legacy Admin configuration continue to
accept alpha colors for compatibility. Customer branding and Portal behavior
are unchanged.

## Compatibility and precedence

| Configuration | Resolved Admin behavior | Runtime result and test seam |
| --- | --- | --- |
| `:admin_branding` unset | Backwards-compatible label, logo, and accent from `:branding`; Admin theme defaults to `:system`. | Legacy Admin chrome remains host-derived. [Core fallback test](../../accrue/test/accrue/config_branding_test.exs) and [Admin brand plug test](../test/accrue_admin/theme_test.exs). |
| `admin_branding: []` | Same host-derived fallback as unset. | Empty configuration does not opt in. [Unset and empty test](../../accrue/test/accrue/config_branding_test.exs). |
| Legacy partial override, such as `app_name: "Operations"` | Uses the supplied Admin key and the legacy Admin schema defaults for omitted keys: no logo, `#5D79F6`, and `:system`. No profile marker is added. | Existing no-profile inline accent, nonce, and layout remain in place. [Partial override test](../../accrue/test/accrue/config_branding_test.exs) and [legacy root layout test](../test/accrue_admin/theme_test.exs). |
| Legacy full override | Uses the supplied `app_name`, `logo_url`, `accent_color`, and `theme`; no profile marker is added. | Existing host-owned Admin configuration remains available. [Partial and full legacy test](../../accrue/test/accrue/config_branding_test.exs). |
| `admin_branding: [profile: :accrue]` | Resolves to “Accrue Admin”, no external logo, the profile accent identity, and `:system`. | Profile marks, palette, and type roles are selected. Theme-aware CSS supplies default action colors; profile defaults are not emitted as inline accent overrides. [Profile resolver test](../../accrue/test/accrue/config_branding_test.exs), [theme tests](../test/accrue_admin/theme_test.exs), and [mounted Dashboard test](../test/accrue_admin/live/dashboard_live_test.exs). |
| Explicit `app_name` with the profile | Replaces only the displayed Admin name; the profile palette and theme remain selected. | The label is used as the profile mark's accessible name. [Explicit identity test](../../accrue/test/accrue/config_branding_test.exs) and [mounted shell test](../test/accrue_admin/live/dashboard_live_test.exs). |
| Explicit `logo_url` string with the profile | The host logo takes precedence over profile sidebar marks. | The configured URL is rendered with the resolved Admin name as its alternative text. [Logo override test](../test/accrue_admin/theme_test.exs). |
| Explicit `logo_url: nil` or `logo_url: ""` with the profile | Both values resolve to no external host logo. The profile marks remain the fallback; key presence is retained in resolver provenance. | The logo behavior is the same visually as profile default, while the resolved `logo_url_explicit?` flag records the host's supplied key. [Nil and empty logo cases](../../accrue/test/accrue/config_branding_test.exs) and [profile theme/identity test](../test/accrue_admin/theme_test.exs). |
| Explicit opaque `accent_color` with the profile | Opaque `#rgb` and `#rrggbb` host values and their computed contrast value win by supplied-key provenance. Eight-digit alpha values fail config validation. | Runtime declarations are scoped to the selected Admin root. [Accent precedence test](../test/accrue_admin/theme_test.exs), [config validation test](../../accrue/test/accrue/config_branding_test.exs), and [mounted shell test](../test/accrue_admin/live/dashboard_live_test.exs). |
| Alpha accent without the profile | Shared `:branding` and no-profile legacy Admin configuration continue accepting `#rrggbbaa`. | Compatibility is covered by config validation tests; the opt-in profile's opacity rule does not narrow shared or legacy inputs. |
| Explicit `theme: :system` with the profile | Follows the saved operator preference or OS preference and leaves the theme picker available. | System-dark selects the same token map as explicit dark. [Theme resolver and CSS tests](../test/accrue_admin/theme_test.exs). |
| Explicit `theme: :light` or `:dark` with the profile | Forces the selected mode regardless of the preference cookie and hides the picker. | Identity/profile selection remains independent from theme selection. [Forced theme tests](../../accrue/test/accrue/config_branding_test.exs) and [Admin theme tests](../test/accrue_admin/theme_test.exs). |
| Combined profile overrides | Supplied name, logo, accent, and theme values each override their profile default; omitted values keep profile behavior. Explicit `nil` and empty logo values remain distinguishable as supplied keys. | [Normalized and combined override cases](../../accrue/test/accrue/config_branding_test.exs), [request/root tests](../test/accrue_admin/theme_test.exs), and [mounted Dashboard test](../test/accrue_admin/live/dashboard_live_test.exs). |
| Portal with the profile selected | The Portal continues to read host `:branding`, including its own theme policy, logo, accent, secondary color, and font stack. | No Admin marker, Admin stylesheet, or Admin asset route is added to the Portal. [Portal isolation test](../../accrue_portal/test/accrue_portal/admin_profile_isolation_test.exs). |

The core `:branding` schema remains the customer-billing source for emails,
PDFs, and the Portal. Its `theme` key is the Portal policy. The Admin shell reads
`:admin_branding[:theme]`, independently. Existing no-profile behavior and the
shared core `brand.css` bytes are checked by the Admin theme suite.

## Palette and semantic roles

The profile maps the approved colors into existing `--ax-*` semantic roles in
[`assets/css/theme.css`](../assets/css/theme.css). Explicit light and dark
selectors and the system `prefers-color-scheme: dark` branch are all scoped to
the selected Admin root. System-dark and explicit dark use the same token map.

| Role | Light | Dark |
| --- | --- | --- |
| Base surface | Ledger Paper `#F3EEDF` | Ledger Green `#17392D` |
| Elevated surface | Folio `#FBF8F0` | Felt `#1F4538` |
| Primary text | Ledger Green `#17392D` | Ledger Paper `#F3EEDF` |
| Muted text | Pencil `#5B6A60` | Sage `#A7BCAE` |
| Default action background / text | Ledger Green `#17392D` / Ledger Paper `#F3EEDF` | Mint Line `#8FCBAA` / Ledger Green `#17392D` |
| Success / paid | `#2E6B4E` | `#8FCBAA` |
| Warning / pending | `#7D5A1F` | `#D1A24E` |
| Danger / failed | `#A33A2C` | `#F0937F` |
| Informational | `#1C5277` | `#9FCBE6` |
| Neutral | `#5B6A60` | `#A7BCAE` |

Statuses retain visible words as well as distinct semantic colors; color alone
does not communicate whether an invoice or payment succeeded. Line Green
`#3F8A68` is reserved for graphics and is not used for small text. Existing
collection and detail content remains in place.

### Deterministic token-pair contrast

The following source-token pairs are calculated with WCAG relative luminance
and the contrast-ratio formula. Each text pair is checked against **4.5:1 for
normal text**. These are deterministic token calculations; they are separate
from the served-browser measurements below.

| Foreground / background role | Light ratio | Dark ratio | Threshold | Evidence |
| --- | ---: | ---: | ---: | --- |
| Primary / base surface | 10.91:1 | 10.91:1 | 4.5:1 | CSS token calculation |
| Primary / elevated surface | 11.92:1 | 9.21:1 | 4.5:1 | CSS token calculation |
| Muted / base surface | 4.93:1 | 6.30:1 | 4.5:1 | CSS token calculation |
| Action text / default action background | 10.91:1 | 6.80:1 | 4.5:1 | CSS token calculation |
| Success text / status surface | 5.94:1 | 5.74:1 | 4.5:1 | CSS token calculation |
| Warning text / status surface | 5.90:1 | 4.57:1 | 4.5:1 | CSS token calculation |
| Danger text / status surface | 6.19:1 | 4.67:1 | 4.5:1 | CSS token calculation |
| Informational text / status surface | 7.84:1 | 6.18:1 | 4.5:1 | CSS token calculation |
| Neutral text / status surface | 5.38:1 | 5.31:1 | 4.5:1 | CSS token calculation |
| Success text / solid status | 5.44:1 | 6.80:1 | 4.5:1 | CSS token calculation |
| Warning text / solid status | 5.90:1 | 5.42:1 | 4.5:1 | CSS token calculation |
| Danger text / solid status | 6.19:1 | 5.53:1 | 4.5:1 | CSS token calculation |
| Informational text / solid status | 7.84:1 | 7.33:1 | 4.5:1 | CSS token calculation |
| Neutral text / solid status | 10.91:1 | 6.30:1 | 4.5:1 | CSS token calculation |

[`ThemeTest`](../test/accrue_admin/theme_test.exs) reads the palette source,
checks every pair above against the WCAG calculation, compares explicit dark
with system-dark, and verifies the exact served CSS contains the profile scope
while the shared core stylesheet remains byte-identical.

### Served-browser contrast

Playwright measured actual computed foreground colors against the resolved
background colors on the served Admin shell at `/billing` in installed Google
Chrome. The body gradient is disabled inside the opted-in Accrue profile so
body text is rendered on the selected palette base in light, explicit dark, and
system-dark modes. Each listed pair passed its 4.5:1 normal-text or 3:1
large-text threshold.

| Rendered role | Light | Dark | System-dark | Threshold |
| --- | ---: | ---: | ---: | ---: |
| Body copy | 4.93:1 | 6.30:1 | 6.30:1 | 4.5:1 |
| Page heading | 10.91:1 | 10.91:1 | — | 3:1 |
| Active navigation | 9.60:1 | 7.25:1 | — | 4.5:1 |
| Selected theme action | 11.74:1 | 9.93:1 | — | 4.5:1 |
| Action link | 10.91:1 | 8.06:1 | — | 4.5:1 |
| Hovered navigation | — | 8.31:1 | — | 4.5:1 |
| Invoice ID | — | — | 5.31:1 | 4.5:1 |
| Invoice status “Open” | — | — | 9.21:1 | 4.5:1 |
| Invoice amount | — | — | 10.91:1 | 4.5:1 |

Keyboard focus on the dark theme action was visible with a 2 px solid outline
and a 4 px outer shadow. The light, dark, and system-dark screenshots, detailed
computed pairs, font checks, and served resource responses are recorded in the
[Plan 256-06 rendered evidence](../../.planning/phases/256-brand-aligned-admin-shell-navigation/256-RENDERED-EVIDENCE.md).
The browser used synthetic E2E fixtures; these results do not establish adopter
preferences or live-provider outcomes.

## Source-to-package asset inventory

The source files are provenance only; consumers load the copies shipped by
`accrue_admin`. SHA-256 values below match the approved source and package bytes.
The Admin asset handler uses a content-derived MD5 in each versioned URL and
ETag. The routes shown use `/billing` as the mount path; substitute the host's
actual mount. Font and mark routes are registered from the finite inventory in
[`AccrueAdmin.Assets`](../lib/accrue_admin/assets.ex) and return the package
bytes with immutable caching.
The profile stylesheet itself is served at `/billing/assets/css-<md5>` (for
this build, `css-33786889fe2047df9fc3636de809d73e`); its hash changes when the
committed CSS bundle changes.

| Asset / role | Supplied source | Shipped package path | Weight / format | SHA-256 | Example mounted route hash |
| --- | --- | --- | --- | --- | --- |
| Light profile symbol; sidebar and favicon | `brandbook-v2/assets/logo/accrue-symbol-32-light.svg` | `priv/static/brand/accrue-symbol-32-light.svg` | SVG, 32 px | `4a0849d480a187dfa577a7228b05b5f2650ea06dc9d6536ca3697e4da517611e` | `/billing/assets/accrue-symbol-32-light.svg?v=aa28343fc9491be2c097bfd95309f741` |
| Dark profile symbol; sidebar and favicon | `brandbook-v2/assets/logo/accrue-symbol-32-dark.svg` | `priv/static/brand/accrue-symbol-32-dark.svg` | SVG, 32 px | `51ec6cda82c61c87202984f0f4eb627f1558c0d4094c33efccedb0eb6c2f7375` | `/billing/assets/accrue-symbol-32-dark.svg?v=6604bfd11b73e66c74e95b2606233bdf` |
| Public Sans; interface text and controls | `brandbook-v2/assets/fonts/web/PublicSans-normal-400-700.woff2` | `priv/static/fonts/PublicSans-normal-400-700.woff2` | WOFF2, normal 400–700 | `c1b6da516e0062e9c2f341b3a51dd2d621d946da72f06c6cfe05fd9d2dd8622d` | `/billing/assets/PublicSans-normal-400-700.woff2?v=45ac3f4b61c187a0e3d9e6ba1198df6a` |
| Besley; title and heading roles | `brandbook-v2/assets/fonts/web/Besley-normal-400-900.woff2` | `priv/static/fonts/Besley-normal-400-900.woff2` | WOFF2, normal 400–900; used at 600 | `f6acafeade510fcd949a828d210b8b917350030eb039e64b20e8c8a7580ed1b1` | `/billing/assets/Besley-normal-400-900.woff2?v=1bfcd48a3387bd13ad0ccc0ee1ef3407` |
| IBM Plex Mono; money, IDs, code, and numeric roles | `brandbook-v2/assets/fonts/web/IBMPlexMono-normal-400.woff2` | `priv/static/fonts/IBMPlexMono-normal-400.woff2` | WOFF2, normal 400 | `c36f509c0a8f9f85f29cb44bc8701d8a9e0b14c499e77a884f789ead7093a7ac` | `/billing/assets/IBMPlexMono-normal-400.woff2?v=814fe1615d4dbc7bbd92d26a6bda0905` |

| OFL notice | Applies to shipped face | Supplied source path | Shipped package path | SHA-256 |
| --- | --- | --- | --- | --- |
| `OFL-PublicSans.txt` | Public Sans normal 400–700 | `brandbook-v2/assets/fonts/OFL-PublicSans.txt` | `priv/static/fonts/OFL-PublicSans.txt` | `157a9e77f7580246e97c769490e2e977ae94399f9d30f4556015c41fe8c28bac` |
| `OFL-Besley.txt` | Besley normal 400–900 | `brandbook-v2/assets/fonts/OFL-Besley.txt` | `priv/static/fonts/OFL-Besley.txt` | `e8d81ba3b06080b764626d4385f319344e102ddf2c08bb4209412ac22d695f69` |
| `OFL-IBMPlexMono.txt` | IBM Plex Mono normal 400 | `brandbook-v2/assets/fonts/OFL-IBMPlexMono.txt` | `priv/static/fonts/OFL-IBMPlexMono.txt` | `7e6b2818edbd8f6a01ae80641cc8f16a51080d08fb4e532be3a0b6f74adb07da` |

[`AssetsTest`](../test/accrue_admin/assets_test.exs) verifies the registered
filename inventory, package response bytes, content type, mounted URL hash,
immutable response headers, and the retained OFL notices.

The profile does not ship the supplied Besley italic face or IBM Plex Mono 500
face because the selected roles do not use them. Existing Geist Sans and Geist
Mono variable resources and their notices remain in the Admin package for
no-profile compatibility; their declarations and fallbacks remain in place.

## Version and source policy

The supplied `brandbook-v2` remains the retained design provenance for these
assets and color values. It is not a consumer runtime dependency. This additive
profile does not change host defaults or adopt a package-major-version migration
commitment. Update the package copies, their notices, the finite asset
descriptors, and this inventory together if a future profile revision changes
the approved resources.
