import { isEnvBrowser } from './misc';

const nativeFetch = window.fetch;

// POSTs to the FiveM NUI callback endpoint and returns the parsed JSON. In a
// plain browser (vite dev) there is no CFX endpoint, so we log and resolve null.
export async function fetchNui(eventName, data) {
  if (isEnvBrowser()) {
    // eslint-disable-next-line no-console
    console.log('[nui:dev]', eventName, data);
    return null;
  }

  const resourceName = window.GetParentResourceName
    ? window.GetParentResourceName()
    : 'nexdev_itemwhitelist';

  try {
    const resp = await nativeFetch(`https://${resourceName}/${eventName}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data ?? {})
    });
    return await resp.json().catch(() => null);
  } catch (_err) {
    return null;
  }
}
