-- ============================================================================
-- 重新启用 RLS（在禁用 RLS 删除用户后）
-- ============================================================================
-- 
-- 使用方法：
-- 1. 在 Supabase SQL Editor 中执行此脚本
-- 2. 这会重新启用 RLS 并添加基本的 DELETE 策略
-- ============================================================================

do $$
declare
  table_record record;
  enabled_count integer := 0;
  policy_name text;
begin
  raise notice '========================================';
  raise notice '开始重新启用 RLS...';
  raise notice '========================================';
  raise notice '';
  
  -- 查找所有相关表
  for table_record in
    select distinct
      t.schemaname,
      t.tablename,
      t.rowsecurity as rls_enabled
    from pg_tables t
    where t.schemaname = 'public'
      and t.tablename in (
        -- 通过外键引用 auth.users 的表
        select distinct tc.table_name
        from information_schema.table_constraints tc
        join information_schema.referential_constraints rc
          on rc.constraint_name = tc.constraint_name
        where tc.constraint_type = 'FOREIGN KEY'
          and (
            (rc.unique_constraint_schema = 'auth' and rc.unique_constraint_name = 'users_pkey')
            or (rc.unique_constraint_schema = 'public' and rc.unique_constraint_name = 'profiles_pkey')
          )
        
        union
        
        -- 通过列名判断可能引用用户的表
        select distinct table_name
        from information_schema.columns
        where table_schema = 'public'
          and (
            column_name ilike '%user_id%'
            or column_name ilike '%user_uuid%'
            or (column_name = 'id' and data_type = 'uuid' and table_name = 'profiles')
          )
      )
  loop
    -- 重新启用 RLS
    execute format(
      'alter table %I.%I enable row level security',
      table_record.schemaname,
      table_record.tablename
    );
    
    raise notice '✅ 已启用表 % 的 RLS', table_record.tablename;
    enabled_count := enabled_count + 1;
    
    -- 添加 DELETE 策略（允许级联删除）
    policy_name := 'Allow all delete operations on ' || table_record.tablename;
    
    -- 删除可能存在的旧策略
    execute format(
      'drop policy if exists %I on %I.%I',
      policy_name,
      table_record.schemaname,
      table_record.tablename
    );
    
    -- 创建新的 DELETE 策略
    execute format(
      'create policy %I on %I.%I for delete using (true)',
      policy_name,
      table_record.schemaname,
      table_record.tablename
    );
    
    raise notice '   ✅ 已为表 % 添加 DELETE 策略', table_record.tablename;
  end loop;
  
  raise notice '';
  raise notice '========================================';
  raise notice '完成！已重新启用 % 个表的 RLS', enabled_count;
  raise notice '========================================';
  raise notice '';
  raise notice '✅ RLS 已重新启用，并添加了 DELETE 策略';
  raise notice '   现在应该可以在管理面板中删除用户了';
  raise notice '';
end $$;

-- ============================================================================
-- 显示当前 RLS 状态（验证）
-- ============================================================================

select 
  'RLS 状态' as info_type,
  schemaname,
  tablename,
  rowsecurity as rls_enabled,
  case 
    when rowsecurity then '✅ 已启用'
    else '⚠️  已禁用'
  end as status
from pg_tables
where schemaname = 'public'
  and tablename in (
    select distinct tc.table_name
    from information_schema.table_constraints tc
    join information_schema.referential_constraints rc
      on rc.constraint_name = tc.constraint_name
    where tc.constraint_type = 'FOREIGN KEY'
      and (
        (rc.unique_constraint_schema = 'auth' and rc.unique_constraint_name = 'users_pkey')
        or (rc.unique_constraint_schema = 'public' and rc.unique_constraint_name = 'profiles_pkey')
      )
    
    union
    
    select distinct table_name
    from information_schema.columns
    where table_schema = 'public'
      and (
        column_name ilike '%user_id%'
        or column_name ilike '%user_uuid%'
        or (column_name = 'id' and data_type = 'uuid' and table_name = 'profiles')
      )
  )
order by tablename;

-- ============================================================================
-- 显示 DELETE 策略
-- ============================================================================

select 
  'DELETE 策略' as info_type,
  schemaname,
  tablename,
  policyname,
  case 
    when qual = 'true' then '✅'
    else '⚠️'
  end as status
from pg_policies 
where schemaname = 'public'
  and cmd = 'DELETE'
order by tablename;

-- ============================================================================
-- 完成
-- ============================================================================
-- 
-- ✅ RLS 已重新启用
-- ✅ DELETE 策略已添加
-- 
-- 现在应该可以在 Supabase 管理面板中删除用户了
-- ============================================================================

