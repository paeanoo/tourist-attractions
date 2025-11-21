# 旅游景点推荐前端

基于 Vue 3 + Vite 的单页应用，按《旅游景点推荐网站需求文档》实现首页、景点详情页、地区筛选页，并与 Supabase PostgreSQL 数据库实时交互，动态展示景点、地区、类别及评分数据。

## 功能速览

- 首页：按评分降序展示所有景点，支持地区 / 类别筛选。
- 景点详情：展示景点全量信息、平均评分，并可提交 1-5 星评分写入 `ratings` 表。
- 地区页：切换地区后自动加载该地区全部景点并排序。

## 环境变量

在 `frontend/.env`（或 `.env.local`）中配置 Supabase 项目信息：

```
VITE_SUPABASE_URL=https://xxxx.supabase.co
VITE_SUPABASE_ANON_KEY=你的AnonKey
```

若未设置，上述页面将无法加载真实数据。

## Supabase 表结构

确保数据库存在以下表（字段名与需求文档一致）：

- `landmarks`：景点基本信息，包含 `region_id`、`category_id`、`average_rating`。
- `regions`：地区枚举。
- `categories`：景点类别。
- `ratings`：用户评分记录，`landmark_id` 外键指向景点。
- `landmark_media`：景点图片档案。记录 `image_url`、`source_name/source_url`、`license`、`is_verified` 等字段，用于展示来源已核实的素材及说明。

前端会优先展示 `landmark_media` 中 `is_verified=true` 的图片，并在卡片/详情页标注来源及授权信息；若无验证素材，则回退到 `landmarks.image_url`。

`average_rating` 可以通过触发器或定时任务维护，也可在前端根据 `ratings` 聚合结果回填。

## 本地开发

```bash
cd frontend
npm install
npm run dev
```

## 生产构建

```bash
npm run build
```

将 `dist` 目录部署到任意静态站点（例如 Netlify），并在运行环境中继续提供上述 Supabase 环境变量即可。

## 部署说明

### 快速部署

1. **构建项目**：
   ```bash
   npm run build
   ```

2. **部署 `dist` 目录**到你的静态托管服务

3. **配置环境变量**（在部署平台设置）：
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`

### 部署平台配置

#### Netlify

创建 `netlify.toml`（在项目根目录）：

```toml
[build]
  command = "npm run build"
  publish = "dist"

[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

#### Vercel

创建 `vercel.json`（在项目根目录）：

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

#### GitHub Pages

如果部署到子目录，修改 `vite.config.js`：

```js
export default defineConfig({
  base: '/your-repo-name/', // 你的仓库名称
  // ... 其他配置
});
```

### 部署后空白页问题？

如果部署后页面显示空白，请查看 [部署故障排查指南](./docs/DEPLOYMENT_TROUBLESHOOTING.md)。

常见原因：
- 路由配置问题（需要服务器重定向）
- 环境变量未正确设置
- JavaScript 错误（检查浏览器控制台）
- 资源路径问题（部署到子目录时）
