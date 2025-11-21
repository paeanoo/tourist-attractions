import { fileURLToPath, URL } from 'node:url'

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// https://vite.dev/config/
export default defineConfig({
  plugins: [
    vue(),
  ],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url))
    },
  },
  // 如果部署到子目录，取消注释并设置 base
  // base: '/your-subdirectory/',
  build: {
    // 确保资源路径正确
    assetsDir: 'assets',
    // 生成 source map 以便调试
    sourcemap: false,
    // 优化构建
    rollupOptions: {
      output: {
        // 确保资源文件名稳定
        assetFileNames: 'assets/[name]-[hash][extname]',
        chunkFileNames: 'assets/[name]-[hash].js',
        entryFileNames: 'assets/[name]-[hash].js',
      },
    },
  },
})
