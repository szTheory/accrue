#!/usr/bin/env bash
# Shift-left gate: Cadence identity, entry routes, and README VERIFY-01 prose stay aligned with source + CI.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readme="${repo_root}/examples/accrue_host/README.md"
product_doc="${repo_root}/PRODUCT.md"
root_readme="${repo_root}/README.md"
first_hour="${repo_root}/accrue/guides/first_hour.md"
demo_brand="${repo_root}/examples/accrue_host/lib/accrue_host/demo_brand.ex"
home_template="${repo_root}/examples/accrue_host/lib/accrue_host_web/controllers/page_html/home.html.heex"
page_test="${repo_root}/examples/accrue_host/test/accrue_host_web/controllers/page_controller_test.exs"
router="${repo_root}/examples/accrue_host/lib/accrue_host_web/router.ex"
workflow="${repo_root}/.github/workflows/ci.yml"

if [[ ! -f "${readme}" ]]; then
  echo "verify_verify01_readme_contract: missing ${readme}" >&2
  exit 1
fi

require_substring() {
  local needle="$1"
  local label="$2"
  if ! grep -Fq "${needle}" "${readme}"; then
    echo "verify_verify01_readme_contract: README missing ${label} (expected substring: ${needle})" >&2
    exit 1
  fi
}

require_source_substring() {
  local file="$1"
  local needle="$2"
  local label="$3"
  if [[ ! -f "${file}" ]]; then
    echo "verify_verify01_readme_contract: missing ${file}" >&2
    exit 1
  fi
  if ! grep -Fq "${needle}" "${file}"; then
    echo "verify_verify01_readme_contract: ${file} missing ${label} (expected substring: ${needle})" >&2
    exit 1
  fi
}

require_source_substring "${product_doc}" "fictional Cadence application" "canonical fictional demo identity"
require_source_substring "${root_readme}" "open-source Elixir billing library for Ecto and Phoenix applications" "Accrue product positioning"
require_source_substring "${root_readme}" "For developers:" "developer entry point"
require_source_substring "${root_readme}" "For evaluators:" "evaluator entry point"
require_source_substring "${root_readme}" "Cadence uses \`Accrue.Processor.Fake\` for repeatable local scenarios." "deterministic Fake evidence boundary"
require_source_substring "${root_readme}" "That evidence does not establish live-provider outcomes" "no live-outcome inference"
require_source_substring "${root_readme}" "Cadence/VERIFY-01 identity immediately after checkout, before Node or BEAM setup" "shift-left CI description"
require_source_substring "${root_readme}" "[processor support matrix](.planning/processor-support-matrix.md)" "provider-boundary source link"

require_source_substring "${first_hour}" "generic example only" "host-configurable generic Admin mount"
require_source_substring "${first_hour}" "| \`/admin\` | Accrue Admin | Host-authorized billing operators |" "Cadence operator route"
require_source_substring "${first_hour}" "| \`/billing\` | Cadence personal customer Portal | Signed-in Cadence customers |" "Cadence personal Portal route"
require_source_substring "${first_hour}" "| \`/app/billing\` | Cadence workspace billing | Cadence workspace members |" "Cadence workspace route"
require_source_substring "${first_hour}" "| \`/shared-billing\` | Optional Cadence shared-billing Portal | Customers with a personal or workspace billing context |" "optional Cadence shared-billing route"
require_source_substring "${first_hour}" "[Cadence host README](../../examples/accrue_host/README.md)" "canonical demo entry link"
require_source_substring "${first_hour}" "[optional customer Portal context](../../examples/accrue_host/README.md#optional-customer-portal-context)" "optional Portal ownership explanation"

require_source_substring "${demo_brand}" '@product_name "Cadence"' "canonical customer-facing product name"
require_source_substring "${router}" 'accrue_admin("/admin",' "Cadence operator mount source"
require_source_substring "${router}" 'accrue_portal("/billing",' "Cadence personal Portal mount source"
require_source_substring "${router}" 'accrue_portal("/shared-billing",' "optional Cadence shared Portal mount source"
require_source_substring "${router}" 'live("/app/billing", SubscriptionLive, :show)' "Cadence workspace billing route source"
require_source_substring "${home_template}" 'href={~p"/admin"}' "visible operator navigation link"
require_source_substring "${home_template}" 'href={~p"/billing"}' "visible customer Portal navigation link"
require_source_substring "${home_template}" 'href={~p"/app/billing"}' "visible workspace billing navigation link"
require_source_substring "${home_template}" "AccrueHost.DemoBrand.product_name()" "home renders the canonical brand helper"
require_source_substring "${home_template}" "Customer-facing billing uses Cadence. Operator billing uses Accrue Admin." "customer/operator identity split"
require_source_substring "${page_test}" 'assert html =~ "Cadence"' "existing rendered identity assertion"
require_source_substring "${page_test}" 'assert html =~ ~p"/admin"' "existing operator path assertion"
require_source_substring "${page_test}" 'assert html =~ ~p"/billing"' "existing Portal path assertion"
require_source_substring "${page_test}" 'assert html =~ "/app/billing"' "existing Cadence route assertion"
require_source_substring "${readme}" "Fake-backed preview does not establish live-provider parity or real customer billing outcomes." "example evidence boundary"
require_source_substring "${readme}" "Cadence customer portal" "example customer Portal route"
require_source_substring "${readme}" '`/shared-billing` is a second example' "optional shared-billing route explanation"
require_source_substring "${readme}" "mounted Accrue Admin UI" "example operator route"

