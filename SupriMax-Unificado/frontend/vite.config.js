import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// Em desenvolvimento, /api é encaminhado para o backend (porta 3001).
// allowedHosts: true permite abrir o painel pelo link do GitHub Codespaces.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    allowedHosts: true,
    proxy: { '/api': 'http://localhost:3001' },
  },
});
