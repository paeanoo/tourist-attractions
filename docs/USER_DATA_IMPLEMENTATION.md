# 用户收藏和对比功能实现说明

## 概述

本次更新将用户收藏和对比功能从本地存储（localStorage）迁移到数据库存储，实现了每个用户独立的数据管理。

## 数据库表结构

### 1. 用户收藏表 (user_favorites)

存储用户的收藏景点。

```sql
create table public.user_favorites (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  landmark_id bigint not null references public.landmarks(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, landmark_id)
);
```

### 2. 用户对比表 (user_compare)

存储用户的对比列表（最多5个景点）。

```sql
create table public.user_compare (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  landmark_id bigint not null references public.landmarks(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, landmark_id)
);
```

## 安装步骤

### 1. 执行 SQL 脚本

在 Supabase SQL Editor 中执行 `docs/user-favorites-compare.sql` 文件，创建所需的表和策略。

### 2. 验证 RLS 策略

确保行级安全策略（RLS）已正确启用：
- 用户只能查看、添加、删除自己的收藏和对比数据
- 未登录用户无法访问这些数据

## 功能特性

### 数据隔离
- ✅ 每个用户的数据完全独立
- ✅ 用户退出登录后，数据自动清除（前端状态）
- ✅ 切换账号时，自动加载新用户的数据

### 数据持久化
- ✅ 数据存储在数据库中，跨设备同步
- ✅ 用户删除账号时，数据自动级联删除

### 限制
- ✅ 对比列表最多5个景点（数据库触发器限制）
- ✅ 收藏列表无限制

## 代码变更

### 新增文件
1. `docs/user-favorites-compare.sql` - 数据库表结构
2. `src/services/userDataService.js` - 数据库操作服务

### 修改文件
1. `src/composables/useFavorite.js` - 从 localStorage 改为数据库
2. `src/composables/useCompare.js` - 从 localStorage 改为数据库
3. `src/App.vue` - 添加用户状态监听，自动加载/清除数据
4. `src/views/CompareView.vue` - 更新为异步操作
5. `src/views/FavoritesView.vue` - 更新为异步操作
6. `src/components/CompareButton.vue` - 更新为异步操作
7. `src/components/FavoriteButton.vue` - 更新为异步操作

## API 接口

### 收藏相关
- `getUserFavorites()` - 获取用户的所有收藏
- `addFavorite(landmarkId)` - 添加收藏
- `removeFavorite(landmarkId)` - 移除收藏
- `clearAllFavorites()` - 清空所有收藏

### 对比相关
- `getUserCompareList()` - 获取用户的对比列表
- `addToCompare(landmarkId)` - 添加对比项
- `removeFromCompare(landmarkId)` - 移除对比项
- `clearAllCompare()` - 清空对比列表

## 注意事项

1. **登录要求**：收藏和对比功能需要用户登录后才能使用。未登录用户尝试操作时会收到错误提示。

2. **数据加载**：用户登录后，系统会自动从数据库加载用户的收藏和对比数据。

3. **数据同步**：所有操作都会实时同步到数据库，确保数据一致性。

4. **错误处理**：如果数据库操作失败，会在控制台输出错误信息，但不会影响用户体验。

## 测试建议

1. 测试用户登录后数据加载
2. 测试用户退出后数据清除
3. 测试切换账号时数据切换
4. 测试对比列表5个限制
5. 测试跨设备数据同步