verify01_line="$(grep -nE '^[[:space:]]*run: bash scripts/ci/verify_verify01_readme_contract\.sh[[:space:]]*$' "${workflow}" | cut -d: -f1 | head -n1 || true)"
node_line="$(grep -nF 'name: Set up Node (contract guards + tokens harness)' "${workflow}" | cut -d: -f1 | head -n1 || true)"
beam_line="$(grep -nF 'name: Set up BEAM for reference-scenario verification' "${workflow}" | cut -d: -f1 | head -n1 || true)"
deps_line="$(grep -nF 'name: Install Accrue dependencies for reference-scenario verification' "${workflow}" | cut -d: -f1 | head -n1 || true)"
if [[ -z "${verify01_line}" || -z "${node_line}" || -z "${beam_line}" || -z "${deps_line}" ]] || (( verify01_line >= node_line || verify01_line >= beam_line || verify01_line >= deps_line )); then
  echo "verify_verify01_readme_contract: Cadence/VERIFY-01 contract must run before Node setup, BEAM setup, and mix deps.get" >&2
  exit 1
fi

require_substring "VERIFY-01" "VERIFY-01 heading marker"
require_substring "accrue_host_seed_e2e.exs" "E2E seed script path"
require_substring "npx playwright test" "Playwright command"
require_substring "cd examples/accrue_host" "examples/accrue_host cwd instruction"
require_substring "host-integration" "GitHub Actions job name for PR CI"
require_substring "bash scripts/ci/verify_adoption_proof_matrix.sh" "adoption matrix shift-left command in proof intro"
require_substring "bash scripts/ci/accrue_host_uat.sh" "host UAT wrapper command in proof intro"
require_substring "scripts/ci/README.md" "support-contract bundle readme pointer"
require_substring 'accrue` / `accrue_admin` `1.0.0`' "linked 1.0.0 proof needle"
require_substring "mix verify.full" "canonical verify.full gate"
require_substring ".github/workflows/ci.yml" "CI workflow pointer"
require_substring "docs/adoption-proof-matrix.md" "adoption proof matrix doc link"
require_substring "e2e/verify01-admin-a11y.spec.js" "mounted admin axe gate spec path"
require_substring "e2e/verify01-admin-mobile.spec.js" "mobile VERIFY-01 spec path"
require_substring "Mounted admin — mobile shell" "VERIFY-01 mobile shell subsection heading"
require_substring "gateway subscription core" "bounded Braintree support slice wording"
require_substring "Stripe returns upstream hosted checkout and" "provider-honest Stripe hosted wording"
require_substring "Braintree returns mounted local checkout and portal" "provider-honest Braintree mounted wording"
require_substring "swap_plan/3" "swap-plan contract wording"
require_substring "preview_upcoming_invoice/2" "preview contract wording"
require_substring "canonical path where supported" "preview-before-commit wording"
require_substring "explicitly unsupported" "braintree preview unsupported wording"
require_substring "update_customer/2" "bounded customer-update wording"
require_substring "cancel/2" "shared immediate cancellation wording"
require_substring "cancel_at_period_end/2" "scheduled-end split wording"

while IFS= read -r spec_path; do
  [[ -z "${spec_path}" ]] && continue
  if [[ ! -f "${repo_root}/examples/accrue_host/${spec_path}" ]]; then
    echo "verify_verify01_readme_contract: README references missing spec file: ${spec_path}" >&2
    exit 1
  fi
done < <(grep -oE 'e2e/verify01-[a-zA-Z0-9_-]+\.spec\.js' "${readme}" | sort -u)

if grep -Eq 'Stripe-only|remain Stripe-only' "${readme}"; then
  echo "verify_verify01_readme_contract: README still contains stale Stripe-only wording" >&2
  exit 1
fi

if grep -Eq 'verify_package_docs\.sh|verify_v1_17_friction_research_contract\.sh|verify_core_admin_invoice_verify_ids\.sh' "${readme}"; then
  echo "verify_verify01_readme_contract: README drifted back to an inline docs-contracts-shift-left inventory" >&2
  exit 1
fi

# Negative: VERIFY-01 section must not advise storing sk_live without explicit negation.
if awk '
  /^#{2,3} VERIFY-01/ { in_block = 1; next }
  in_block && /^## / { exit 0 }
  in_block && /sk_live/ {
    line = $0
    if (line !~ /[Dd]o not|[Dd]on'\''t|[Nn]ever|[Aa]void/) {
      print FILENAME ":" FNR ": VERIFY-01 section mentions sk_live without do not / never / avoid: " line
      exit 1
    }
  }
' "${readme}"; then
  :
else
  exit 1
fi

echo "verify_verify01_readme_contract: OK"
