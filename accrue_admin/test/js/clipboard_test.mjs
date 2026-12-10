import assert from "node:assert/strict";
import test from "node:test";

import { Clipboard, initClipboardControls } from "../../assets/js/hooks/clipboard.js";

let buttonSequence = 0;

function element(tagName) {
  const attributes = new Map();
  const listeners = new Map();
  const events = [];
  return {
    tagName: tagName.toUpperCase(),
    id: "",
    dataset: {},
    attributes,
    listeners,
    events,
    isConnected: true,
    parentElement: null,
    nextSibling: null,
    className: "",
    textContent: "",
    innerHTML: "",
    value: "",
    hidden: false,
    readOnly: false,
    rows: 0,
    addEventListener(type, listener) { listeners.set(type, listener); },
    removeEventListener(type, listener) {
      if (!listener || listeners.get(type) === listener) listeners.delete(type);
    },
    dispatchEvent(event) { events.push(event); },
    setAttribute(name, value) {
      attributes.set(name, String(value));
      if (name === "id") this.id = String(value);
    },
    getAttribute(name) { return attributes.has(name) ? attributes.get(name) : null; },
    removeAttribute(name) { attributes.delete(name); },
    focus() { globalThis.document.activeElement = this; },
    remove() { this.parentElement?.removeChild(this); }
  };
}

function parent() {
  const children = [];
  return {
    children,
    append(node) {
      node.parentElement = this;
      node.isConnected = true;
      children.push(node);
    },
    insertBefore(node, reference) {
      const index = children.indexOf(reference);
      if (index < 0) this.append(node);
      else {
        node.parentElement = this;
        node.isConnected = true;
        children.splice(index, 0, node);
      }
    },
    removeChild(node) {
      const index = children.indexOf(node);
      if (index >= 0) children.splice(index, 1);
      node.parentElement = null;
      node.isConnected = false;
    },
    querySelectorAll(selector) {
      if (selector === "[data-clipboard-recovery-for]") {
        return children.filter((child) => child.dataset.clipboardRecoveryFor !== undefined);
      }
      return [];
    }
  };
}

function button(text, container = parent()) {
  const target = element("button");
  target.id = `clipboard-test-${++buttonSequence}`;
  target.dataset.clipboardText = text;
  target.closest = (selector) =>
    selector === "[data-ax-toast-region]" && container.dataset?.axToastRegion !== undefined
      ? container
      : null;
  container.append(target);
  return target;
}

function withBrowser(t, { clipboard, button: singleButton, buttons = singleButton ? [singleButton] : [] }) {
  const originals = {
    document: Object.getOwnPropertyDescriptor(globalThis, "document"),
    navigator: Object.getOwnPropertyDescriptor(globalThis, "navigator"),
    CustomEvent: Object.getOwnPropertyDescriptor(globalThis, "CustomEvent")
  };
  let toast;
  const created = [];
  const fakeDocument = {
    activeElement: null,
    body: {
      append(node) {
        node.parentElement = this;
        node.isConnected = true;
        if (node.dataset.axToast) toast = node;
      }
    },
    querySelector(selector) {
      if (selector === "[data-ax-toast]") return toast || null;
      return null;
    },
    querySelectorAll(selector) {
      if (selector === '[data-clipboard-text]:not([phx-hook="Clipboard"])') {
        return buttons.filter((target) => target.getAttribute("phx-hook") !== "Clipboard");
      }
      if (selector.startsWith("[data-ax-toast]")) {
        if (!toast) return [];
        return selector.includes("[role=status]") && toast.getAttribute("role") !== "status" ? [] : [toast];
      }
      return [];
    },
    createElement(tagName) {
      const node = element(tagName);
      created.push(node);
      return node;
    },
    getElementById(id) {
      return [...buttons, ...buttons.flatMap((target) => target.parentElement?.children || []), ...created]
        .find((node) => node.id === id) || null;
    }
  };
  Object.defineProperty(globalThis, "document", { configurable: true, value: fakeDocument });
  const setClipboard = (value) => Object.defineProperty(globalThis, "navigator", {
    configurable: true,
    value: { clipboard: value }
  });
  setClipboard(clipboard);
  Object.defineProperty(globalThis, "CustomEvent", {
    configurable: true,
    value: class CustomEvent {
      constructor(type, options = {}) { this.type = type; this.detail = options.detail; }
    }
  });
  t.after(() => {
    for (const [name, descriptor] of Object.entries(originals)) {
      if (descriptor) Object.defineProperty(globalThis, name, descriptor);
      else delete globalThis[name];
    }
  });
  return { document: fakeDocument, setClipboard, created };
}

