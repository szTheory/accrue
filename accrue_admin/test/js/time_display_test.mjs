import assert from "node:assert/strict";
import test from "node:test";

import { formatTimestamp, initTimeDisplayPreference, setTimeDisplayPreference, TimeDisplay } from "../../assets/js/hooks/time_display.js";
import { Clipboard } from "../../assets/js/hooks/clipboard.js";

// The hook's default mode reads the host timezone, so the test pins it.
// node:test runs each file in its own process, so this does not leak.
process.env.TZ = "America/Los_Angeles";

test("formats instants in an explicit browser timezone without altering the source ISO", () => {
  const iso = "2026-10-11T15:04:05.123456Z";
  const formatted = formatTimestamp(iso, { locale: "en-US", timeZone: "America/Los_Angeles" });
  assert.equal(formatted.timeZone, "America/Los_Angeles");
  assert.match(formatted.text, /08:04:05/);
  assert.equal(iso, "2026-10-11T15:04:05.123456Z");
});

test("date-only table display follows Local or UTC without changing the copied instant", () => {
  const iso = "2026-10-19T00:30:00.123456Z";
  const local = formatTimestamp(iso, { locale: "en-US", timeZone: "America/New_York", dateOnly: true });
  const utc = formatTimestamp(iso, { locale: "en-US", mode: "utc", dateOnly: true });
  assert.equal(local.text, "Oct 18, 2026");
  assert.equal(utc.text, "Oct 19, 2026");
  assert.equal(iso, "2026-10-19T00:30:00.123456Z");
});

test("a timestamp can omit the zone label in either display mode", () => {
  const iso = "2026-10-11T15:04:05Z";
  const local = formatTimestamp(iso, { locale: "en-US", mode: "local", showZone: false });
  const utc = formatTimestamp(iso, { locale: "en-US", mode: "utc", showZone: false });

  assert.equal(local.text, "Oct 11, 2026, 08:04:05 AM");
  assert.equal(utc.text, "Oct 11, 2026, 03:04:05 PM");
});

test("invalid values and date-only strings are excluded", () => {
  assert.equal(formatTimestamp("not a date"), null);
  assert.equal(formatTimestamp("2026-02-30T12:00:00Z"), null);
  assert.equal(formatTimestamp("2026-10-11T25:04:05Z"), null);
  assert.equal(formatTimestamp("2026-10-11"), null);
  assert.equal(formatTimestamp(null), null);
});

test("shared preference persists Local and UTC and renders the active mode", () => {
  const values = new Map();
  const control = { value: "local" };
  const time = { textContent: "UTC initial" };
  const zone = { textContent: "UTC" };
  const node = { dataset: { iso: "2026-10-11T15:04:05Z" }, querySelector: (selector) => selector === "time" ? time : zone };
  const doc = {
    querySelectorAll: (selector) => selector === "[data-time-preference]" ? [control] : [node],
    addEventListener() {}
  };
  const win = { localStorage: { getItem: (key) => values.get(key) ?? null, setItem: (key, value) => values.set(key, value) } };

  assert.equal(initTimeDisplayPreference(doc, win), "local");
  assert.equal(setTimeDisplayPreference("local", doc, win), "local");
  assert.equal(values.get("accrue_admin_time_display"), "local");
  assert.equal(setTimeDisplayPreference("utc", doc, win), "utc");
  assert.equal(values.get("accrue_admin_time_display"), "utc");
  assert.equal(control.value, "utc");
  assert.equal(zone.textContent, "UTC");
});

test("time-zone radio groups restore and share the selected preference", () => {
  const values = new Map([["accrue_admin_time_display", "utc"]]);
  const radios = Array.from({ length: 2 }, () => [
    { type: "radio", value: "local", checked: true },
    { type: "radio", value: "utc", checked: false }
  ]).flat();
  const doc = {
    querySelectorAll: (selector) => selector === "[data-time-preference]" ? radios : [],
    addEventListener() {}
  };
  const win = { localStorage: { getItem: (key) => values.get(key), setItem: (key, value) => values.set(key, value) } };

  assert.equal(initTimeDisplayPreference(doc, win), "utc");
  assert.deepEqual(radios.map(({ checked }) => checked), [false, true, false, true]);
  assert.equal(setTimeDisplayPreference("local", doc, win), "local");
  assert.deepEqual(radios.map(({ checked }) => checked), [true, false, true, false]);
  assert.deepEqual(radios.map(({ value }) => value), ["local", "utc", "local", "utc"]);
});

