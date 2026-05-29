import { useEffect, useRef } from 'react';

// Subscribes to `window.message` events of shape { action, data } that the Lua
// client pushes via SendNUIMessage. The handler ref is kept fresh so callers
// can pass inline closures without re-binding the listener each render.
export function useNuiEvent(action, handler) {
  const savedHandler = useRef(handler);

  useEffect(() => {
    savedHandler.current = handler;
  }, [handler]);

  useEffect(() => {
    const listener = (event) => {
      const payload = event.data || {};
      if (payload.action === action) {
        savedHandler.current(payload.data);
      }
    };
    window.addEventListener('message', listener);
    return () => window.removeEventListener('message', listener);
  }, [action]);
}