test("visible toast waits for the real write and reports rejection without success", async (t) => {
  const target = button("record-123");
  target.dataset.clipboardLabel = "customer ID";
  let finishWrite;
  const clipboard = { writeText: () => new Promise((resolve) => { finishWrite = resolve; }) };
  const browser = withBrowser(t, { clipboard, button: target });
  const timeout = globalThis.setTimeout;
  let hideToast;
  globalThis.setTimeout = (callback, duration) => {
    assert.equal(duration, 2500);
    hideToast = callback;
    return 0;
  };
  t.after(() => { globalThis.setTimeout = timeout; });

  const hook = { el: target };
  Clipboard.mounted.call(hook);
  const pending = target.listeners.get("click")();
  assert.equal(browser.document.querySelector("[data-ax-toast]"), null);
  finishWrite();
  await pending;
  const toast = browser.document.querySelector("[data-ax-toast]");
  assert.equal(toast.textContent, "Copied customer ID to clipboard");
  assert.equal(toast.hidden, false);
  assert.equal(toast.className, "ax-toast");
  assert.equal(toast.dataset.axToast, "true");

  clipboard.writeText = async () => { throw new Error("denied"); };
  await target.listeners.get("click")();
  assert.match(toast.textContent, /Could not copy/);
  assert.equal(browser.created.filter((node) => node.dataset.axToast).length, 1);
  const [recovery] = target.parentElement.querySelectorAll("[data-clipboard-recovery-for]");
  assert.equal(recovery.tagName, "TEXTAREA");
  assert.equal(recovery.value, "record-123");
  assert.equal(recovery.readOnly, true);
  assert.equal(recovery.getAttribute("aria-label"), "Full customer ID");
  assert.equal(target.getAttribute("aria-controls"), recovery.id);
  assert.equal(browser.document.querySelectorAll("[data-clipboard-feedback]").length, 0);
  assert.equal(browser.document.querySelectorAll("[data-ax-toast][role=status]").length, 1);
  hideToast();
  assert.equal(toast.hidden, true);
  assert.equal(target.dataset.copied, undefined);
  Clipboard.destroyed.call(hook);
});

test("shared hook and first-paint controls name the copied value without including its contents", async (t) => {
  const target = button("2026-10-11T15:04:05.123456Z");
  const written = [];
  const browser = withBrowser(t, { clipboard: { writeText: async (text) => written.push(text) }, button: target });
  const timeout = globalThis.setTimeout;
  globalThis.setTimeout = () => 0;
  t.after(() => { globalThis.setTimeout = timeout; });

  const hook = { el: target };
  Clipboard.mounted.call(hook);
  for (const label of ["timestamp", "subscription ID", "event payload"]) {
    target.dataset.clipboardLabel = label;
    await target.listeners.get("click")();
    assert.equal(browser.document.querySelector("[data-ax-toast]").textContent, `Copied ${label} to clipboard`);
    assert.equal(browser.document.querySelectorAll("[data-ax-toast][role=status]").length, 1);
    assert.equal(browser.document.querySelectorAll("[data-clipboard-feedback]").length, 0);
    assert.equal(written.at(-1), target.dataset.clipboardText);
  }
  Clipboard.destroyed.call(hook);

  initClipboardControls();
  target.dataset.clipboardLabel = "invoice ID";
  await target.listeners.get("click")();
  assert.equal(browser.document.querySelector("[data-ax-toast]").textContent, "Copied invoice ID to clipboard");
  delete target.dataset.clipboardLabel;
  await target.listeners.get("click")();
  assert.equal(browser.document.querySelector("[data-ax-toast]").textContent, "Copied text to clipboard");
});

