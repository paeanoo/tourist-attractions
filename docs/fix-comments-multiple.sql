-- 修复评论系统：允许同一用户对同一景点有多条评论
-- 在 Supabase SQL Editor 中执行

-- ============================================================================
-- 1. 移除唯一约束，允许同一用户对同一景点有多条评论记录
-- ============================================================================

-- 移除唯一约束（如果存在）
do $$
begin
  if exists (
    select 1 from information_schema.table_constraints 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and constraint_name = 'ratings_landmark_id_user_id_key'
  ) then
    alter table public.ratings 
    drop constraint ratings_landmark_id_user_id_key;
    
    raise notice '已移除唯一约束 ratings_landmark_id_user_id_key';
  else
    raise notice '唯一约束 ratings_landmark_id_user_id_key 不存在，无需移除';
  end if;
end $$;

-- ============================================================================
-- 2. 更新平均评分计算函数：只使用每个用户的最新评分
-- ============================================================================

-- 更新景点平均评分的函数（只使用每个用户的最新评分）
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

  -- 更新景点的平均评分（只使用每个用户的最新评分）
  update public.landmarks l
     set average_rating = sub.avg_rating,
         updated_at = now()
    from (
      -- 只使用每个用户的最新评分（按 created_at 或 rating_date 排序）
      with latest_ratings as (
        select distinct on (user_id)
          landmark_id,
          user_id,
          user_rating
        from public.ratings
        where landmark_id = target_landmark_id
        order by user_id, coalesce(created_at, rating_date) desc
      )
      select landmark_id, round(avg(user_rating)::numeric, 1) as avg_rating
      from latest_ratings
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

-- 重新创建触发器
drop trigger if exists trg_update_landmark_avg on public.ratings;
create trigger trg_update_landmark_avg
after insert or update or delete on public.ratings
for each row
execute function public.update_landmark_average_rating();

-- ============================================================================
-- 3. 创建索引以提高查询性能（评论查询）
-- ============================================================================

-- 为评论查询创建复合索引
create index if not exists idx_ratings_landmark_user_created 
on public.ratings(landmark_id, user_id, created_at desc);

-- 为评分查询创建索引（用于获取每个用户的最新评分）
create index if not exists idx_ratings_landmark_user_rating_date 
on public.ratings(landmark_id, user_id, rating_date desc);

