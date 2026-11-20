import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vite';
import laravel from 'laravel-vite-plugin';
import tailwindcss from '@tailwindcss/vite';

const releaseDirectory = fileURLToPath(new URL('.', import.meta.url));
const publicDirectory = resolve(releaseDirectory, '../../public_html/crm');

export default defineConfig({
    plugins: [
        laravel({
            input: ['resources/css/app.css'],
            refresh: true,
            publicDirectory,
            buildDirectory: 'build',
        }),
        tailwindcss(),
    ],
    build: {
        emptyOutDir: true,
    },
});
