import { showToast } from "../toast.js";

// Registered LiveView hook for click-to-copy controls. Each mounted node owns
// one handler, so controls added by LiveView patches keep their behavior.
let generatedButtonId = 0;
const buttonStates = new WeakMap();

function stateFor(button) {
  let state = buttonStates.get(button);
  if (!state) {
    state = { activation: 0, lifecycle: null };
    buttonStates.set(button, state);
  }
  return state;
}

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
  const region = button.closest("[data-ax-toast-region]");
  if (type === "clipboard:copied") {
    hideRecovery(button);
    const label = button.dataset.clipboardLabel || "text";
    const message = `Copied ${label} to clipboard`;
    button.dataset.copied = "true";
    showToast(message, { region });
    button.dispatchEvent(new CustomEvent(type, { bubbles: true }));
    return;
  }

  delete button.dataset.copied;
  const label = button.dataset.clipboardLabel || "text";
  exposeRecovery(button, label, text);
  showToast("Could not copy. Select the text to copy it manually.", { region });
  button.dispatchEvent(new CustomEvent(type, { bubbles: true, detail: { text } }));
}

async function copyFrom(button) {
  const state = stateFor(button);
  const lifecycle = state.lifecycle;
  const activation = ++state.activation;
  const text = button.dataset.clipboardText || "";
  const label = button.dataset.clipboardLabel || "text";
  const isCurrent = () =>
    button.isConnected !== false &&
    state.activation === activation &&
    state.lifecycle === lifecycle &&
    (!lifecycle || lifecycle.active) &&
    (button.dataset.clipboardText || "") === text &&
    (button.dataset.clipboardLabel || "text") === label;

  hideRecovery(button);
  delete button.dataset.copied;
  if (typeof navigator === "undefined" || typeof navigator.clipboard?.writeText !== "function") {
    if (isCurrent()) dispatch(button, "clipboard:failed", text);
    return;
  }

  try {
    await navigator.clipboard.writeText(text);
    if (isCurrent()) dispatch(button, "clipboard:copied", text);
  } catch {
    if (isCurrent()) dispatch(button, "clipboard:failed", text);
  }
}

export const Clipboard = {
  mounted() {
    if (this.clipboardClickHandler) return;
    const state = stateFor(this.el);
    const lifecycle = { active: true };
    state.activation += 1;
    state.lifecycle = lifecycle;
    this.clipboardLifecycle = lifecycle;
    this.clipboardClickHandler = () => copyFrom(this.el);
    this.el.addEventListener("click", this.clipboardClickHandler);
  },

  destroyed() {
    const lifecycle = this.clipboardLifecycle;
    if (lifecycle) {
      lifecycle.active = false;
      const state = stateFor(this.el);
      if (state.lifecycle === lifecycle) {
        state.lifecycle = null;
        state.activation += 1;
      }
    }
    if (this.clipboardClickHandler) {
      this.el.removeEventListener("click", this.clipboardClickHandler);
      this.clipboardClickHandler = null;
    }
    this.clipboardLifecycle = null;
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
