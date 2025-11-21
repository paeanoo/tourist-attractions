-- 为 profiles 表添加 username 字段
-- 在 Supabase SQL Editor 中执行此脚本

-- ============================================================================
-- 1. 添加 username 列到 profiles 表
-- ============================================================================

do $$
begin
  -- 添加 username 列（如果不存在）
  if not exists (
    select 1 from information_schema.columns 
    where table_schema = 'public' 
    and table_name = 'profiles' 
    and column_name = 'username'
  ) then
    alter table public.profiles 
    add column username text;
    
    raise notice '已添加 username 列';
  else
    raise notice 'username 列已存在';
  end if;
end $$;

-- ============================================================================
-- 2. 从 auth.users 同步现有的用户名到 profiles
-- ============================================================================

-- 更新现有用户的 username（从 user_metadata.name 或从 email 提取）
update public.profiles p
set username = coalesce(
  (select (raw_user_meta_data->>'name')::text from auth.users where id = p.id),
  split_part(p.email, '@', 1)
)
where username is null;

-- ============================================================================
-- 3. 更新触发器函数以同步用户名
-- ============================================================================

-- 更新自动创建用户资料的函数
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, username)
  values (
    new.id, 
    new.email,
    coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1))
  );
  return new;
end;
$$ language plpgsql security definer;

-- 更新邮箱更新函数以同步用户名
create or replace function public.handle_user_email_update()
returns trigger as $$
begin
  update public.profiles
  set 
    email = new.email, 
    username = coalesce(
      new.raw_user_meta_data->>'name',
      split_part(new.email, '@', 1),
      username  -- 如果都没有，保持原有 username
    ),
    updated_at = now()
  where id = new.id;
  return new;
end;
$$ language plpgsql security definer;

-- 创建新函数：同步 user_metadata 中的 name 到 profiles.username
create or replace function public.handle_user_metadata_update()
returns trigger as $$
begin
  -- 如果 user_metadata.name 发生变化，更新 profiles.username
  if (new.raw_user_meta_data->>'name') is distinct from (old.raw_user_meta_data->>'name') then
    update public.profiles
    set 
      username = coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
      updated_at = now()
    where id = new.id;
  end if;
  return new;
end;
$$ language plpgsql security definer;

-- 创建触发器：当 user_metadata 更新时同步 username
drop trigger if exists on_auth_user_metadata_updated on auth.users;
create trigger on_auth_user_metadata_updated
  after update of raw_user_meta_data on auth.users
  for each row execute function public.handle_user_metadata_update();

-- ============================================================================
-- 4. 验证
-- ============================================================================

-- 查看 profiles 表结构
select 
  column_name, 
  data_type, 
  is_nullable,
  column_default
from information_schema.columns
where table_schema = 'public' 
and table_name = 'profiles'
order by ordinal_position;

-- 查看一些示例数据
select id, email, username, created_at 
from public.profiles 
limit 10;

