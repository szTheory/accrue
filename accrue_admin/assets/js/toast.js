// Keep opt-in preview regions independent of one another and of page-level feedback.
const toasts = new WeakMap();

export function showToast(message, { duration = 2500, region } = {}) {
  if (typeof document === "undefined" || !document.body) return;
  const container = region ?? document.body;
  let state = toasts.get(container);
  if (state?.toast.parentElement !== container) {
    const toast = document.createElement("div");
    toast.dataset.axToast = "true";
    toast.className = "ax-toast";
    toast.setAttribute("role", "status");
    container.append(toast);
    state = { toast, timeout: null };
    toasts.set(container, state);
  }
  const { toast } = state;
  clearTimeout(state.timeout);
  toast.textContent = message;
  toast.hidden = false;
  state.timeout = setTimeout(() => { toast.hidden = true; }, duration);
}

