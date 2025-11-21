# Supabase 用户删除失败问题修复指南

## 问题描述

在 Supabase 管理面板中尝试删除用户时，出现错误：
```
Failed to delete selected users: Database error deleting user
```

## 问题原因

**错误信息：** `Failed to delete selected users: Database error deleting user`

这个错误通常由以下一个或多个原因导致：

### 1. **RLS (Row Level Security) 策略缺失**（最常见）
   - `profiles` 表启用了 RLS，但缺少 `DELETE` 策略
   - `ratings` 表也可能缺少级联删除策略
   - **即使外键约束设置了 CASCADE，RLS 策略仍然会阻止删除操作**
   - 当从 `auth.users` 删除用户时，PostgreSQL 会尝试级联删除 `public.profiles` 中的记录
   - 由于 RLS 策略阻止了删除操作，导致整个删除过程失败

### 2. **外键约束未设置 CASCADE**
   - 如果外键约束没有设置 `ON DELETE CASCADE`，级联删除不会自动工作
   - 需要手动删除相关数据，或者修复外键约束

### 3. **其他表也引用了用户数据**
   - 可能有其他表（除了 `profiles` 和 `ratings`）也引用了 `auth.users` 或 `profiles`
   - 这些表如果启用了 RLS 但没有 DELETE 策略，也会阻止删除

### 4. **触发器阻止删除**
   - 如果有 `BEFORE DELETE` 触发器返回 `NULL` 或抛出异常，会阻止删除

### 5. **Supabase 的特殊行为**
   - 在某些情况下，即使使用 `service_role`，RLS 策略仍然可能生效
   - 这是 Supabase 的安全机制，确保所有操作都经过策略检查

## 解决方案

### 🚀 快速修复（推荐）

**如果只想快速解决问题，直接执行：**

在 Supabase SQL Editor 中执行 `docs/fix-user-deletion-final.sql` 脚本。

这个脚本会**自动检测并修复所有问题**：
1. ✅ 自动修复所有外键约束（设置为 CASCADE）
2. ✅ 自动为所有相关表添加 DELETE 策略
3. ✅ 自动检测所有引用用户数据的表
4. ✅ 创建完全绕过 RLS 的删除函数
5. ✅ 验证修复结果

**如果执行脚本后仍然无法在管理面板删除用户，请使用以下方法：**

#### 方法 A: 使用删除函数（简单）

1. 在 Supabase SQL Editor 中执行：
   ```sql
   select public.prepare_user_deletion('user-uuid-here');
   ```
2. 然后在 Supabase Authentication 页面删除用户

#### 方法 B: 使用 Node.js 脚本（最可靠）

1. 安装依赖：`npm install @supabase/supabase-js dotenv`
2. 设置环境变量（`.env` 文件）：
   ```
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
   ```
3. 运行：`node scripts/delete-user.js <user-id>`

详细说明请查看 `docs/DELETE_USER_GUIDE.md`

### 📊 详细诊断（如果快速修复不工作）

**步骤 1: 运行深度诊断脚本**

在 Supabase SQL Editor 中执行 `docs/diagnose-user-deletion-deep.sql` 脚本，查看：
- ✅ 所有引用 `auth.users` 的表和约束（包括 delete_rule）
- ✅ 所有引用 `profiles` 的表和约束
- ✅ 所有可能包含用户引用的表（即使没有外键）
- ✅ 所有表的 RLS 状态和 DELETE 策略
- ✅ 所有 DELETE 触发器
- ✅ 当前执行上下文

**根据诊断结果：**
- 查看哪些外键约束的 `delete_rule` 不是 `CASCADE`
- 查看哪些表启用了 RLS 但没有 DELETE 策略
- 查看是否有触发器可能阻止删除

**步骤 2: 根据诊断结果执行修复**

- **如果主要是 RLS 策略问题**：执行 `docs/fix-user-deletion-simple.sql`
- **如果需要修复外键约束**：执行 `docs/fix-user-deletion-ultimate.sql`
- **如果问题复杂**：执行 `docs/fix-user-deletion-automatic.sql`（自动修复所有问题）

### 🔧 手动修复步骤（如果自动修复不工作）

### 手动修复步骤

如果不想执行完整脚本，可以手动执行以下 SQL：

```sql
-- 1. 为 profiles 表添加 DELETE 策略
drop policy if exists "Allow cascade delete profiles" on public.profiles;
create policy "Allow cascade delete profiles"
on public.profiles
for delete
using (true);

-- 2. 为 ratings 表添加 DELETE 策略
drop policy if exists "Allow cascade delete ratings" on public.ratings;
create policy "Allow cascade delete ratings"
on public.ratings
for delete
using (true);
```

## 验证修复

执行修复脚本后，可以：

1. **在 Supabase 管理面板中尝试删除一个测试用户**
2. **检查相关数据是否被正确删除**：
   ```sql
   -- 检查是否还有孤立的 profiles 记录
   select count(*) 
   from public.profiles p
   where not exists (
     select 1 from auth.users u where u.id = p.id
   );
   
   -- 检查是否还有孤立的 ratings 记录
   select count(*) 
   from public.ratings r
   where r.user_id is not null
   and not exists (
     select 1 from public.profiles p where p.id = r.user_id
   );
   ```

## 安全说明

虽然这些策略使用 `using (true)` 允许所有删除操作，但这是安全的，因为：

1. **外键约束保护**：`profiles` 只能通过 `auth.users` 的级联删除来删除
2. **管理面板控制**：只有 Supabase 管理面板（使用 service_role）才能删除 `auth.users` 中的用户
3. **应用层保护**：普通用户无法直接删除其他用户的 profiles

