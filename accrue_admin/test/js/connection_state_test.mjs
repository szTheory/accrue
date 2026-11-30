import assert from "node:assert/strict";
import test from "node:test";

import { ConnectionState } from "../../assets/js/hooks/connection_state.js";

function noticeHook() {
  return Object.assign(Object.create(ConnectionState), {
    status: { hidden: true },
    message: {
      textContent: "\n  ",
      dataset: { disconnectedCopy: "Reconnecting… Billing actions are paused." }
    }
  });
}

test("a reconnect before the delay never shows a notice", (t) => {
  t.mock.timers.enable({ apis: ["setTimeout"] });
  const hook = noticeHook();

  hook.scheduleNotice();
  t.mock.timers.tick(1499);
  assert.equal(hook.status.hidden, true);

  hook.hideNotice();
  t.mock.timers.tick(1);
  assert.equal(hook.status.hidden, true);
  assert.equal(hook.message.textContent, "");
});

test("previews sharing an outage show one notice and clear it on recovery", (t) => {
  t.mock.timers.enable({ apis: ["setTimeout"] });
  const first = noticeHook();
  const second = noticeHook();
  t.after(() => {
    first.hideNotice();
    second.hideNotice();
  });

  first.scheduleNotice();
  second.scheduleNotice();
  t.mock.timers.tick(1500);
  assert.equal(first.status.hidden, false);
  assert.match(first.message.textContent, /Billing actions are paused/);
  assert.equal(second.status.hidden, true);
  assert.equal(second.message.textContent.trim(), "");

  first.hideNotice();
  assert.equal(second.status.hidden, false);
  second.hideNotice();
  assert.equal(first.status.hidden, true);
  assert.equal(second.status.hidden, true);
});
