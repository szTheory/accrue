// This committed hook bundle is part of the direct-render Storybook asset. The
// iframe loads it before its own
// LiveSocket bundle. Keep the same hooks available to stories that the admin
// application uses, without starting a second application LiveSocket here.
import { CommandPalette } from "./hooks/command_palette";
import { ConnectionState } from "./hooks/connection_state";
import { FocusTrap } from "./hooks/focus_trap";
import { Overlay } from "./hooks/overlay";
import { Clipboard } from "./hooks/clipboard";
import { PreserveDisclosure } from "./hooks/preserve_disclosure";
import { initTimeDisplayPreference, TimeDisplay } from "./hooks/time_display";
import { initThemeControls } from "./hooks/accrue_theme";
import { JsonViewerTabs } from "./hooks/json_viewer_tabs";
import { Pagination } from "./hooks/pagination";
import { initShellNav } from "./hooks/accrue_shell_nav";
import { initStorybookBreadcrumb } from "./hooks/storybook_breadcrumb";
import { initStorybookVariationNav } from "./hooks/storybook_variation_nav";
import { StorybookDialog } from "./hooks/storybook_dialog";
import { StorybookPaymentFilters } from "./hooks/storybook_payment_filters";
import shellNavStyles from "../css/storybook_shell_nav.css";

// Phoenix Storybook's root script and inline styles share the active CSP nonce.
// Install only the preview-scoped drawer rules and keep Phoenix Storybook as the
// sole LiveSocket owner for this document.
if (!document.getElementById("ax-storybook-shell-nav")) {
  const shellNavStyle = document.createElement("style");
  shellNavStyle.id = "ax-storybook-shell-nav";
  shellNavStyle.textContent = shellNavStyles;
  shellNavStyle.nonce = document.currentScript?.nonce || "";
  document.head.appendChild(shellNavStyle);
}

initShellNav();
initThemeControls({ preview: true });
initTimeDisplayPreference();
initStorybookBreadcrumb();
initStorybookVariationNav();

// Component previews are rendered in separate documents. Size the frame from
// this nonce-loaded bundle so the preview works with inline handlers blocked.
const previewFrame = window.frameElement;
if (previewFrame?.matches('iframe[id^="iframe-"]')) {
  const resizePreview = () => {
    const content = document.body;
    const observer = new ResizeObserver(() => {
      previewFrame.height = Math.ceil(content.getBoundingClientRect().height);
    });
    observer.observe(content);
    window.addEventListener("pagehide", () => observer.disconnect(), { once: true });
  };
  if (document.body) {
    resizePreview();
  } else {
    document.addEventListener("DOMContentLoaded", resizePreview, { once: true });
  }
}


const overlayRoot = document.getElementById("ax-overlay-root") || document.createElement("div");
overlayRoot.id = "ax-overlay-root";
overlayRoot.setAttribute("data-storybook-overlay-root", "");