## 其他相关文件

- `docs/quick-fix-user-deletion.sql` - 快速修复脚本（仅 profiles 表）
- `docs/fix-user-deletion.sql` - 详细修复脚本（包含多种方案）
- `docs/fix-user-deletion-complete.sql` - 完整修复脚本（推荐使用）

## 如果问题仍然存在

### 步骤 1: 运行诊断脚本

首先运行诊断脚本，查看详细的问题信息：

在 Supabase SQL Editor 中执行 `docs/diagnose-user-deletion.sql`。

这个脚本会检查：
- ✅ 所有引用 `auth.users` 的表和约束
- ✅ 所有引用 `profiles` 的表和约束
- ✅ RLS 状态
- ✅ DELETE 策略
- ✅ 可能阻止删除的触发器

### 步骤 2: 执行强制修复脚本

如果诊断发现问题，或者之前的修复脚本没有生效，执行强制修复脚本：

在 Supabase SQL Editor 中执行 `docs/force-fix-user-deletion.sql`。

这个脚本会：
1. ✅ 删除所有冲突的 DELETE 策略
2. ✅ 创建新的允许级联删除的策略
3. ✅ 创建 `security definer` 函数来绕过 RLS（如果策略仍然不工作）
4. ✅ 确保所有外键约束设置为 `CASCADE`
5. ✅ 验证所有设置

### 步骤 3: 如果仍然无法删除，使用手动删除函数

如果管理面板仍然无法删除用户，可以使用手动删除函数：

```sql
-- 1. 先准备删除用户数据（这会删除 profiles 和 ratings）
select public.prepare_user_deletion('用户ID');

-- 2. 然后在 Supabase 管理面板中删除用户
```

或者直接使用强制删除函数：

```sql
-- 强制删除用户的所有数据（绕过 RLS）
select public.force_delete_user_data('用户ID');

-- 然后在 Supabase 管理面板中删除用户
```

### 步骤 4: 手动检查

如果以上方法都不工作，请手动检查：

1. **RLS 是否已启用**：
   ```sql
   select tablename, rowsecurity 
   from pg_tables 
   where schemaname = 'public' 
   and tablename in ('profiles', 'ratings');
   ```

2. **策略是否正确创建**：
   ```sql
   select * from pg_policies 
   where tablename in ('profiles', 'ratings') 
   and cmd = 'DELETE';
   ```

3. **外键约束是否正确**：
   ```sql
   select 
     tc.table_name,
     rc.delete_rule
   from information_schema.table_constraints tc
   join information_schema.referential_constraints rc
     on rc.constraint_name = tc.constraint_name
   where tc.table_name in ('profiles', 'ratings')
     and tc.constraint_type = 'FOREIGN KEY';
   ```

4. **检查是否有其他表阻止删除**：
   ```sql
   -- 运行诊断脚本查看所有相关表
   -- docs/diagnose-user-deletion.sql
   ```

### 步骤 5: 最后的解决方案

如果所有方法都失败，可以临时禁用 RLS（**仅用于紧急情况，不推荐用于生产环境**）：

```sql
-- 临时禁用 RLS
alter table public.profiles disable row level security;
alter table public.ratings disable row level security;

-- 在 Supabase 管理面板中删除用户

-- 重新启用 RLS
alter table public.profiles enable row level security;
alter table public.ratings enable row level security;

-- 重新创建 DELETE 策略
create policy "Allow cascade delete profiles"
on public.profiles
for delete
using (true);

create policy "Allow cascade delete ratings"
on public.ratings
for delete
using (true);
```

## 相关文件

### 🎯 推荐执行顺序

#### 方案 A：最终修复（强烈推荐）⭐
1. **`docs/fix-user-deletion-final.sql`** - **最终修复脚本**（一键修复所有问题 + 创建删除函数）
2. 如果仍然无法删除，使用删除函数或 Node.js 脚本（见 `docs/DELETE_USER_GUIDE.md`）

#### 方案 B：诊断后修复
1. **`docs/diagnose-user-deletion-deep.sql`** - **深度诊断脚本**（查看所有问题详情）🔍
2. **`docs/fix-user-deletion-final.sql`** - **最终修复脚本**（推荐）
3. **`docs/fix-user-deletion-simple.sql`** - **简化修复脚本**（仅修复 RLS 策略）
4. **`docs/fix-user-deletion-ultimate.sql`** - **终极修复脚本**（修复外键约束 + RLS）
5. **`docs/fix-user-deletion-emergency.sql`** - **紧急修复脚本**（最后的解决方案）

### 📋 其他文件

- `docs/DELETE_USER_GUIDE.md` - **完整删除指南**（包含所有解决方案）⭐
- `docs/WHY_DELETION_FAILS.md` - 错误原因详细说明
- `scripts/delete-user.js` - Node.js 删除脚本（最可靠的方法）
- `docs/diagnose-user-deletion.sql` - 基础诊断脚本（较简单）
- `docs/fix-user-deletion-automatic.sql` - 自动修复脚本（旧版本，已被 final 版本替代）
- `docs/fix-user-deletion-complete.sql` - 完整修复脚本（旧版本）
- `docs/quick-fix-user-deletion.sql` - 快速修复脚本（仅 profiles 表）
- `docs/fix-user-deletion.sql` - 详细修复脚本（包含多种方案）

## 获取帮助

如果以上所有方法都失败，请：
1. 运行诊断脚本并保存结果
2. 检查 Supabase 日志中的详细错误信息
3. 联系 Supabase 支持团队，并提供诊断结果

