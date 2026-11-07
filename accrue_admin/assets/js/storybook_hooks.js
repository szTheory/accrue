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
import { TimeDisplay } from "./hooks/time_display";
import { JsonViewerTabs } from "./hooks/json_viewer_tabs";
import { Pagination } from "./hooks/pagination";

if (!document.getElementById("ax-overlay-root")) {
  const overlayRoot = document.createElement("div");
  overlayRoot.id = "ax-overlay-root";
  overlayRoot.setAttribute("data-storybook-overlay-root", "");

  if (document.body) {
    document.body.appendChild(overlayRoot);
  } else {
    document.documentElement.appendChild(overlayRoot);
    const bodyObserver = new MutationObserver(() => {
      if (!document.body) return;
      document.body.appendChild(overlayRoot);
      bodyObserver.disconnect();
    });
    bodyObserver.observe(document.documentElement, { childList: true });
  }
}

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
  Pagination
};
