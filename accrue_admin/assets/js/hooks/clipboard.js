import { showToast } from "../toast.js";

// Registered LiveView hook for click-to-copy controls. Each mounted node owns
// one handler, so controls added by LiveView patches keep their behavior.
let generatedButtonId = 0;

function ensureButtonId(button) {
  if (button.id) return button.id;
  if (button.dataset.clipboardControlId) return button.dataset.clipboardControlId;

  let id;
  do {
    generatedButtonId += 1;
    id = `ax-clipboard-button-${generatedButtonId}`;
  } while (typeof document !== "undefined" && document.getElementById(id));

  button.id = id;
  button.dataset.clipboardControlId = id;
  return id;
}

function recoveryFor(button) {
  const parent = button.parentElement;
  if (!parent) return null;
  return Array.from(parent.querySelectorAll("[data-clipboard-recovery-for]")).find(
    (field) => field.dataset.clipboardRecoveryFor === button.id
  ) || null;
}

function updateControls(button, recoveryId) {
  const ids = new Set((button.getAttribute("aria-controls") || "").split(/\s+/).filter(Boolean));
  ids.add(recoveryId);
  button.setAttribute("aria-controls", Array.from(ids).join(" "));
}

function removeControls(button, recoveryId) {
  const ids = (button.getAttribute("aria-controls") || "")
    .split(/\s+/)
    .filter((id) => id && id !== recoveryId);
  if (ids.length) button.setAttribute("aria-controls", ids.join(" "));
  else button.removeAttribute("aria-controls");
}

function hideRecovery(button) {
  const field = recoveryFor(button);
  if (!field) return;
  field.hidden = true;
  field.value = "";
  removeControls(button, field.id);
}

function exposeRecovery(button, label, text) {
  const parent = button.parentElement;
  if (!parent || typeof document === "undefined") return;

  const buttonId = ensureButtonId(button);
  let field = recoveryFor(button);
  if (!field) {
    field = document.createElement("textarea");
    field.id = `${buttonId}-clipboard-recovery`;
    field.dataset.clipboardRecoveryFor = buttonId;
    field.className = "ax-clipboard-recovery";
    field.readOnly = true;
    field.setAttribute("readonly", "");
    field.rows = 2;
    if (button.nextSibling) parent.insertBefore(field, button.nextSibling);
    else parent.append(field);
  }

  field.setAttribute("aria-label", `Full ${label}`);
  field.value = text;
  field.hidden = false;
  updateControls(button, field.id);
}

function dispatch(button, type, text) {
  if (type === "clipboard:copied") {
    hideRecovery(button);
    const label = button.dataset.clipboardLabel || "text";
    const message = `Copied ${label} to clipboard`;
    button.dataset.copied = "true";
    showToast(message);
    button.dispatchEvent(new CustomEvent(type, { bubbles: true }));
    return;
  }

  delete button.dataset.copied;
  const label = button.dataset.clipboardLabel || "text";
  exposeRecovery(button, label, text);
  showToast("Could not copy. Select the text to copy it manually.");
  button.dispatchEvent(new CustomEvent(type, { bubbles: true, detail: { text } }));
}

async function copyFrom(button) {
  const text = button.dataset.clipboardText || "";
  hideRecovery(button);
  delete button.dataset.copied;
  if (typeof navigator === "undefined" || typeof navigator.clipboard?.writeText !== "function") {
    dispatch(button, "clipboard:failed", text);
    return;
  }

  try {
    await navigator.clipboard.writeText(text);
    dispatch(button, "clipboard:copied", text);
  } catch {
    dispatch(button, "clipboard:failed", text);
  }
}

export const Clipboard = {
  mounted() {
    if (this.clipboardClickHandler) return;
    this.clipboardClickHandler = () => copyFrom(this.el);
    this.el.addEventListener("click", this.clipboardClickHandler);
  },

  destroyed() {
    if (this.clipboardClickHandler) {
      this.el.removeEventListener("click", this.clipboardClickHandler);
      this.clipboardClickHandler = null;
    }
  }
};

export function initClipboardControls() {
  if (typeof document === "undefined") return;
  document.querySelectorAll('[data-clipboard-text]:not([phx-hook="Clipboard"])').forEach((button) => {
    if (button.dataset.clipboardBound === "true") return;
    button.dataset.clipboardBound = "true";
    button.addEventListener("click", () => copyFrom(button));
  });
}
