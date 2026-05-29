import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// Single-bundle build so the FiveM ui_page can ship a handful of static files.
// Asset names are stable (no content hash) to match the fxmanifest `files{}`
// globs (web/build/assets/*.js|*.css|*.png).
export default defineConfig({
    plugins: [react()],
    base: './',
    build: {
        outDir: 'build',
        emptyOutDir: true,
        assetsDir: 'assets',
        rollupOptions: {
            output: {
                entryFileNames: 'assets/[name].js',
                chunkFileNames: 'assets/[name].js',
                assetFileNames: 'assets/[name][extname]'
            }
        }
    }
});
