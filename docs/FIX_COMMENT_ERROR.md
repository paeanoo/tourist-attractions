# 修复评论提交错误

## 错误信息
```
duplicate key value violates unique constraint "ratings_landmark_id_user_id_key"
```

## 问题原因
数据库中的 `ratings` 表存在唯一约束，阻止同一用户对同一景点有多条评论。

## 解决方案

### 方法1：使用提供的 SQL 脚本（推荐）

1. 打开 Supabase Dashboard
2. 进入 SQL Editor
3. 打开文件 `docs/remove-ratings-unique-constraint.sql`
4. 复制全部内容到 SQL Editor
5. 点击 "Run" 执行

### 方法2：直接执行 SQL 命令

在 Supabase SQL Editor 中执行：

```sql
-- 移除唯一约束
ALTER TABLE public.ratings 
DROP CONSTRAINT IF EXISTS ratings_landmark_id_user_id_key;
```

### 验证修复

执行以下查询，应该返回空结果（没有唯一约束）：

```sql
SELECT 
  constraint_name,
  constraint_type
FROM information_schema.table_constraints 
WHERE table_schema = 'public' 
AND table_name = 'ratings' 
AND constraint_type = 'UNIQUE';
```

## 修复后的功能

- ✅ 同一用户可以对同一景点提交多条评论
- ✅ 每个用户对每个景点只有一个有效评分（可更新）
- ✅ 平均评分计算只使用每个用户的最新评分

## 注意事项

- 执行 SQL 脚本后，现有数据不会丢失
- 平均评分会重新计算，只使用每个用户的最新评分
- 如果还有其他唯一约束，请查看 `docs/fix-comments-multiple.sql` 获取完整修复方案



