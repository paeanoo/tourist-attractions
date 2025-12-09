# 失效图片检查报告

**检查时间**: 2025-12-09  
**总图片数**: 55  
**有效图片**: 47  
**失效图片**: 8

---

## 失效图片列表

### 1. home-content.sql - 首页英雄图片
**URL**: `https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1600&q=80`  
**状态**: TIMEOUT (请求超时)  
**位置**: `home_hero` 表

---

### 2. home-content.sql - 旅行集合图片
**景点**: 山海云开 (黄山 · 安徽)  
**URL**: `https://www.peopo.org/files/public/styles/wide/public/images/22577/%E6%9A%AE%E8%89%B2.jpg.webp?itok=_vuPYqzr`  
**状态**: TIMEOUT (请求超时)  
**位置**: `home_travel_collections` 表

---

### 3. landmarks-cn-data.sql - 天坛公园
**景点**: 天坛公园 (北京市东城区天坛路甲1号)  
**URL**: `https://www.pexels.com/photo/lost-temple-china-1423579/`  
**状态**: 403 (禁止访问)  
**说明**: Pexels网站返回403，可能需要登录或已删除

---

### 4. landmarks-cn-data.sql - 承德避暑山庄
**景点**: 承德避暑山庄 (河北省承德市双桥区)  
**URL**: `https://i.ytimg.com/vi/tXJlxhnwE8o/hq720.jpg?rs=AOn4CLCz2zD_83UYPA5j17aVq3uVnE5mHQ&sqp=-oaymwEhCK4FEIIDSFryq4qpAxMIARUAAAAAGAElAADIQj0AgKJD`  
**状态**: TIMEOUT (请求超时)  
**说明**: YouTube缩略图链接可能已失效

---

### 5. landmarks-cn-data.sql - 云冈石窟
**景点**: 云冈石窟 (山西省大同市云冈区武周山南麓)  
**URL**: `https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/61292-Yungang-Grottoes_%2828498548881%29.jpg/330px-61292-Yungang-Grottoes_%2828498548881%29.jpg`  
**状态**: TIMEOUT (请求超时)  
**说明**: 维基百科图片链接，可能是网络问题或链接已变更

---

### 6. landmarks-cn-data.sql - 大梅沙海滨公园
**景点**: 大梅沙海滨公园 (广东省深圳市盐田区大梅沙)  
**URL**: `https://cdn.hk01.com/di/media/images/dw/20250710/1020038943267098624675301.jpeg/dfB98n8yVlKWFnToStfpNAUBvOB53dsJ3gdUJN4HVCQ?v=w1280r16_9`  
**状态**: TIMEOUT (请求超时)  
**说明**: 香港01网站图片链接

---

### 7. landmarks-cn-data.sql - 少林寺
**景点**: 少林寺 (河南省登封市嵩山南麓)  
**URL**: `https://upload.wikimedia.org/wikipedia/commons/0/09/Shaolinsi.JPG`  
**状态**: TIMEOUT (请求超时)  
**说明**: 维基百科图片链接

---

### 8. landmarks-cn-data.sql - 莫高窟
**景点**: 莫高窟 (甘肃省敦煌市鸣沙山东麓)  
**URL**: `https://i.epochtimes.com/assets/uploads/2020/11/Mogao-Caves-No390-Sculpture-600x400.jpg`  
**状态**: ERROR (连接重置)  
**说明**: 大纪元网站图片链接，连接被重置

---

## 建议处理方案

1. **TIMEOUT 错误**: 可能是网络问题或服务器响应慢，建议：
   - 重新检查这些链接（某些可能是临时网络问题）
   - 考虑使用备用图片源
   - 将图片下载到本地或使用CDN

2. **403 错误 (Pexels)**: 
   - 该链接指向Pexels的页面而非直接图片链接
   - 需要替换为有效的图片URL或使用其他图片源

3. **连接重置错误**: 
   - 大纪元网站可能对某些地区有访问限制
   - 建议替换为其他图片源

4. **通用建议**:
   - 考虑将所有外部图片迁移到本地存储或CDN
   - 定期检查图片链接的有效性
   - 为每个景点准备备用图片URL

---

## 检查脚本

检查脚本位于: `scripts/check-image-urls.js`

运行方式:
```bash
node scripts/check-image-urls.js
```

详细报告 (JSON格式): `docs/broken-image-urls-report.json`

---

## ✅ 已找到替代链接

经过验证，已为7个失效图片找到可用的替代链接：

1. ✅ **首页英雄图片** - 已找到可用替代
2. ✅ **山海云开 (黄山)** - 已找到可用替代
3. ✅ **天坛公园** - 已找到可用替代
4. ⚠️ **承德避暑山庄** - 需要手动查找更合适的图片
5. ✅ **云冈石窟** - 已找到可用替代
6. ✅ **大梅沙海滨公园** - 已找到可用替代
7. ✅ **少林寺** - 已找到可用替代
8. ✅ **莫高窟** - 已找到可用替代

### 快速修复

执行以下SQL文件即可自动修复所有可用替代链接的图片：

```sql
-- 文件位置: docs/fix-broken-images-verified.sql
```

或者直接运行验证脚本查看推荐的SQL语句：

```bash
node scripts/verify-replacement-links.js
```

### 替代链接详情

所有替代链接的详细信息请参考: `docs/image-replacement-links.md`

