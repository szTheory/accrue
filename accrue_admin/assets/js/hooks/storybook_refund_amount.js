// Validate and render the pending refund locally in the Storybook frame.
function refundAmount(raw, rules) {
  const amount = raw.trim();
  if (!amount) return { message: rules.required };
  if (amount.length > 32 || !/^-?(?:[0-9]+(?:[.,][0-9]+)?|[.,][0-9]+)$/.test(amount)) {
    return { message: rules.precision };
  }

  const [whole, fraction = ""] = amount.replace(/^-/, "").split(/[.,]/);
  if (fraction.length > rules.digits) return { message: rules.precision };

  const minorUnits = BigInt(whole + fraction.padEnd(rules.digits, "0"));
  if (amount.startsWith("-") || minorUnits === 0n) return { message: rules.positive };
  if (minorUnits > BigInt(rules.max)) return { message: rules.balance };
  return { minorUnits };
}

function validate(form, rules) {
  const input = form.elements.namedItem("amount");
  const { message, minorUnits } = refundAmount(input.value, rules);
  const error = form.querySelector(".ax-refund-field-error");
  const hint = form.querySelector(".ax-refund-field-hint");
  error.textContent = message || "";
  input.setAttribute("aria-describedby", message ? error.id : hint.id);
  if (message) input.setAttribute("aria-invalid", "true");
  else input.removeAttribute("aria-invalid");

  form.querySelector('button[type="submit"]').disabled = Boolean(message);
  return minorUnits;
}

export function validatePreviewRefundAmount(event) {
  const input = event.target;
  const form = input.form;
  if (input.name !== "amount" || !form?.dataset.storybookRefundValidation) return;

  validate(form, JSON.parse(form.dataset.storybookRefundValidation));
}

export function submitPreviewRefund(event, viewport) {
  event.preventDefault();
  const form = event.target;
  const rules = JSON.parse(form.dataset.storybookRefundValidation);
  const minorUnits = validate(form, rules);
  if (minorUnits === undefined) return;

  const outcome = viewport.querySelector("[data-storybook-refund-result]");
  const latest = outcome.querySelector("[data-new-refund]");
  const amount = latest.querySelector(".ax-payment-refund-amount .ax-money");
  const reason = latest.querySelector(".ax-payment-refund-reason");
  const selected = form.elements.namedItem("reason").selectedOptions[0];
  const formatter = new Intl.NumberFormat(amount.dataset.locale, {
    style: "currency",
    currency: rules.currency
  });

  amount.textContent = formatter.format(Number(minorUnits) / 10 ** rules.digits);
  reason.textContent = selected.dataset.refundHistoryLabel || "";
  reason.hidden = !reason.textContent;
  outcome.hidden = false;
  viewport.querySelector("[data-ax-primary-action]").hidden = true;
  return outcome;
}
