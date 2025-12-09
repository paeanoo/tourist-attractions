-- 修复失效图片链接的SQL更新脚本（已验证可用）
-- 执行日期: 2025-12-09
-- 验证结果: 8个失效链接中，7个已找到可用替代，1个需要手动处理

-- ============================================
-- 1. 修复首页英雄图片
-- ============================================
UPDATE public.home_hero
SET image_url = 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1600&q=80'
WHERE image_url LIKE '%1441974231531%';

-- ============================================
-- 2. 修复旅行集合 - 山海云开 (黄山)
-- ============================================
UPDATE public.home_travel_collections
SET image_url = 'https://images.unsplash.com/photo-1508804185872-d7badad00f7d?auto=format&fit=crop&w=1200&q=80'
WHERE title = '山海云开';

-- ============================================
-- 3. 修复天坛公园
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
WHERE name = '天坛公园'
  AND image_url LIKE '%pexels.com%';

-- ============================================
-- 4. 修复承德避暑山庄
-- 注意: 原链接和备用链接均超时，需要手动查找替代图片
-- ============================================
-- 暂时使用通用中国古建筑图片，建议后续手动替换为更合适的图片
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80'
WHERE name = '承德避暑山庄'
  AND image_url LIKE '%i.ytimg.com%';

-- ============================================
-- 5. 修复云冈石窟
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
WHERE name = '云冈石窟'
  AND image_url LIKE '%wikimedia.org%';

-- ============================================
-- 6. 修复大梅沙海滨公园
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80'
WHERE name = '大梅沙海滨公园'
  AND image_url LIKE '%hk01.com%';

-- ============================================
-- 7. 修复少林寺
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
WHERE name = '少林寺'
  AND image_url LIKE '%wikimedia.org%';

-- ============================================
-- 8. 修复莫高窟
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80'
WHERE name = '莫高窟'
  AND image_url LIKE '%epochtimes.com%';

-- ============================================
-- 验证更新结果
-- ============================================
-- 执行以下查询来验证更新是否成功：

-- SELECT name, image_url FROM public.landmarks 
-- WHERE name IN ('天坛公园', '承德避暑山庄', '云冈石窟', '大梅沙海滨公园', '少林寺', '莫高窟');

-- SELECT title, image_url FROM public.home_travel_collections WHERE title = '山海云开';
-- SELECT image_url FROM public.home_hero;

