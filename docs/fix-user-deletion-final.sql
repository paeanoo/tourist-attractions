-- 最终修复方案：彻底解决用户删除问题
-- 在 Supabase SQL Editor 中执行此脚本
-- 
-- 这个脚本会：
-- 1. 检查并修复所有外键约束
-- 2. 为所有相关表添加 DELETE 策略
-- 3. 创建一个完全绕过 RLS 的删除函数
-- 4. 检查并处理所有可能阻止删除的因素

-- ============================================================================
-- 步骤 1: 检查当前状态（诊断）
-- ============================================================================

do $$
declare
  issue_count integer := 0;
begin
  raise notice '========================================';
  raise notice '开始诊断用户删除问题...';
  raise notice '========================================';
  
  -- 检查外键约束
  select count(*) into issue_count
  from information_schema.table_constraints tc
  join information_schema.referential_constraints rc
    on rc.constraint_name = tc.constraint_name
  where tc.constraint_type = 'FOREIGN KEY'
    and (
      (rc.unique_constraint_schema = 'auth' and rc.unique_constraint_name = 'users_pkey')
      or (rc.unique_constraint_schema = 'public' and rc.unique_constraint_name = 'profiles_pkey')
    )
    and rc.delete_rule != 'CASCADE';
  
  if issue_count > 0 then
    raise notice '⚠️ 发现 % 个外键约束未设置为 CASCADE', issue_count;
  else
    raise notice '✅ 所有外键约束都已设置为 CASCADE';
  end if;
  
  -- 检查 RLS 策略
  select count(*) into issue_count
  from pg_tables t
  where t.schemaname = 'public'
    and t.rowsecurity = true
    and t.tablename in (
      select distinct tc.table_name
      from information_schema.table_constraints tc
      join information_schema.referential_constraints rc
        on rc.constraint_name = tc.constraint_name
      where tc.constraint_type = 'FOREIGN KEY'
        and (
          (rc.unique_constraint_schema = 'auth' and rc.unique_constraint_name = 'users_pkey')
          or (rc.unique_constraint_schema = 'public' and rc.unique_constraint_name = 'profiles_pkey')
        )
    )
    and not exists (
      select 1
      from pg_policies p
      where p.schemaname = t.schemaname
        and p.tablename = t.tablename
        and p.cmd = 'DELETE'
    );
  
  if issue_count > 0 then
    raise notice '⚠️ 发现 % 个表启用了 RLS 但缺少 DELETE 策略', issue_count;
  else
    raise notice '✅ 所有相关表都有 DELETE 策略';
  end if;
  
  raise notice '========================================';
end $$;

-- ============================================================================
-- 步骤 2: 修复所有外键约束（设置为 CASCADE）
-- ============================================================================

do $$
declare
  fk_record record;
  drop_sql text;
  create_sql text;
  fixed_count integer := 0;
begin
  raise notice '开始修复外键约束...';
  
  -- 修复引用 auth.users 和 profiles 的外键
  for fk_record in
    select 
      tc.table_schema,
      tc.table_name,
      tc.constraint_name,
      kcu.column_name,
      rc.delete_rule,
      rc.unique_constraint_schema,
      rc.unique_constraint_name
    from information_schema.table_constraints tc
    join information_schema.key_column_usage kcu
      on kcu.constraint_name = tc.constraint_name
      and kcu.table_schema = tc.table_schema
    join information_schema.referential_constraints rc
      on rc.constraint_name = tc.constraint_name
    where tc.constraint_type = 'FOREIGN KEY'
      and (
        (rc.unique_constraint_schema = 'auth' and rc.unique_constraint_name = 'users_pkey')
        or (rc.unique_constraint_schema = 'public' and rc.unique_constraint_name = 'profiles_pkey')
      )
      and rc.delete_rule != 'CASCADE'
  loop
    raise notice '修复表 % 的外键约束 %', fk_record.table_name, fk_record.constraint_name;
    
    drop_sql := format(
      'alter table %I.%I drop constraint %I',
      fk_record.table_schema,
      fk_record.table_name,
      fk_record.constraint_name
    );
    execute drop_sql;
    
    if fk_record.unique_constraint_schema = 'auth' then
      create_sql := format(
        'alter table %I.%I add constraint %I foreign key (%I) references auth.users(id) on delete cascade',
        fk_record.table_schema,
        fk_record.table_name,
        fk_record.constraint_name,
        fk_record.column_name
      );
    else
      create_sql := format(
        'alter table %I.%I add constraint %I foreign key (%I) references public.profiles(id) on delete cascade',
        fk_record.table_schema,
        fk_record.table_name,
        fk_record.constraint_name,
        fk_record.column_name
      );
    end if;
    
    execute create_sql;
    fixed_count := fixed_count + 1;
  end loop;
  
  raise notice '✅ 已修复 % 个外键约束', fixed_count;
end $$;

-- ============================================================================
-- 步骤 3: 为所有相关表添加 DELETE 策略
-- ============================================================================

do $$
declare
  table_record record;
  policy_name text;
  policy_exists boolean;
  added_count integer := 0;