test("clipboard feedback belongs to the closest opt-in preview and keeps its own timeout", async (t) => {
  const firstPreview = parent();
  const secondPreview = parent();
  firstPreview.dataset = secondPreview.dataset = { axToastRegion: "" };
  const first = button("pi_123", firstPreview);
  const second = button("pay_456", secondPreview);
  const standalone = button("cus_789");
  first.dataset.clipboardLabel = "payment ID";
  second.dataset.clipboardLabel = "payment record ID";
  const { document } = withBrowser(t, {
    clipboard: { writeText: async () => {} },
    buttons: [first, second, standalone]
  });
  t.mock.timers.enable({ apis: ["setTimeout"] });
  initClipboardControls();

  await first.listeners.get("click")();
  const [, firstToast] = firstPreview.children;
  assert.equal(firstToast?.textContent, "Copied payment ID to clipboard");
  assert.equal(firstToast.getAttribute("role"), "status");
  assert.equal(document.querySelector("[data-ax-toast]"), null);

  t.mock.timers.tick(1000);
  await second.listeners.get("click")();
  const [, secondToast] = secondPreview.children;
  assert.equal(secondToast.textContent, "Copied payment record ID to clipboard");
  t.mock.timers.tick(1500);
  assert.equal(firstToast.hidden, true);
  assert.equal(secondToast.hidden, false);

  await standalone.listeners.get("click")();
  assert.equal(document.querySelector("[data-ax-toast]").textContent, "Copied text to clipboard");
});

test("first-paint controls report success only after a clipboard write resolves", async (t) => {
  const target = button("cus_123");
  withBrowser(t, { clipboard: { writeText: async () => {} }, button: target });
  initClipboardControls();

  await target.listeners.get("click")();
  assert.equal(target.events.at(-1).type, "clipboard:copied");
  assert.equal(target.dataset.copied, "true");
});

test("first-paint controls expose exact manual-copy text when clipboard is absent or rejects", async (t) => {
  const target = button("2026-10-11T15:04:05.123456Z");
  withBrowser(t, { clipboard: undefined, button: target });
  initClipboardControls();
  await target.listeners.get("click")();

  assert.equal(target.events.at(-1).type, "clipboard:failed");
  assert.equal(target.events.at(-1).detail.text, target.dataset.clipboardText);
  assert.equal(target.dataset.copied, undefined);
  assert.equal(target.parentElement.querySelectorAll("[data-clipboard-recovery-for]")[0].value, target.dataset.clipboardText);
});

test("mounted Clipboard hook reports a missing API and binds only one listener per mount", async (t) => {
  const target = button("cus_123");
  withBrowser(t, { clipboard: undefined, button: target });
  const hook = { el: target };

  Clipboard.mounted.call(hook);
  Clipboard.mounted.call(hook);
  assert.equal(target.listeners.size, 1);
  const firstHandler = target.listeners.get("click");
  await firstHandler();
  assert.equal(target.events.at(-1).type, "clipboard:failed");
  assert.equal(target.events.at(-1).detail.text, "cus_123");

  Clipboard.destroyed.call(hook);
  assert.equal(target.listeners.size, 0);
  Clipboard.mounted.call(hook);
  assert.notEqual(target.listeners.get("click"), firstHandler);
  assert.equal(target.listeners.size, 1);
  await target.listeners.get("click")();
  assert.equal(target.parentElement.querySelectorAll("[data-clipboard-recovery-for]").length, 1);
  Clipboard.destroyed.call(hook);
});

