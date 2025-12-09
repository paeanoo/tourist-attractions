-- 修复失效图片链接的SQL更新脚本
-- 执行此脚本前，请先验证链接是否可访问

-- ============================================
-- 1. 修复首页英雄图片 (home-content.sql)
-- ============================================
UPDATE public.home_hero
SET image_url = 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1600&q=80'
WHERE image_url = 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1600&q=80';

-- 如果上面的链接仍然不可用，可以使用以下备用链接：
-- 'https://images.unsplash.com/photo-1464822759844-d150ad6d0e9c?auto=format&fit=crop&w=1600&q=80'
-- 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1600&q=80'

-- ============================================
-- 2. 修复旅行集合 - 山海云开 (黄山)
-- ============================================
UPDATE public.home_travel_collections
SET image_url = 'https://images.unsplash.com/photo-1508804185872-d7badad00f7d?auto=format&fit=crop&w=1200&q=80'
WHERE title = '山海云开' 
  AND image_url = 'https://www.peopo.org/files/public/styles/wide/public/images/22577/%E6%9A%AE%E8%89%B2.jpg.webp?itok=_vuPYqzr';

-- 备用链接：
-- 'https://images.unsplash.com/photo-1511497584788-876760111969?auto=format&fit=crop&w=1200&q=80'
-- 'https://images.pexels.com/photos/417074/pexels-photo-417074.jpeg?auto=compress&cs=tinysrgb&w=1200'

-- ============================================
-- 3. 修复天坛公园 (landmarks表)
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
WHERE name = '天坛公园'
  AND image_url = 'https://www.pexels.com/photo/lost-temple-china-1423579/';

-- 备用链接：
-- 'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80'
-- 'https://images.pexels.com/photos/2506923/pexels-photo-2506923.jpeg?auto=compress&cs=tinysrgb&w=1200'

-- ============================================
-- 4. 修复承德避暑山庄
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
WHERE name = '承德避暑山庄'
  AND image_url LIKE '%i.ytimg.com%';

-- 备用链接：
-- 'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80'

-- ============================================
-- 5. 修复云冈石窟
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/Yungang_Grottoes_%2828498548881%29.jpg/800px-Yungang_Grottoes_%2828498548881%29.jpg'
WHERE name = '云冈石窟'
  AND image_url LIKE '%wikimedia.org%';

-- 如果维基百科链接仍然不可用，可以使用：
-- 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'

-- ============================================
-- 6. 修复大梅沙海滨公园
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80'
WHERE name = '大梅沙海滨公园'
  AND image_url LIKE '%hk01.com%';

-- 备用链接：
-- 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80'
-- 'https://images.pexels.com/photos/417074/pexels-photo-417074.jpeg?auto=compress&cs=tinysrgb&w=1200'

-- ============================================
-- 7. 修复少林寺
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/09/Shaolinsi.JPG/800px-Shaolinsi.JPG'
WHERE name = '少林寺'
  AND image_url LIKE '%wikimedia.org%';

-- 如果维基百科链接仍然不可用，可以使用：
-- 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'

-- ============================================
-- 8. 修复莫高窟
-- ============================================
UPDATE public.landmarks
SET image_url = 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
WHERE name = '莫高窟'
  AND image_url LIKE '%epochtimes.com%';

-- 备用链接：
-- 'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80'
-- 'https://images.pexels.com/photos/2506923/pexels-photo-2506923.jpeg?auto=compress&cs=tinysrgb&w=1200'

-- ============================================
-- 验证更新结果
-- ============================================
-- 执行以下查询来验证更新是否成功：

-- SELECT name, image_url FROM public.landmarks 
-- WHERE name IN ('天坛公园', '承德避暑山庄', '云冈石窟', '大梅沙海滨公园', '少林寺', '莫高窟');

-- SELECT title, image_url FROM public.home_travel_collections WHERE title = '山海云开';
-- SELECT image_url FROM public.home_hero;

