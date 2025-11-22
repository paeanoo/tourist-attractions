-- 用户收藏和对比功能相关的 SQL 语句
-- 适用于已有其他表结构的数据库
-- 在 Supabase SQL Editor 中执行

-- ============================================================================
-- 1. 用户收藏表 (User Favorites)
-- ============================================================================

-- 创建用户收藏表
create table if not exists public.user_favorites (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  landmark_id bigint not null references public.landmarks(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, landmark_id)
);

comment on table public.user_favorites is 'User favorite landmarks.';
comment on column public.user_favorites.user_id is 'User ID from auth.users.';
comment on column public.user_favorites.landmark_id is 'Landmark ID being favorited.';

-- 创建索引以提高查询性能
create index if not exists idx_user_favorites_user_id on public.user_favorites(user_id);
create index if not exists idx_user_favorites_landmark_id on public.user_favorites(landmark_id);

-- 启用行级安全策略 (RLS)
alter table public.user_favorites enable row level security;

-- 允许用户查看自己的收藏
drop policy if exists "Users can view own favorites" on public.user_favorites;
create policy "Users can view own favorites"
on public.user_favorites
for select
using (auth.uid() = user_id);

-- 允许用户添加自己的收藏
drop policy if exists "Users can insert own favorites" on public.user_favorites;
create policy "Users can insert own favorites"
on public.user_favorites
for insert
with check (auth.uid() = user_id);

-- 允许用户删除自己的收藏
drop policy if exists "Users can delete own favorites" on public.user_favorites;
create policy "Users can delete own favorites"
on public.user_favorites
for delete
using (auth.uid() = user_id);

-- ============================================================================
-- 2. 用户对比表 (User Compare List)
-- ============================================================================

-- 创建用户对比表
create table if not exists public.user_compare (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  landmark_id bigint not null references public.landmarks(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, landmark_id)
);

comment on table public.user_compare is 'User compare list landmarks (max 5 per user).';
comment on column public.user_compare.user_id is 'User ID from auth.users.';
comment on column public.user_compare.landmark_id is 'Landmark ID in compare list.';

-- 创建索引以提高查询性能
create index if not exists idx_user_compare_user_id on public.user_compare(user_id);
create index if not exists idx_user_compare_landmark_id on public.user_compare(landmark_id);

-- 启用行级安全策略 (RLS)
alter table public.user_compare enable row level security;

-- 允许用户查看自己的对比列表
drop policy if exists "Users can view own compare list" on public.user_compare;
create policy "Users can view own compare list"
on public.user_compare
for select
using (auth.uid() = user_id);

-- 允许用户添加自己的对比项
drop policy if exists "Users can insert own compare items" on public.user_compare;
create policy "Users can insert own compare items"
on public.user_compare
for insert
with check (auth.uid() = user_id);

-- 允许用户删除自己的对比项
drop policy if exists "Users can delete own compare items" on public.user_compare;
create policy "Users can delete own compare items"
on public.user_compare
for delete
using (auth.uid() = user_id);

-- ============================================================================
-- 3. 辅助函数：检查用户对比列表是否已满（最多5个）
-- ============================================================================

-- 创建函数检查对比列表是否已满
create or replace function public.check_compare_limit()
returns trigger as $$
declare
  current_count integer;
begin
  -- 检查当前用户的对比项数量
  select count(*) into current_count
  from public.user_compare
  where user_id = new.user_id;
  
  -- 如果已经达到5个，阻止插入
  if current_count >= 5 then
    raise exception '对比列表已满（最多5个），请先移除其他景点后再添加。';
  end if;
  
  return new;
end;
$$ language plpgsql;

-- 创建触发器
drop trigger if exists trg_check_compare_limit on public.user_compare;
create trigger trg_check_compare_limit
before insert on public.user_compare
for each row
execute function public.check_compare_limit();

