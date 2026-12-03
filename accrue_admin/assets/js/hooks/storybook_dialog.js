import { submitPreviewRefund, validatePreviewRefundAmount } from "./storybook_refund_amount";

function showVerificationError(form, message) {
  const field = form.querySelector("[data-focus-trap-initial]");
  const error = form.querySelector("[data-role='step-up-error']");
  error.hidden = !message;
  error.textContent = message;
  field.setAttribute("aria-invalid", message ? "true" : "false");
  field.setAttribute("aria-describedby", message ? "step-up-description step-up-error" : "step-up-description");
  return field;
}

export const StorybookDialog = {
  mounted() {
    const dialog = this.el;
    const viewport = dialog.closest("[data-storybook-dialog-viewport]");
    const trigger = viewport?.querySelector("[data-ax-primary-action]");
    const background = () => document.getElementById(dialog.dataset.previewReturn?.slice(1));
    const resetPreview = () => {
      const form = dialog.querySelector("form[data-preview-next]");
      form?.reset();
      if (form?.hasAttribute("data-preview-verification-error")) {
        showVerificationError(form, form.dataset.previewInitialError);
      }
    };
    let currentExample;
    let openOnEntry = false;

    this.sync = () => {
      const example = viewport?.dataset.storybookDialogOpenOnEntry;
      if (example && example !== currentExample) {
        currentExample = example;
        openOnEntry = true;
        if (dialog.open) resetPreview();
      }

      const hash = window.location.hash;
      const active = hash === dialog.dataset.previewFragment || (openOnEntry && !hash);
      if (dialog.hasAttribute("data-preview-staged")) {
        dialog.inert = !active;
      }
      if (active && !dialog.open) {
        if (viewport) {
          dialog.show();
          if (trigger) trigger.inert = true;
        } else {
          background()?.scrollIntoView({ block: "start", behavior: "instant" });
          dialog.showModal();
        }
      } else if (!active && dialog.open) {
        if (trigger) trigger.inert = false;
        dialog.close();
        resetPreview();
      }
    };

    const dismiss = () => {
      openOnEntry = false;
      const url = new URL(window.location.href);
      const oldURL = url.href;
      url.hash = dialog.dataset.previewReturn || "";
      window.history.replaceState(window.history.state, "", url);
      this.sync();
      window.dispatchEvent(new HashChangeEvent("hashchange", { oldURL, newURL: url.href }));
      (trigger || background()?.querySelector("[data-ax-primary-action]"))?.focus({ preventScroll: true });
    };

    this.cancel = (event) => {
      event.preventDefault();
      dismiss();
    };
    this.click = (event) => {
      if (event.target === dialog || event.target.closest("[data-storybook-dialog-close]")) {
        dismiss();
      }
    };
    this.keydown = (event) => {
      if (viewport && event.key === "Escape") this.cancel(event);
    };
    this.submit = (event) => {
      if (viewport && event.target.dataset.storybookRefundValidation) {
        const outcome = submitPreviewRefund(event, viewport);
        if (outcome) {
          dismiss();
          outcome.focus();
        }
        return;
      }
      const next = event.target.dataset.previewNext;
      if (next) {
        event.preventDefault();
        if (event.target.hasAttribute("data-preview-verification-error")) {
          const input = event.target.querySelector("[data-focus-trap-initial]");
          if (input.value !== event.target.dataset.previewVerificationCode) {
            showVerificationError(event.target, event.target.dataset.previewVerificationError).focus();
            return;
          }
        }
        openOnEntry = false;
        window.location.hash = next;
      }
    };

    window.addEventListener("hashchange", this.sync);
    dialog.addEventListener("cancel", this.cancel);
    dialog.addEventListener("click", this.click);
    dialog.addEventListener("keydown", this.keydown);
    dialog.addEventListener("input", validatePreviewRefundAmount);
    dialog.addEventListener("submit", this.submit);
    this.sync();
  },

  updated() {
    this.sync();
  },

  destroyed() {
    window.removeEventListener("hashchange", this.sync);
    this.el.removeEventListener("cancel", this.cancel);
    this.el.removeEventListener("click", this.click);
    this.el.removeEventListener("keydown", this.keydown);
    this.el.removeEventListener("input", validatePreviewRefundAmount);
    this.el.removeEventListener("submit", this.submit);
  }
};