test("adjacent first-paint controls keep recovery values and associations separate", async (t) => {
  const sharedParent = parent();
  const customer = button("cus_long_123", sharedParent);
  const event = button("evt_456", sharedParent);
  customer.dataset.clipboardLabel = "customer ID";
  event.dataset.clipboardLabel = "event ID";
  const browser = withBrowser(t, {
    clipboard: { writeText: async () => { throw new Error("denied"); } },
    buttons: [customer, event]
  });
  initClipboardControls();

  await customer.listeners.get("click")();
  await event.listeners.get("click")();

  const fields = sharedParent.querySelectorAll("[data-clipboard-recovery-for]");
  assert.equal(fields.length, 2);
  assert.equal(fields[0].value, "cus_long_123");
  assert.equal(fields[0].getAttribute("aria-label"), "Full customer ID");
  assert.equal(fields[1].value, "evt_456");
  assert.equal(fields[1].getAttribute("aria-label"), "Full event ID");
  assert.equal(customer.getAttribute("aria-controls"), fields[0].id);
  assert.equal(event.getAttribute("aria-controls"), fields[1].id);
  assert.equal(browser.document.querySelectorAll("[data-ax-toast][role=status]").length, 1);
});

test("recovery preserves exact long multiline hostile-looking values as textarea value", async (t) => {
  const exact = `evt_${"abc123".repeat(40)}\n<img src=x onerror="alert(1)"> & ";\nsecond line`;
  const target = button(exact);
  target.dataset.clipboardLabel = "event ID";
  withBrowser(t, { clipboard: undefined, button: target });
  initClipboardControls();

  await target.listeners.get("click")();

  const [recovery] = target.parentElement.querySelectorAll("[data-clipboard-recovery-for]");
  assert.equal(recovery.value, exact);
  assert.equal(recovery.innerHTML, "");
  assert.equal(recovery.getAttribute("aria-label"), "Full event ID");
  assert.equal(recovery.hidden, false);
  assert.equal(target.events.at(-1).detail.text, exact);
});

test("superseded clipboard rejection cannot replace a newer result with stale text", async (t) => {
  const target = button("old_customer_value");
  target.dataset.clipboardLabel = "customer ID";
  const pending = [];
  const browser = withBrowser(t, {
    clipboard: {
      writeText(text) {
        return new Promise((resolve, reject) => pending.push({ text, resolve, reject }));
      }
    },
    button: target
  });
  const hook = { el: target };
  Clipboard.mounted.call(hook);
  const activate = target.listeners.get("click");

  const stale = activate();
  target.dataset.clipboardText = "new_invoice_value";
  target.dataset.clipboardLabel = "invoice ID";
  const current = activate();
  pending[1].resolve();
  await current;
  assert.equal(browser.document.querySelector("[data-ax-toast]").textContent, "Copied invoice ID to clipboard");

  pending[0].reject(new Error("late denial"));
  await stale;

  assert.deepEqual(target.events.map((event) => event.type), ["clipboard:copied"]);
  assert.equal(target.events[0].detail, undefined);
  assert.equal(target.parentElement.querySelectorAll("[data-clipboard-recovery-for]").length, 0);
  assert.equal(browser.document.querySelector("[data-ax-toast]").textContent, "Copied invoice ID to clipboard");
});

test("destroyed Clipboard hook does not publish an in-flight result", async (t) => {
  const target = button("cus_removed_123");
  let finishWrite;
  const browser = withBrowser(t, {
    clipboard: { writeText: () => new Promise((resolve) => { finishWrite = resolve; }) },
    button: target
  });
  const hook = { el: target };
  Clipboard.mounted.call(hook);
  const pending = target.listeners.get("click")();

  Clipboard.destroyed.call(hook);
  target.parentElement.removeChild(target);
  finishWrite();
  await pending;

  assert.deepEqual(target.events, []);
  assert.equal(browser.document.querySelector("[data-ax-toast]"), null);
});
