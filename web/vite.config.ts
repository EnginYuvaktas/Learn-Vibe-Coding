import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

export default defineConfig({
  plugins: [react()],
  // Firebase parçaları baştan birlikte hazırlansın; sonradan eklenince sayfa hata vermesin.
  optimizeDeps: {
    include: ['firebase/app', 'firebase/app-check', 'firebase/ai', 'firebase/auth', 'firebase/firestore'],
  },
})
