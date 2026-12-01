const titleSelector = "#psb-story-live > div:first-child > div > h2";
const sidebarSelector = "#psb-sidebar > nav";
const folderSelector = "div[phx-value-path]";

function sidebarAncestors(sidebar) {
  const current = sidebar.querySelector('div[class~="psb:font-bold"] > a');
  if (!current) return [];

  const folders = [];
  for (let entry = current.closest("li"); entry; entry = entry.parentElement.closest("li")) {
    const folder = entry.querySelector(`:scope > ${folderSelector}`);
    if (!folder || entry.parentElement.parentElement === sidebar) continue;

    const label = folder.querySelector(":scope > span")?.textContent.trim();
    if (label) folders.unshift({ label, path: folder.getAttribute("phx-value-path") });
  }
  return folders;
}

function revealFolder(path) {
  const folder = document.querySelector(
    `${sidebarSelector} ${folderSelector}[phx-value-path="${CSS.escape(path)}"]`
  );
  if (!folder) return;

  if (folder.getAttribute("phx-click") === "open-folder") folder.click();
  window.dispatchEvent(new CustomEvent("psb:open-sidebar"));
  folder.tabIndex = -1;
  folder.focus();
  folder.scrollIntoView({ block: "nearest" });
}

export function initStorybookBreadcrumb() {
  function update() {
    const title = document.querySelector(titleSelector);
    const sidebar = document.querySelector(sidebarSelector);
    if (!title || !sidebar) return;

    const current = title.textContent.trim();
    const ancestors = sidebarAncestors(sidebar);
    if (!ancestors.length) {
      // Direct links to stories outside the sidebar still have Phoenix Storybook's path.
      const nativeTrail = document.querySelector("#psb-breadcrumb-icon")?.parentElement;
      const labels = Array.from(nativeTrail?.querySelectorAll(":scope > span") || [])
        .map((item) => item.textContent.trim())
        .filter(Boolean);
      ancestors.push(...labels.slice(1, -1).map((label) => ({ label })));
    }

    if (ancestors.at(-1)?.path === window.location.pathname) ancestors.pop();
    const trail = [...ancestors, { label: current }];
    const signature = JSON.stringify(trail);
    const previous = title.parentElement.querySelector("[data-storybook-breadcrumb]");
    if (!current || previous?.dataset.storybookBreadcrumb === signature) return;

    const nav = document.createElement("nav");
    nav.className = "psb psb:text-sm psb:text-slate-700 psb:dark:text-slate-300";
    nav.setAttribute("aria-label", "Storybook breadcrumb");
    nav.dataset.storybookBreadcrumb = signature;

    const list = document.createElement("ol");
    list.setAttribute("role", "list");
    trail.forEach(({ label, path }, index) => {
      const item = document.createElement("li");
      if (index > 0) {
        const slash = document.createElement("span");
        slash.setAttribute("aria-hidden", "true");
        slash.className = "psb psb:text-slate-500 psb:dark:text-slate-400";
        slash.textContent = "/";
        item.append(slash);
      }

      const crumb = document.createElement(path ? "button" : "span");
      crumb.textContent = label;
      if (path) {
        crumb.type = "button";
        crumb.setAttribute("aria-label", `Browse ${label} in the sidebar`);
        crumb.className = "psb psb:hover:text-indigo-600 psb:dark:hover:text-sky-400";
        crumb.addEventListener("click", () => revealFolder(path));
      }
      if (index === trail.length - 1) {
        crumb.setAttribute("aria-current", "page");
        crumb.className = "psb psb:font-semibold psb:text-indigo-600 psb:dark:text-sky-400";
      }
      item.append(crumb);
      list.append(item);
    });

    nav.append(list);
    previous?.remove();
    title.before(nav);
  }

  document.addEventListener("DOMContentLoaded", update, { once: true });
  document.addEventListener("phx:update", update);
  window.addEventListener("phx:navigate", update);
  update();
}
