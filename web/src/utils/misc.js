// True when running in a plain browser tab (vite dev) rather than inside the
// FiveM CEF webview. CEF injects `invokeNative`; the browser never has it.
export const isEnvBrowser = () => !window.invokeNative;
