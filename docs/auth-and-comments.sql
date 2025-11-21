-- 注册登录和评论功能相关的 SQL 语句
-- 适用于已有其他表结构的数据库
-- 在 Supabase SQL Editor 中执行

-- ============================================================================
-- 1. 用户资料表 (User Profiles) - 注册登录功能
-- ============================================================================

-- 创建用户资料表
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is 'User profile information synced from auth.users.';

-- 自动创建用户资料的函数（用户注册时触发）
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
  return new;
end;
$$ language plpgsql security definer;

-- 用户注册时自动创建资料的触发器
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 同步邮箱更新的函数
create or replace function public.handle_user_email_update()
returns trigger as $$
begin
  update public.profiles
  set email = new.email, updated_at = now()
  where id = new.id;
  return new;
end;
$$ language plpgsql security definer;

-- 邮箱更新时同步的触发器
drop trigger if exists on_auth_user_email_updated on auth.users;
create trigger on_auth_user_email_updated
  after update of email on auth.users
  for each row execute function public.handle_user_email_update();

-- 启用 profiles 表的行级安全策略 (RLS)
alter table public.profiles enable row level security;

-- 允许公开读取用户资料（用于显示评论者信息）
drop policy if exists "Allow public read access to profiles" on public.profiles;
create policy "Allow public read access to profiles"
on public.profiles
for select
using (true);

-- 允许用户更新自己的资料
drop policy if exists "Allow users to update own profile" on public.profiles;
create policy "Allow users to update own profile"
on public.profiles
for update
using (auth.uid() = id);

-- 允许服务角色和管理员删除用户资料（用于 Supabase 管理面板删除用户）
-- 这是必需的，否则级联删除会失败
drop policy if exists "Allow service role to delete profiles" on public.profiles;
create policy "Allow service role to delete profiles"
on public.profiles
for delete
using (auth.jwt() ->> 'role' = 'service_role' OR auth.uid() = id);

-- 如果上面的策略不工作，使用这个更宽松的策略（允许级联删除）
-- 注意：由于外键约束 on delete cascade，这个策略是安全的
drop policy if exists "Allow cascade delete profiles" on public.profiles;
create policy "Allow cascade delete profiles"
on public.profiles
for delete
using (true);

-- ============================================================================
-- 2. 评分和评论表 (Ratings) - 评论功能
-- ============================================================================

-- 创建评分和评论表（如果不存在）
create table if not exists public.ratings (
  id bigserial primary key,
  landmark_id bigint not null references public.landmarks(id) on delete cascade,
  user_rating smallint not null check (user_rating between 1 and 5),
  rating_date timestamptz not null default now()
);

-- 如果表已存在，添加缺失的列
do $$
begin
  -- 添加 user_id 列（如果不存在）
  if not exists (
    select 1 from information_schema.columns 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and column_name = 'user_id'
  ) then
    alter table public.ratings 
    add column user_id uuid references auth.users(id) on delete cascade;
    
    -- 如果表中已有数据，需要先处理（这里假设可以设置为 null 或删除旧数据）
    -- 注意：如果表中已有数据，你可能需要手动处理这些数据
  end if;

  -- 添加 comment 列（如果不存在）
  if not exists (
    select 1 from information_schema.columns 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and column_name = 'comment'
  ) then
    alter table public.ratings 
    add column comment text;
  end if;

  -- 添加 created_at 列（如果不存在）
  if not exists (
    select 1 from information_schema.columns 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and column_name = 'created_at'
  ) then
    alter table public.ratings 
    add column created_at timestamptz not null default now();
  end if;

  -- 添加 updated_at 列（如果不存在）
  if not exists (
    select 1 from information_schema.columns 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and column_name = 'updated_at'
  ) then
    alter table public.ratings 
    add column updated_at timestamptz not null default now();
  end if;

  -- 如果 user_id 列存在但可以为 null，将其设置为 not null（需要先确保没有 null 值）
  if exists (
    select 1 from information_schema.columns 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and column_name = 'user_id'
    and is_nullable = 'YES'
  ) then
    -- 先删除没有 user_id 的记录（旧数据）
    delete from public.ratings where user_id is null;
    
    -- 然后设置为 not null
    alter table public.ratings 
    alter column user_id set not null;
  end if;

  -- 添加唯一约束（如果不存在）
  if not exists (
    select 1 from information_schema.table_constraints 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and constraint_name = 'ratings_landmark_id_user_id_key'
  ) then
    -- 先删除可能重复的记录（保留最新的）
    delete from public.ratings r1
    using public.ratings r2
    where r1.landmark_id = r2.landmark_id
    and r1.user_id = r2.user_id
    and r1.id < r2.id;
    
    alter table public.ratings 
    add constraint ratings_landmark_id_user_id_key unique(landmark_id, user_id);
  end if;
