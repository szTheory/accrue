const namedRegions = new Map([
  ["[data-ax-page-filter-toolbar], [data-role='filter-form']", "Search and filters"],
  ["[data-ax-list]", "Results"],
  ["[data-ax-action-band]", "Actions"],
  ["[data-ax-related-resources]", "Related billing"],
  [".ax-summary-card", "Summary"],
  [".ax-subscription-overview-facts", "Plan and renewal"]
]);

const regionSelector = [
  ...namedRegions.keys(),
  "[data-ax-drill-section]",
  ".ax-page > section",
  ".ax-page > details"
].join(", ");

function regionName(region) {
  const name = region.getAttribute("aria-label");
  if (name) return name;

  const summary = region.querySelector(":scope > summary");
  if (summary) {
    return (summary.querySelector(".ax-detail-section-title") || summary).textContent.trim();
  }

  const heading = region.querySelector(":scope > :is(h2, h3)");
  if (heading) return heading.textContent.trim();

  for (const [selector, label] of namedRegions) {
    if (region.matches(selector)) return label;
  }

  return region.dataset.axDrillSection?.replaceAll("-", " ").replace(/^./, (first) => first.toUpperCase());
}

export const StoryScreenSections = {
  mounted() {
    this.updateLinks();
    const target = document.getElementById(window.location.hash.slice(1));
    if (target?.hasAttribute("data-story-screen-section") && this.el.contains(target)) {
      target.scrollIntoView();
    }
  },

  updated() {
    this.updateLinks();
  },

  updateLinks() {
    const disclosure = this.el.querySelector("[data-story-screen-sections]");
    const list = disclosure.querySelector("ul");
    const template = disclosure.querySelector("template");
    const main = this.el.querySelector("main");
    const names = new Set();
    const items = [];

    for (const region of main?.querySelectorAll(regionSelector) || []) {
      if (region.closest("[hidden], [inert], [role='dialog'], [aria-hidden='true']")) continue;
      if (region.parentElement.closest("details:not([open])")) continue;
      if (!region.getClientRects().length) continue;

      const name = regionName(region);
      if (!name || names.has(name)) continue;
      names.add(name);

      const slug = name.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
      region.id ||= `${this.el.id}-${slug || items.length}`;
      region.setAttribute("data-story-screen-section", "");
      if (!region.hasAttribute("tabindex")) region.tabIndex = -1;

      const item = template.content.cloneNode(true);
      const link = item.querySelector("a");
      link.href = `#${region.id}`;
      link.textContent = name;
      items.push(item);
    }

    list.replaceChildren(...items);
    disclosure.hidden = items.length === 0;
  }
};
