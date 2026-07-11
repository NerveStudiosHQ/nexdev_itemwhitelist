import en from '../../../locales/en.json';

// The bundled English file is the fallback; the Lua client overlays the active
// language (ox_lib's flattened locale dict) via the `open` NUI message.
let dict = { ...en };

export function setLocales(locales) {
  if (locales && typeof locales === 'object') {
    dict = { ...en, ...locales };
  }
}

// Same %s / %d placeholders as Lua's string.format, consumed left to right.
export function t(key, ...args) {
  let str = dict[key] ?? key;
  if (args.length) {
    let i = 0;
    str = str.replace(/%[sd]/g, (m) => (i < args.length ? String(args[i++]) : m));
  }
  return str;
}