// Computed styles do not enumerate inherited custom properties. Mirror the
// semantic tokens declared in theme.css onto this body-level portal root.
const themeProperties = new Set([
  "--ax-accent",
  "--ax-accent-border",
  "--ax-accent-contrast",
  "--ax-accent-readable",
  "--ax-accent-soft",
  "--ax-accent-strong",
  "--ax-accent-subtle",
  "--ax-base",
  "--ax-border",
  "--ax-border-strong",
  "--ax-brand-closing-line",
  "--ax-danger",
  "--ax-danger-border",
  "--ax-danger-readable",
  "--ax-danger-surface",
  "--ax-disabled-bg",
  "--ax-disabled-border",
  "--ax-disabled-cursor",
  "--ax-disabled-opacity",
  "--ax-disabled-text",
  "--ax-dur-1",
  "--ax-dur-2",
  "--ax-dur-3",
  "--ax-dur-exit",
  "--ax-dur-instant",
  "--ax-ease-emphasis",
  "--ax-ease-in",
  "--ax-ease-inout",
  "--ax-ease-out",
  "--ax-elevated",
  "--ax-focus-ring",
  "--ax-focus-ring-offset",
  "--ax-focus-shadow",
  "--ax-font-display",
  "--ax-font-mono",
  "--ax-font-sans",
  "--ax-icon-lg",
  "--ax-icon-md",
  "--ax-icon-sm",
  "--ax-info",
  "--ax-info-readable",
  "--ax-interactive-active",
  "--ax-interactive-hover",
  "--ax-interactive-selected",
  "--ax-leading-normal",
  "--ax-leading-relaxed",
  "--ax-leading-tight",
  "--ax-measure",
  "--ax-money-negative",
  "--ax-money-pending",
  "--ax-money-positive",
  "--ax-motion-fast",
  "--ax-motion-standard",
  "--ax-muted",
  "--ax-press-scale",
  "--ax-primary",
  "--ax-radius-2xs",
  "--ax-radius-lg",
  "--ax-radius-md",
  "--ax-radius-pill",
  "--ax-radius-sm",
  "--ax-readonly-bg",
  "--ax-readonly-border",
  "--ax-readonly-text",
  "--ax-record-label-measure",
  "--ax-rise-md",
  "--ax-rise-sm",
  "--ax-scrollbar-thumb",
  "--ax-scrollbar-thumb-hover",
  "--ax-scrollbar-track",
  "--ax-shadow-lg",
  "--ax-shadow-md",
  "--ax-shadow-sm",
  "--ax-space-2xl",
  "--ax-space-2xs",
  "--ax-space-3xl",
  "--ax-space-lg",
  "--ax-space-md",
  "--ax-space-sm",
  "--ax-space-xl",
  "--ax-space-xs",
  "--ax-status-danger-bg",
  "--ax-status-danger-border",
  "--ax-status-danger-on-solid",
  "--ax-status-danger-solid",
  "--ax-status-danger-text",
  "--ax-status-info-bg",
  "--ax-status-info-border",
  "--ax-status-info-on-solid",
  "--ax-status-info-solid",
  "--ax-status-info-text",
  "--ax-status-neutral-bg",
  "--ax-status-neutral-border",
  "--ax-status-neutral-on-solid",
  "--ax-status-neutral-solid",
  "--ax-status-neutral-text",
  "--ax-status-success-bg",
  "--ax-status-success-border",
  "--ax-status-success-on-solid",
  "--ax-status-success-solid",
  "--ax-status-success-text",
  "--ax-status-warning-bg",
  "--ax-status-warning-border",
  "--ax-status-warning-on-solid",
  "--ax-status-warning-solid",
  "--ax-status-warning-text",
  "--ax-storybook-accent",
  "--ax-subtle",
  "--ax-success",
  "--ax-success-readable",
  "--ax-sunken",
  "--ax-theme-transition",
  "--ax-tracking-caps",
  "--ax-tracking-normal",
  "--ax-tracking-tight",
  "--ax-tracking-wide",
  "--ax-transition-base",
  "--ax-transition-colors",
  "--ax-transition-shadow",
  "--ax-transition-transform",
  "--ax-type-2xl",
  "--ax-type-3xl",
  "--ax-type-body-font",
  "--ax-type-body-relaxed-font",
  "--ax-type-body-relaxed-tracking",
  "--ax-type-body-sm-font",
  "--ax-type-body-sm-tracking",
  "--ax-type-body-tracking",
  "--ax-type-code-font",
  "--ax-type-code-tracking",
  "--ax-type-code-xs-font",
  "--ax-type-code-xs-tracking",
  "--ax-type-display-font",
  "--ax-type-display-tracking",
  "--ax-type-eyebrow-font",
  "--ax-type-eyebrow-tracking",
  "--ax-type-heading-font",
  "--ax-type-heading-tracking",
  "--ax-type-label-font",
  "--ax-type-label-sm-font",
  "--ax-type-label-sm-tracking",
  "--ax-type-label-tracking",
  "--ax-type-lg",
  "--ax-type-md",
  "--ax-type-metric-font",
  "--ax-type-metric-tracking",
  "--ax-type-sm",
  "--ax-type-title-font",
  "--ax-type-title-lg-font",
  "--ax-type-title-lg-tracking",
  "--ax-type-title-tracking",
  "--ax-type-xl",
  "--ax-type-xs",
  "--ax-warning",
  "--ax-warning-readable",
  "--ax-z-base",
  "--ax-z-drawer",
  "--ax-z-dropdown",
  "--ax-z-modal",
  "--ax-z-popover",
  "--ax-z-sticky",
  "--ax-z-toast",
  "--ax-z-topbar",
]);

// Keep the portal target outside LiveView's diff tree, then mirror the selected
// product theme onto it so portaled content does not inherit host Storybook styles.
const syncOverlayRoot = () => {
  const stableParent = document.body || document.documentElement;
  if (stableParent && overlayRoot.parentElement !== stableParent) {
    stableParent.appendChild(overlayRoot);
  }

  const shell = document.querySelector(
    ".psb-sandbox.accrue-admin .ax-shell[data-admin-profile='accrue']"
  );
  if (!shell) return;

  const shellStyle = getComputedStyle(shell);
  for (const property of themeProperties) {
    const value = shellStyle.getPropertyValue(property).trim();
    if (value) {
      overlayRoot.style.setProperty(property, value);
    } else {
      overlayRoot.style.removeProperty(property);
    }
  }

  overlayRoot.style.color = shellStyle.color;
  overlayRoot.style.fontFamily = shellStyle.fontFamily;
  overlayRoot.style.fontSize = shellStyle.fontSize;
  overlayRoot.style.lineHeight = shellStyle.lineHeight;
};

const overlayRootObserver = new MutationObserver(syncOverlayRoot);
overlayRootObserver.observe(document.documentElement, {
  childList: true,
  subtree: true,
  attributes: true,
  attributeFilter: ["class", "data-theme"],
});
window.addEventListener("load", syncOverlayRoot, { once: true });
document.querySelectorAll('link[rel="stylesheet"]').forEach((link) => {
  link.addEventListener("load", syncOverlayRoot, { once: true });
});
syncOverlayRoot();

window.storybook = window.storybook || {};
window.storybook.Hooks = {
  ...window.storybook.Hooks,
  CommandPalette,
  ConnectionState,
  FocusTrap,
  Overlay,
  Clipboard,
  PreserveDisclosure,
  TimeDisplay,
  JsonViewerTabs,
  StorybookDialog,
  StorybookPaymentFilters,
  Pagination
};