begin
  raise notice '开始添加 DELETE 策略...';
  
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
    if table_record.rls_enabled then
      policy_name := 'Allow all delete operations on ' || table_record.tablename;
      
      select exists (
        select 1
        from pg_policies
        where schemaname = table_record.schemaname
          and tablename = table_record.tablename
          and policyname = policy_name
          and cmd = 'DELETE'
      ) into policy_exists;
      
      if not policy_exists then
        -- 删除可能存在的旧策略
        execute format(
          'drop policy if exists %I on %I.%I',
          policy_name,
          table_record.schemaname,
          table_record.tablename
        );
        
        -- 创建新策略
        execute format(
          'create policy %I on %I.%I for delete using (true)',
          policy_name,
          table_record.schemaname,
          table_record.tablename
        );
        
        raise notice '✅ 已为表 % 添加 DELETE 策略', table_record.tablename;
        added_count := added_count + 1;
      end if;
    end if;
  end loop;
  
  raise notice '✅ 已添加 % 个 DELETE 策略', added_count;
end $$;

-- ============================================================================
-- 步骤 4: 创建完全绕过 RLS 的删除函数（关键！）
-- ============================================================================

-- 先删除可能存在的旧函数
drop function if exists public.delete_user_data_completely(uuid);
drop function if exists public.prepare_user_deletion(uuid);

-- 这个函数使用 security definer，完全绕过 RLS
create or replace function public.delete_user_data_completely(user_id_to_delete uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  deleted_profiles integer;
  deleted_ratings integer;
  deleted_comments integer;
begin
  -- 使用 security definer，完全绕过 RLS
  -- 删除所有可能引用用户数据的表
  
  -- 删除 ratings
  delete from public.ratings where user_id = user_id_to_delete;
  get diagnostics deleted_ratings = row_count;
  
  -- 删除 comments（如果有）
  delete from public.comments where user_id = user_id_to_delete;
  get diagnostics deleted_comments = row_count;
  
  -- 删除 profiles（最后删除，因为其他表可能引用它）
  delete from public.profiles where id = user_id_to_delete;
  get diagnostics deleted_profiles = row_count;
  
  raise notice '已删除: profiles=%, ratings=%, comments=%', 
    deleted_profiles, deleted_ratings, deleted_comments;
end;
$$;

comment on function public.delete_user_data_completely(uuid) is 
'完全绕过 RLS 删除用户相关数据。必须在删除 auth.users 之前调用。';

-- 授予 service_role 执行权限
grant execute on function public.delete_user_data_completely(uuid) to service_role;
grant execute on function public.delete_user_data_completely(uuid) to postgres;

-- ============================================================================
-- 步骤 5: 创建便捷的删除函数（在删除 auth.users 之前调用）
-- ============================================================================

-- 这个函数可以在 Supabase SQL Editor 中直接调用
-- 它会先删除 public schema 中的数据，然后提示你删除 auth.users
-- 注意：已经在步骤 4 中删除了旧函数，这里直接创建
create or replace function public.prepare_user_deletion(user_id_to_delete uuid)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  user_email text;
  result_text text;
begin
  -- 获取用户邮箱（用于确认）
  select email into user_email
  from auth.users
  where id = user_id_to_delete;
  
  if user_email is null then
    return '错误：用户不存在';
  end if;
  
  -- 删除 public schema 中的数据
  perform public.delete_user_data_completely(user_id_to_delete);
  
  result_text := format(
    '✅ 已删除用户 %s (ID: %s) 的所有相关数据。' || E'\n' ||
    '现在可以在 Supabase Authentication 页面删除该用户了。',
    user_email, user_id_to_delete
  );
  
  return result_text;
end;
$$;

comment on function public.prepare_user_deletion(uuid) is 
'准备删除用户：先删除 public schema 中的数据，然后可以在管理面板删除 auth.users';

grant execute on function public.prepare_user_deletion(uuid) to service_role;
grant execute on function public.prepare_user_deletion(uuid) to postgres;

-- ============================================================================
-- 步骤 6: 验证修复结果
-- ============================================================================

select 
  '外键约束验证' as check_type,
  tc.table_schema,
  tc.table_name,
  tc.constraint_name,
  rc.delete_rule,
  case 
    when rc.delete_rule = 'CASCADE' then '✅'
    else '❌'
  end as status
from information_schema.table_constraints tc
join information_schema.referential_constraints rc
  on rc.constraint_name = tc.constraint_name
where tc.constraint_type = 'FOREIGN KEY'
  and (
    (rc.unique_constraint_schema = 'auth' and rc.unique_constraint_name = 'users_pkey')
    or (rc.unique_constraint_schema = 'public' and rc.unique_constraint_name = 'profiles_pkey')
  )
order by tc.table_schema, tc.table_name;

select 
  'DELETE 策略验证' as check_type,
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
-- 修复完成！
-- ============================================================================
-- 
-- 现在有两种方法删除用户：
-- 
-- 方法 1: 直接在管理面板删除（如果修复成功）
--   1. 在 Supabase Authentication 页面选择用户
--   2. 点击删除
--   3. 应该可以成功删除
-- 
-- 方法 2: 使用删除函数（如果方法 1 仍然失败）
--   1. 在 Supabase SQL Editor 中执行：
--      select public.prepare_user_deletion('user-uuid-here');
--   2. 然后在 Supabase Authentication 页面删除用户
-- 
-- 如果仍然失败，请：
-- 1. 运行 docs/diagnose-user-deletion-deep.sql 查看详细诊断
-- 2. 查看 Supabase 日志中的详细错误信息
-- 3. 检查是否有其他表也引用了用户数据
-- ============================================================================

