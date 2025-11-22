-- 紧急修复：移除 ratings 表的唯一约束，允许同一用户对同一景点有多条评论
-- 在 Supabase SQL Editor 中执行此脚本

-- ============================================================================
-- 1. 查找并移除所有可能的唯一约束
-- ============================================================================

-- 方法1：直接移除已知的约束名称
do $$
begin
  -- 尝试移除 ratings_landmark_id_user_id_key
  if exists (
    select 1 from information_schema.table_constraints 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and constraint_name = 'ratings_landmark_id_user_id_key'
  ) then
    alter table public.ratings drop constraint ratings_landmark_id_user_id_key;
    raise notice '已移除唯一约束: ratings_landmark_id_user_id_key';
  end if;
  
  -- 尝试移除其他可能的唯一约束名称
  if exists (
    select 1 from information_schema.table_constraints 
    where table_schema = 'public' 
    and table_name = 'ratings' 
    and constraint_type = 'UNIQUE'
    and constraint_name like '%landmark%user%'
  ) then
    -- 动态查找并移除
    declare
      constraint_name_var text;
    begin
      for constraint_name_var in
        select constraint_name 
        from information_schema.table_constraints 
        where table_schema = 'public' 
        and table_name = 'ratings' 
        and constraint_type = 'UNIQUE'
        and constraint_name like '%landmark%user%'
      loop
        execute format('alter table public.ratings drop constraint %I', constraint_name_var);
        raise notice '已移除唯一约束: %', constraint_name_var;
      end loop;
    end;
  end if;
end $$;

-- ============================================================================
-- 2. 验证约束已移除
-- ============================================================================

-- 检查是否还有唯一约束
select 
  constraint_name,
  constraint_type
from information_schema.table_constraints 
where table_schema = 'public' 
and table_name = 'ratings' 
and constraint_type = 'UNIQUE';

-- 如果上面的查询返回空结果，说明唯一约束已成功移除
-- 如果还有结果，请手动执行：alter table public.ratings drop constraint <约束名称>;



