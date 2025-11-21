# 部署空白页问题排查指南

## 问题症状

部署到网站后，打开页面显示空白，没有任何内容。

## 常见原因和解决方案

### 1. 路由配置问题（最常见）

**问题：** 使用 `createWebHistory()` 的 SPA 应用在静态托管上需要服务器重定向配置。

**解决方案：**

#### 如果部署到 Netlify

创建 `netlify.toml` 文件（在项目根目录）：

```toml
[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

#### 如果部署到 Vercel

创建 `vercel.json` 文件（在项目根目录）：

```json
{
  "rewrites": [
    {
      "source": "/(.*)",
      "destination": "/index.html"
    }
  ]
}
```

#### 如果部署到 GitHub Pages

1. 修改 `vite.config.js`，使用 hash 路由：

```js
import { createWebHashHistory } from 'vue-router';

const router = createRouter({
  history: createWebHashHistory(), // 改为 hash 模式
  routes,
});
```

或者配置 GitHub Pages 的 `_redirects` 文件（在 `public` 目录）：

```
/*    /index.html   200
```

#### 如果部署到其他静态托管

确保所有路由都重定向到 `index.html`，返回 200 状态码（不是 404）。

### 2. 资源路径问题

**问题：** 如果部署到子目录（如 `https://example.com/my-app/`），资源路径可能不正确。

**解决方案：**

在 `vite.config.js` 中设置 `base`：

```js
export default defineConfig({
  base: '/my-app/', // 你的子目录路径
  // ... 其他配置
});
```

### 3. JavaScript 错误

**问题：** 应用启动时出现 JavaScript 错误，导致页面无法渲染。

**排查步骤：**

1. 打开浏览器开发者工具（F12）
2. 查看 Console 标签页，检查是否有错误
3. 查看 Network 标签页，检查资源是否加载成功

**常见错误：**

- `Cannot read property 'xxx' of null` - 某个对象为 null
- `Failed to fetch` - API 请求失败
- `Module not found` - 模块导入错误

### 4. 环境变量问题

**问题：** Supabase 环境变量未正确配置。

**解决方案：**

#### 在构建时设置环境变量

大多数部署平台支持在构建时设置环境变量：

- **Netlify**: Site settings > Environment variables
- **Vercel**: Project settings > Environment Variables
- **GitHub Pages**: 需要在构建脚本中设置

#### 检查环境变量

在浏览器控制台运行：

```javascript
console.log('Supabase URL:', import.meta.env.VITE_SUPABASE_URL);
console.log('Supabase Key:', import.meta.env.VITE_SUPABASE_ANON_KEY);
```

如果显示 `undefined`，说明环境变量未正确设置。

### 5. CORS 问题

**问题：** Supabase API 请求被 CORS 策略阻止。

**解决方案：**

在 Supabase 项目设置中，确保你的域名已添加到允许的域名列表。

### 6. 构建输出问题

**问题：** 构建失败或输出不完整。

**排查步骤：**

1. 本地运行构建命令：
   ```bash
   npm run build
   ```

2. 检查 `dist` 目录是否包含所有文件：
   - `index.html`
   - `assets/` 目录（包含 JS 和 CSS 文件）
   - 其他静态资源

3. 本地预览构建结果：
   ```bash
   npm run preview
   ```

### 7. 浏览器兼容性问题

**问题：** 某些浏览器不支持现代 JavaScript 特性。

**解决方案：**

检查 `package.json` 中的 `browserslist` 配置，或使用 `@vitejs/plugin-legacy` 插件。

## 快速诊断清单

- [ ] 检查浏览器控制台是否有错误
- [ ] 检查 Network 标签页，资源是否加载成功
- [ ] 确认服务器重定向配置正确
- [ ] 确认环境变量已正确设置
- [ ] 确认构建输出完整
- [ ] 尝试本地预览构建结果（`npm run preview`）
- [ ] 检查部署平台的构建日志

## 调试技巧

### 1. 添加诊断信息

在 `index.html` 中添加：

```html
<div id="app">
  <div style="padding: 2rem; text-align: center;">
    <p>正在加载应用...</p>
    <p id="debug-info"></p>
  </div>
</div>
<script>
  document.getElementById('debug-info').textContent = 
    'URL: ' + window.location.href + 
    ' | Base: ' + (import.meta.env.BASE_URL || '/');
</script>
```

### 2. 检查应用是否挂载

在浏览器控制台运行：

```javascript
document.getElementById('app').innerHTML
```

如果返回空字符串或只有初始内容，说明 Vue 应用未成功挂载。

### 3. 检查路由

在浏览器控制台运行：

```javascript
// 如果使用 Vue Router
window.__VUE_ROUTER__ || 'Router not found'
```

## 推荐的部署配置

### Netlify 配置示例

`netlify.toml`:

```toml
[build]
  command = "npm run build"
  publish = "dist"

[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200

[build.environment]
  NODE_VERSION = "20"
```

### Vercel 配置示例

`vercel.json`:

```json
{
  "buildCommand": "npm run build",
  "outputDirectory": "dist",
  "rewrites": [
    {
      "source": "/(.*)",
      "destination": "/index.html"
    }
  ]
}
```

## 仍然无法解决？

1. 检查部署平台的构建日志
2. 查看浏览器控制台的完整错误信息
3. 尝试在本地构建并预览，确认问题是否与部署环境相关
4. 检查 Supabase 项目状态和 API 限制

