const patternsPath = /\/dev\/storybook\/groups\//;
const storySelector = "#psb-story-live";
const navSelector = "[data-storybook-variation-nav]";

export function initStorybookVariationNav() {
  function update() {
    const story = document.querySelector(storySelector);
    if (!story) return;

    const previous = story.querySelector(navSelector);
    const variations = story.querySelector(':scope > [id^="story-variations-"]');
    if (!patternsPath.test(window.location.pathname) || !variations) {
      previous?.remove();
      return;
    }

    // Use Phoenix Storybook's rendered labels and anchors as the source of truth.
    const sections = Array.from(variations.querySelectorAll(
      ":scope > .psb-variation-block .psb-variation-anchor-link"
    ));
    const links = sections.map((section) => [section.getAttribute("href"), section.textContent.trim()]);
    const signature = JSON.stringify(links);
    if (previous?.dataset.storybookVariationNav === signature) return;

    previous?.remove();
    if (links.length < 2) return;

    const nav = document.createElement("nav");
    nav.className = "psb psb:rounded-lg psb:border psb:border-gray-300 psb:dark:border-slate-600 psb:bg-slate-100 psb:dark:bg-slate-900 psb:text-sm psb:font-medium";
    nav.setAttribute("aria-label", "Jump to example");
    nav.dataset.storybookVariationNav = signature;

    for (const [href, label] of links) {
      const link = document.createElement("a");
      link.className = "psb psb:rounded-md psb:text-slate-600 psb:dark:text-slate-400 psb:hover:text-indigo-600 psb:dark:hover:text-sky-400";
      link.href = href;
      link.textContent = label;
      nav.append(link);
    }

    variations.before(nav);
  }

  document.addEventListener("DOMContentLoaded", update, { once: true });
  document.addEventListener("phx:update", update);
  window.addEventListener("phx:navigate", update);
  update();
}
