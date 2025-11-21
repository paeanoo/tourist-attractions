# 用户删除问题完整解决方案

## 问题

在 Supabase Authentication 页面手动删除用户时，出现错误：
```
Failed to delete selected users: Database error deleting user
```

即使执行了 SQL 修复脚本，仍然无法删除。

## 根本原因

Supabase 管理面板删除用户时，即使使用 `service_role`，RLS (Row Level Security) 策略仍然可能阻止删除操作。这是 Supabase 的安全机制。

## 解决方案

### 方案 1: 使用删除函数（推荐）

**步骤：**

1. **执行最终修复脚本**（如果还没执行）：
   ```sql
   -- 在 Supabase SQL Editor 中执行
   -- docs/fix-user-deletion-final.sql
   ```

2. **在删除用户之前，先执行删除函数**：
   ```sql
   -- 在 Supabase SQL Editor 中执行
   -- 替换 'user-uuid-here' 为实际的用户 ID
   select public.prepare_user_deletion('user-uuid-here');
   ```

3. **然后在 Supabase Authentication 页面删除用户**

**这个函数会：**
- ✅ 完全绕过 RLS（使用 `security definer`）
- ✅ 删除所有 public schema 中的相关数据
- ✅ 为删除 auth.users 做准备

### 方案 2: 使用 Node.js 脚本（最可靠）

**步骤：**

1. **安装依赖**：
   ```bash
   npm install @supabase/supabase-js dotenv
   ```

2. **创建 `.env` 文件**（在项目根目录）：
   ```env
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
   ```
   
   > 获取 Service Role Key：在 Supabase 管理面板，Settings > API > service_role key

3. **执行删除脚本**：
   ```bash
   node scripts/delete-user.js <user-id>
   ```
   
   示例：
   ```bash
   node scripts/delete-user.js 123e4567-e89b-12d3-a456-426614174000
   ```

**这个脚本会：**
- ✅ 自动删除所有 public schema 中的数据
- ✅ 使用 Admin API 删除 auth.users 中的用户
- ✅ 完全绕过 RLS 限制

### 方案 3: 手动删除（如果以上都不工作）

**步骤：**

1. **查找用户 ID**：
   ```sql
   select id, email from auth.users where email = 'user@example.com';
   ```

2. **手动删除所有相关数据**：
   ```sql
   -- 删除 ratings
   delete from public.ratings where user_id = 'user-uuid-here';
   
   -- 删除 comments（如果有）
   delete from public.comments where user_id = 'user-uuid-here';
   
   -- 删除 profiles（最后删除）
   delete from public.profiles where id = 'user-uuid-here';
   ```

3. **在 Supabase Authentication 页面删除用户**

## 诊断问题

如果仍然无法删除，运行诊断脚本：

```sql
-- 在 Supabase SQL Editor 中执行
-- docs/diagnose-user-deletion-deep.sql
```

这个脚本会检查：
- ✅ 所有外键约束的 `delete_rule`
- ✅ 所有表的 RLS 状态和 DELETE 策略
- ✅ 所有可能阻止删除的触发器
- ✅ 所有引用用户数据的表

## 预防措施

执行 `docs/fix-user-deletion-final.sql` 后，应该可以：
- ✅ 在管理面板直接删除用户（如果 RLS 策略正确）
- ✅ 使用删除函数准备删除（如果直接删除失败）
- ✅ 使用 Node.js 脚本删除（最可靠的方法）

## 相关文件

- `docs/fix-user-deletion-final.sql` - 最终修复脚本（推荐）
- `docs/diagnose-user-deletion-deep.sql` - 深度诊断脚本
- `scripts/delete-user.js` - Node.js 删除脚本
- `docs/fix-user-deletion-automatic.sql` - 自动修复脚本（旧版本）

## 常见问题

### Q: 为什么执行了 SQL 脚本还是无法删除？

A: 可能是因为：
1. Supabase 管理面板删除用户时，RLS 策略仍然生效
2. 有其他表也引用了用户数据，但没有 DELETE 策略
3. 有触发器阻止了删除

**解决方法：** 使用方案 1 或方案 2（删除函数或 Node.js 脚本）

### Q: 删除函数和 Node.js 脚本有什么区别？

A: 
- **删除函数**：需要在 Supabase SQL Editor 中手动调用，然后去管理面板删除
- **Node.js 脚本**：完全自动化，一键删除，最可靠

### Q: 如何获取用户 ID？

A: 
```sql
-- 通过邮箱查找
select id, email from auth.users where email = 'user@example.com';

-- 或者列出所有用户
select id, email, created_at from auth.users order by created_at desc;
```

### Q: Service Role Key 在哪里？

A: 在 Supabase 管理面板：
1. 点击 Settings（设置）
2. 点击 API
3. 找到 `service_role` key（注意：这是敏感信息，不要泄露）

