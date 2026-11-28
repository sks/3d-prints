/**
 * Lightweight, composable reactive state store and domain event bus.
 * Keeps application state transitions explicit and decouples domain controllers.
 */

export function createStore(initialState = {}) {
  let state = { ...initialState };
  const listeners = new Set();
  const eventHandlers = new Map();

  function getState() {
    return state;
  }

  function setState(patch) {
    const partial = typeof patch === "function" ? patch(state) : patch;
    if (!partial || typeof partial !== "object") return state;
    const prevState = state;
    state = { ...state, ...partial };
    for (const listener of listeners) {
      listener(state, prevState);
    }
    return state;
  }

  function subscribe(listener) {
    listeners.add(listener);
    return () => listeners.delete(listener);
  }

  function on(eventName, handler) {
    if (!eventHandlers.has(eventName)) {
      eventHandlers.set(eventName, new Set());
    }
    eventHandlers.get(eventName).add(handler);
    return () => eventHandlers.get(eventName)?.delete(handler);
  }

  function emit(eventName, payload) {
    const handlers = eventHandlers.get(eventName);
    if (!handlers) return;
    for (const handler of handlers) {
      handler(payload, state);
    }
  }

  return {
    getState,
    setState,
    subscribe,
    on,
    emit,
  };
}