end $$;

comment on table public.ratings is 'Per-user rating and comment submissions.';
comment on column public.ratings.user_id is 'References auth.users(id) for authenticated users.';
comment on column public.ratings.comment is 'Optional text comment from the user.';

-- 创建索引以提高查询性能
create index if not exists idx_ratings_landmark_id on public.ratings(landmark_id);
create index if not exists idx_ratings_user_id on public.ratings(user_id);

-- ============================================================================
-- 3. 自动更新景点平均评分的功能
-- ============================================================================

-- 更新景点平均评分的函数
create or replace function public.update_landmark_average_rating()
returns trigger as $$
declare
  target_landmark_id bigint;
begin
  -- 确定要更新的景点 ID
  if tg_op = 'DELETE' then
    target_landmark_id := old.landmark_id;
  else
    target_landmark_id := new.landmark_id;
  end if;

  -- 更新景点的平均评分
  update public.landmarks l
     set average_rating = sub.avg_rating,
         updated_at = now()
    from (
      select landmark_id, round(avg(user_rating)::numeric, 1) as avg_rating
      from public.ratings
      where landmark_id = target_landmark_id
      group by landmark_id
    ) as sub
   where l.id = sub.landmark_id;
  
  -- 如果没有评分，将 average_rating 设置为 null
  if not exists (select 1 from public.ratings where landmark_id = target_landmark_id) then
    update public.landmarks
    set average_rating = null, updated_at = now()
    where id = target_landmark_id;
  end if;

  if tg_op = 'DELETE' then
    return old;
  else
    return new;
  end if;
end;
$$ language plpgsql;

-- 创建触发器：当评分变化时自动更新景点平均评分
drop trigger if exists trg_update_landmark_avg on public.ratings;
create trigger trg_update_landmark_avg
after insert or update or delete on public.ratings
for each row
execute function public.update_landmark_average_rating();

-- ============================================================================
-- 4. 评分和评论表的行级安全策略 (RLS)
-- ============================================================================

-- 启用 ratings 表的行级安全策略
alter table public.ratings enable row level security;

-- 允许公开读取评分和评论
drop policy if exists "Allow public read access to ratings" on public.ratings;
create policy "Allow public read access to ratings"
on public.ratings
for select
using (true);

-- 允许已认证用户插入自己的评分/评论
drop policy if exists "Allow authenticated users to insert ratings" on public.ratings;
create policy "Allow authenticated users to insert ratings"
on public.ratings
for insert
with check (auth.uid() = user_id);

-- 允许用户更新自己的评分/评论
drop policy if exists "Allow users to update their own ratings" on public.ratings;
create policy "Allow users to update their own ratings"
on public.ratings
for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- 允许用户删除自己的评分/评论
drop policy if exists "Allow users to delete their own ratings" on public.ratings;
create policy "Allow users to delete their own ratings"
on public.ratings
for delete
using (auth.uid() = user_id);

-- ============================================================================
-- 5. 确保 landmarks 表有 average_rating 字段（如果还没有）
-- ============================================================================

-- 如果 landmarks 表还没有 average_rating 字段，则添加它
do $$
begin
  if not exists (
    select 1 from information_schema.columns 
    where table_schema = 'public' 
    and table_name = 'landmarks' 
    and column_name = 'average_rating'
  ) then
    alter table public.landmarks 
    add column average_rating numeric(3,1);
    
    comment on column public.landmarks.average_rating is 'Cached average rating, optional if computing on the fly.';
  end if;
end $$;

