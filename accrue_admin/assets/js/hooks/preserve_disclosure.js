export const PreserveDisclosure = {
  mounted() {
    this.disclosureDesiredOpen = this.el.open;
    this.captureDisclosureFocus = (event) => {
      const target = event.target;
      if (target?.id && this.el.contains(target)) this.disclosureFocusTarget = target.id;
    };
    this.clearDisclosureFocusOnExit = (event) => {
      if (event.relatedTarget && !this.el.contains(event.relatedTarget)) {
        this.disclosureFocusTarget = null;
      }
    };
    this.clearDisclosureFocusOnOutsidePointer = (event) => {
      if (!this.el.contains(event.target)) this.disclosureFocusTarget = null;
    };
    this.captureDisclosureIntent = (event) => {
      const summary = event.target.closest?.("summary");
      if (summary?.parentElement === this.el) {
        this.disclosureDesiredOpen = !this.el.open;
        if (!this.disclosureDesiredOpen) this.disclosureFocusTarget = null;
      }
    };
    this.el.addEventListener("click", this.captureDisclosureIntent, true);
    if (this.el.hasAttribute("data-preserve-focus")) {
      this.el.addEventListener("focusin", this.captureDisclosureFocus);
      this.el.addEventListener("focusout", this.clearDisclosureFocusOnExit);
      this.el.ownerDocument.addEventListener("pointerdown", this.clearDisclosureFocusOnOutsidePointer);
    }
    if (this.el.hasAttribute("data-disclosure-dismiss")) {
      this.dismissDisclosure = (event) => {
        if (!this.el.open) return;
        const escape = event.type === "keydown" && event.key === "Escape";
        const outside = event.type === "pointerdown" && !this.el.contains(event.target);
        if (!escape && !outside) return;
        this.disclosureDesiredOpen = false;
        this.el.open = false;
        if (escape) {
          event.preventDefault();
          event.stopPropagation();
          this.el.querySelector("summary")?.focus();
        }
      };
      this.el.addEventListener("keydown", this.dismissDisclosure);
      this.el.ownerDocument.addEventListener("pointerdown", this.dismissDisclosure);
    }
  },

  beforeUpdate() {
    if (typeof this.disclosureDesiredOpen !== "boolean") {
      this.disclosureDesiredOpen = this.el.open;
    }
  },

  updated() {
    this.el.open = this.disclosureDesiredOpen;
    if (this.el.hasAttribute("data-preserve-focus") && this.disclosureFocusTarget) {
      const target = this.el.ownerDocument.getElementById(this.disclosureFocusTarget);
      this.disclosureFocusTarget = null;
      if (target && this.el.contains(target)) {
        requestAnimationFrame(() => {
          if (target.isConnected && this.el.contains(target)) target.focus({ focusVisible: true });
        });
      }
    }
  },

  destroyed() {
    this.el.removeEventListener("click", this.captureDisclosureIntent, true);
    if (this.el.hasAttribute("data-preserve-focus")) {
      this.el.removeEventListener("focusin", this.captureDisclosureFocus);
      this.el.removeEventListener("focusout", this.clearDisclosureFocusOnExit);
      this.el.ownerDocument.removeEventListener("pointerdown", this.clearDisclosureFocusOnOutsidePointer);
    }
    if (this.dismissDisclosure) {
      this.el.removeEventListener("keydown", this.dismissDisclosure);
      this.el.ownerDocument.removeEventListener("pointerdown", this.dismissDisclosure);
    }
  }
};