test("storage failures keep a session choice and default unreadable preference to UTC", () => {
  const control = { value: "local" };
  const time = { textContent: "UTC initial" };
  const zone = { textContent: "UTC" };
  const node = { dataset: { iso: "2026-10-11T15:04:05Z" }, querySelector: (selector) => selector === "time" ? time : zone };
  const doc = { querySelectorAll: (selector) => selector === "[data-time-preference]" ? [control] : [node], addEventListener() {} };
  const win = { localStorage: { getItem() { throw new Error("blocked"); }, setItem() { throw new Error("blocked"); } } };

  assert.equal(initTimeDisplayPreference(doc, win), "utc");
  assert.equal(setTimeDisplayPreference("local", doc, win), "local");
  assert.equal(control.value, "local");
  assert.notEqual(time.textContent, "UTC initial");
});

test("hook formats a mounted timestamp and removes status listeners on destroy", () => {
  const listeners = new Map();
  const time = { textContent: "UTC initial" };
  const zone = { textContent: "UTC" };
  const status = { textContent: "" };
  const fallback = { textContent: "", hidden: true };
  const el = {
    dataset: { iso: "2026-10-11T15:04:05.123456Z" },
    querySelector(selector) {
      if (selector === "time") return time;
      if (selector === "[data-time-zone]") return zone;
      if (selector === "[data-time-copy-status]") return status;
      if (selector === "[data-time-copy-fallback]") return fallback;
      return null;
    },
    addEventListener(type, listener) { listeners.set(type, listener); },
    removeEventListener(type) { listeners.delete(type); }
  };
  const hook = { ...TimeDisplay, el };

  hook.mounted();
  assert.notEqual(time.textContent, "UTC initial");
  assert.notEqual(zone.textContent, "UTC");
  listeners.get("clipboard:copied")();
  assert.equal(status.textContent, "Timestamp copied.");
  listeners.get("clipboard:failed")({ detail: { text: el.dataset.iso } });
  assert.equal(status.textContent, "Clipboard unavailable. Select and copy the UTC timestamp below.");
  assert.equal(fallback.textContent, el.dataset.iso);
  assert.equal(fallback.hidden, false);
  listeners.get("clipboard:copied")();
  assert.equal(fallback.hidden, true);
  hook.destroyed();
  assert.equal(listeners.size, 0);
});

test("copy failure provides the exact original value for manual copy", () => {
  const status = { textContent: "" };
  TimeDisplay.setStatus.call({ el: { querySelector: () => status } }, "Clipboard unavailable. Select and copy: 2026-10-11T15:04:05.123456Z");
  assert.equal(status.textContent, "Clipboard unavailable. Select and copy: 2026-10-11T15:04:05.123456Z");
});

test("Clipboard failure event carries the untouched ISO value", async () => {
  const priorNavigator = Object.getOwnPropertyDescriptor(globalThis, "navigator");
  const listeners = new Map();
  const events = [];
  const iso = "2026-10-11T15:04:05.123456Z";
  const el = {
    dataset: { clipboardText: iso },
    closest() { return null; },
    addEventListener(type, listener) { listeners.set(type, listener); },
    dispatchEvent(event) { events.push(event); }
  };
  Object.defineProperty(globalThis, "navigator", {
    configurable: true,
    value: { clipboard: { writeText: async () => { throw new Error("denied"); } } }
  });

  try {
    Clipboard.mounted.call({ el });
    await listeners.get("click")();
    assert.equal(events.at(-1).type, "clipboard:failed");
    assert.equal(events.at(-1).detail.text, iso);
    assert.equal(el.dataset.copied, undefined);
  } finally {
    if (priorNavigator) Object.defineProperty(globalThis, "navigator", priorNavigator);
    else delete globalThis.navigator;
  }
});
