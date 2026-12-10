# Terms and corrections from the Accrue brand book

Written while making the new Accrue brand book (kept in `brandbook-v2/`; published at https://sztheory.github.io/accrue-brand/). The author read the README, guides and design notes closely, and noticed places where the project's words and behavior disagree with each other or with what billing developers say. This note lists them plainly, without blame: most come from a project growing its vocabulary quickly. Everything here is a suggestion. The maintainers decide what to change and how, through the project's normal process.

Counts below come from reading, not from a full search of the repository. The grep line in section 3 gives real numbers.

## 1. Term table

The book now writes these words one way. "Where to change" is where the old wording was seen.

| Use | Instead of (found) | Where to change |
|---|---|---|
| Mix (the tool, in prose); `mix` only for commands | "mix tasks", "run mix verify" in running text | README, guides |
| test payment processor; `Accrue.Processor.Fake` only where the module is meant | "Fake processor", "Fake-backed", "the Fake" | README, guides, captions |
| demo app (a realistic one, see 2.4) | "proof path", "Proof you can run" (5 uses seen in README and guides) | README, guides |
| Pending, Paid, Failed (Refunded and Active are also "paid" outcomes) | "observed", "confirmed" as status words | design notes, any status copy |
| No update (gray) | "Not known", "evidence missing or stale" | Accrue Admin status text, if used there |
| records in your own database | "Ecto projections", "local projections", "projection" in user-facing prose | README, guides; keep "projection" in architecture docs |
| subscriptions, invoices and payments | "billing state" (the incumbent tagline "Billing state, modeled clearly." too) | README, Hex description, social text |
| payment processor, or Stripe or Braintree when one is meant | bare "processor", "payment provider" | prose; `Accrue.Processor` stays in code |
| support and billing staff | "operators" | Accrue Admin copy, docs |
| your app's own `MyApp.Billing` module | "billing facade" | pitch and README; "facade" is fine in architecture guides |
| "so you never lose a billing event" | "append-only event ledger" | descriptions; the exact term can stay in the long description |
| your app keeps its own routes, auth and config; Accrue handles subscriptions, invoices, payments and webhooks behind it | "ownership boundaries", "billing engine" | pitch, descriptions, docs landing page |
| a ready-made admin dashboard (first mention), then Accrue Admin; a white-labeled customer portal | "mounted admin", bare "admin" | README, Hex description, guides |
| host app | "host", "parent app", "consumer", "client" | prose |
| each customer's feature access (their entitlements) | "entitlements" with no explanation | long description, glossary |
| send a signed webhook; create a subscription | "post a webhook", uppercase POST outside HTTP examples; "start a subscription" | guides |
| no money actually moves (describing the test processor) | "no money moves" | guides |

Pending versus Paid: Stripe and Braintree already use these words, so Accrue's screens then match the processors' dashboards. Statuses such as Paid, Refunded and Active are separate statuses, so do not join them with commas in docs (a comma can be part of a status's own text).

## 2. Findings from the book work

Priority is a suggestion: High means an end customer could see the wrong thing.

1. **`business_name` defaults to "Accrue" (High).** The branding config's `business_name` default is "Accrue", so a host app that forgets to set it shows Accrue's name on its own customers' invoices, emails and billing pages. Suggested action: require the setting (fail at boot or compile time with a clear message). The book's rule is that nothing from Accrue appears on customer-facing surfaces unless the host asks for it.
2. **Currency display (Medium; to confirm).** The book writes `USD 588.00` in Accrue Admin and in docs (code in its own column, figures right-aligned so decimals stack), which suits support staff and many currencies. Customer-facing surfaces (billing portal, invoice PDFs, emails) should use the host app's locale and style: `$588.00`, `588,00 €`. This was not checked: what Accrue does today. Suggested action: check the invoice template and the portal; if one style is used for both audiences, split them.
3. **Accrue Admin branding defaults and the white-label switch (Medium; needs a product decision).** The book assumes this: by default Accrue Admin shows Accrue's own brand (the lockup alone in the header, no "Admin" beside it, Accrue's green for actions). A host app that white-labels it replaces the header with its own name or logo and sets its own accent: one name in the header, never both, with a small "Accrue vX" in the sidebar footer. Radius (6 px), flat surfaces and hairlines instead of shadows are Accrue's defaults that a host can override in the Admin theme. Customer-facing surfaces stay host-branded by default. Suggested action: decide whether you agree; if so, the library needs the default, the switch and the footer text. The book calls the setting `:admin_branding`; confirm that matches a real option or confirm the real name. Earlier sample screens showed the host name, Accrue's symbol and the words "Accrue Admin" stacked, which read as busy.
4. **Example host app name (Low).** The book's examples use a fictional team task tracker called Taskly, with invoices numbered `TSK-2026-0412`, instead of Cadence, so a reader sees at once that it is an ordinary SaaS. Suggested action: rename the example app, or ask for the book to switch back. Check that the name is fine for a public demo.
5. **Sample customers (Low).** Use plain, obviously fictional customers that say what the business is (for example Acme Bakery and Riverside Dental) instead of real-sounding company names (Northwind Labs, Tidewater Systems). Also check sample data for possessive typos on names that do not end in s ("Riverside Dental's", not "Riverside Dental'").
6. **Evaluators' second question (Medium).** Evaluators ask "can I get going easily?" and "can I depend on it for years?" The README and HexDocs landing page can answer the second with evidence rather than adjectives: release cadence and changelog, upgrade guides between versions, supported Elixir, Phoenix and processor versions, how to configure unusual cases (proration, trials, multiple currencies, custom invoice numbering), and where to get help. This was not checked: what the landing page shows today.
7. **Write each audience's task, not Accrue's architecture (Medium).** Suggested framing for README, guides and Hex copy: developers want subscriptions and payments in their own database, so their app always knows which customers have paid, with setup in a few Mix commands and a way to test the whole flow without real payments; evaluators want to set it up in their own app in minutes and tell if it is a good fit (there is no trial for open source, so do not imply one); support and billing staff want to look up a customer in Accrue Admin, see their plan and what they owe, and fix the problem without asking an engineer. Staff-facing copy should not say "modules".
8. **Status copy in Accrue Admin (Low).** Present tense, no promises: "Refund requested. Stripe hasn't confirmed it yet. The status updates when the webhook arrives." A button or link on its own has no final period. Use "Cancel at period end" and "Retry payment" style labels, never "Submit" or "OK".
9. **Old brand files (Medium, if you adopt the book).** The book lists what to replace: the four-step stair mark with its favicons and subtitle lockup, the name set in Geist Regular as a logo, cobalt `#5D79F6` as the accent, moss as both brand color and the paid status, and the June 2026 `brandbook` tokens. The new files are in the book's assets folder.
10. **Possible designer jargon in docs (Low).** If any docs reuse brand guidance, look for printers' and designers' words (ground, plate, rule, mask, "holds 4.5:1") and write them plainly.

Not verified: the code-color stylesheet for HexDocs that ships with the book (`accrue-exdoc.css`) has not been tried in a real ExDoc build.

## 3. Optional Vale file

If the project already uses Vale, this flags the retired wording in docs. Save as `.vale/styles/Accrue/Terms.yml`:

```yaml
extends: substitution
message: "Consider '%s' instead of '%s'."
link: https://sztheory.github.io/accrue-brand/
level: suggestion
ignorecase: true
swap:
  proof path: demo app
  proof you can run: a demo app you can try
  fake-backed: backed by the test payment processor
  fake processor: test payment processor
  billing state: subscriptions, invoices and payments
  billing engine: Accrue handles subscriptions, invoices, payments and webhooks
  ownership boundaries: your app keeps its own routes, auth and config
  payment provider: payment processor
  ecto projections: records in your own database
  local projections: records in your own database
  append-only event ledger: a permanent history of every billing event
  billing facade: your app's own MyApp.Billing module
  mounted admin: ready-made admin dashboard
  not known: No update
  operators: support and billing staff
```

The last two entries match ordinary words and will be noisy; delete them if so. Usage: add these lines to `.vale.ini`, then run `vale README.md guides`.

```ini
StylesPath = .vale/styles
MinAlertLevel = suggestion
[*.md]
BasedOnStyles = Accrue
```

Vale skips code spans and code blocks in Markdown, so `Accrue.Processor.Fake` should not be flagged. Without Vale, a quick count: `grep -rniE "proof path|fake-backed|billing state|projection" README.md guides`. Keep architecture docs out of the Vale scope if they use "projection" or "facade" on purpose.

## 4. What this note does not ask

- No renaming of modules, functions or packages. `Accrue.Processor.Fake` and the rest of the code can stay as they are; this is about prose and user-facing text.
- No bulk rewrite, release or deadline. Pick the High item and whatever else is cheap.
- No change you disagree with. The book follows the maintainers' decisions: if you keep a term or reject the Accrue Admin default, say so and the book can be changed to match.
- No claim that the repository has been fully audited. Sections 1 and 2 are what was seen while reading.
