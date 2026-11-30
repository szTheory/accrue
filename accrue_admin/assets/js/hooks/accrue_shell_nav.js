/**
 * Scope the drawer to the shell that opened it, including pages with several previews.
 */

let lastToggle = null;
let activeSidebar = null;

function closest(target, selector) {
  if (!target || typeof target.closest !== "function") return null;
  return target.closest(selector);
}

function navOpen() {
  return activeSidebar?.isConnected;
}

function focusLastToggle() {
  if (lastToggle && lastToggle.isConnected && typeof lastToggle.focus === "function") {
    lastToggle.focus({ preventScroll: true });
  }
}

function setExpanded(sidebar, expanded) {
  sidebar.closest(".ax-shell")?.querySelectorAll("[data-sidebar-toggle='true']").forEach((toggle) => {
    toggle.setAttribute("aria-expanded", String(expanded));
    toggle.setAttribute("aria-label", expanded ? "Close navigation menu" : "Open navigation menu");
  });
}

function closeNav({ restoreFocus = false } = {}) {
  document.documentElement.classList.remove("ax-shell-nav-open");
  if (activeSidebar) {
    activeSidebar.removeAttribute("data-sidebar-open");
    setExpanded(activeSidebar, false);
  }
  activeSidebar = null;

  if (restoreFocus) {
    focusLastToggle();
  }
}

function openNav(toggle, sidebar) {
  lastToggle = toggle;
  activeSidebar = sidebar;
  activeSidebar.setAttribute("data-sidebar-open", "");
  document.documentElement.classList.add("ax-shell-nav-open");
  setExpanded(activeSidebar, true);
  activeSidebar.querySelector(".ax-sidebar-mobile-close")?.focus({ preventScroll: true });
}

function onDocumentClick(event) {
  const toggle = closest(event.target, "[data-sidebar-toggle='true']");
  if (toggle) {
    const sidebar = toggle.closest(".ax-shell")?.querySelector(".ax-sidebar");
    if (!sidebar) return;

    event.preventDefault();
    if (navOpen() && activeSidebar === sidebar) {
      closeNav({ restoreFocus: true });
    } else {
      closeNav();
      openNav(toggle, sidebar);
    }
    return;
  }

  if (!navOpen()) return;

  const navLink = closest(event.target, ".ax-sidebar a.ax-sidebar-link");
  if (navLink) {
    closeNav();
    return;
  }

  if (!activeSidebar.contains(event.target)) {
    closeNav({ restoreFocus: true });
  }
}

function onKeyDown(event) {
  if (event.key === "Escape" && navOpen()) {
    event.preventDefault();
    closeNav({ restoreFocus: true });
  }
}

export function initShellNav() {
  document.addEventListener("click", onDocumentClick, true);
  document.addEventListener("keydown", onKeyDown);
}
