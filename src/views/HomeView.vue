<script setup>
import { onMounted, ref } from 'vue';
import { RouterLink } from 'vue-router';

import LandmarkCard from '../components/LandmarkCard.vue';
import {
  fetchCategories,
  fetchLandmarks,
  fetchRegions,
  fetchHomeHero,
  fetchTravelCollections,
  fetchInspirationGallery,
} from '../services/landmarkApi';

const highlights = ref([]);
const errorMessage = ref('');
const loading = ref(false);
const stats = ref({
  totalLandmarks: 0,
  totalRegions: 0,
  totalCategories: 0,
  averageRating: 0,
});

const heroImage = ref('');
const travelCollections = ref([]);
const inspirationGallery = ref([]);

const loadHomepageData = async () => {
  loading.value = true;
  errorMessage.value = '';
  try {
    const [landmarkData, regionData, categoryData, heroData, collectionsData, galleryData] =
      await Promise.all([
        fetchLandmarks(),
        fetchRegions(),
        fetchCategories(),
        fetchHomeHero(),
        fetchTravelCollections(),
        fetchInspirationGallery(),
      ]);

    highlights.value = landmarkData.slice(0, 3);
    stats.value = {
      totalLandmarks: landmarkData.length,
      totalRegions: regionData.length,
      totalCategories: categoryData.length,
      averageRating:
        landmarkData.length > 0
          ? Number(
              (
                landmarkData.reduce(
                  (sum, item) => sum + (item.computed_average_rating ?? item.average_rating ?? 0),
                  0
                ) / landmarkData.length
              ).toFixed(1)
            )
          : 0,
    };
    heroImage.value = heroData || '';
    travelCollections.value = collectionsData;
    inspirationGallery.value = galleryData;
  } catch (error) {
    errorMessage.value = error.message ?? '首页数据加载失败，请稍后再试。';
  } finally {
    loading.value = false;
  }
};

onMounted(loadHomepageData);
</script>

<template>
  <section class="home">
    <div class="hero" :style="{ '--hero-image': `url(${heroImage || ''})` }">
      <div class="hero-content">
        <p class="eyebrow">旅迹 · 中国目的地日记</p>
        <h1>灵感上路，让行程回到山川与烟火</h1>
        <p>
          我们收集国内 40+ 目的地的真实评分与旅人体验，将热度、季节与主题重新编排，帮助你迅速找到心动路线。
          一键跳转筛选页或浏览数据洞察，随心决定下一站。
        </p>
        <div class="hero-actions">
          <RouterLink to="/explore" class="btn primary">立即探索</RouterLink>
          <RouterLink to="/insights" class="btn ghost">查看数据洞察</RouterLink>
        </div>
      </div>
      <div class="hero-panel">
        <div class="panel-card">
          <p>精选四十余地</p>
          <h2>{{ stats.totalRegions }}</h2>
          <small>区域灵感</small>
        </div>
        <div class="panel-card">
          <p>实时景点数</p>
          <h2>{{ stats.totalLandmarks }}</h2>
          <small>热门景点</small>
        </div>
        <div class="panel-card">
          <p>旅人推荐分</p>
          <h2>{{ stats.averageRating }}</h2>
          <small>均值参考</small>
        </div>
      </div>
    </div>

    <section class="highlights">
      <header>
        <div>
          <p class="eyebrow">Top Picks</p>
          <h2>今日值得种草的热门景点</h2>
        </div>
        <RouterLink class="link" to="/explore">查看完整榜单 →</RouterLink>
      </header>

      <div v-if="loading" class="loading">亮点数据加载中...</div>
      <div v-else-if="errorMessage" class="error">{{ errorMessage }}</div>
      <div v-else class="grid">
        <LandmarkCard v-for="landmark in highlights" :key="landmark.id" :landmark="landmark" />
      </div>
    </section>

    <section class="features">
      <article>
        <h3>旅程组合建议</h3>
        <p>按地区、主题与季节组合筛选，筛选页提供实时评分排序，帮你打包一个可落地的行程。</p>
        <RouterLink to="/explore">跳转至筛选页 →</RouterLink>
      </article>
      <article>
        <h3>区域洞察</h3>
        <p>各地区单独成页，直观对比景点密度与评分走势，配合线路规划或城市串联。</p>
        <RouterLink :to="{ name: 'region', params: { regionId: 1 } }">挑选地区 →</RouterLink>
      </article>
      <article>
        <h3>评分互动</h3>
        <p>在详情页提交评分或旅程体验，榜单会即时刷新，灵感来自每一位旅行者。</p>
        <RouterLink to="/insights">了解评分机制 →</RouterLink>
      </article>
    </section>

    <section class="collections">
      <header>
        <p class="eyebrow">旅行搭配指南</p>
        <h2>3 条人气路线 · 直接照抄也不踩雷</h2>
        <p class="hint">每条路线都附上实时评分入口，可在探索页进一步细化。</p>
      </header>
      <div class="collection-grid">
        <article v-for="collection in travelCollections" :key="collection.title">
          <figure>
            <img :src="collection.image" :alt="collection.title" loading="lazy" />
          </figure>
          <div class="collection-content">
            <div class="collection-meta">
              <span>{{ collection.location }}</span>
            </div>
            <h3>{{ collection.title }}</h3>
            <p>{{ collection.description }}</p>
            <p class="tips">{{ collection.tips }}</p>
          </div>
        </article>
      </div>
    </section>

    <section class="gallery">
      <header>
        <p class="eyebrow">景象卡片</p>
        <h2>把真实场景贴在计划本上</h2>
      </header>
      <div class="gallery-grid">
        <article v-for="spot in inspirationGallery" :key="spot.title">
          <figure>
            <img :src="spot.image" :alt="spot.title" loading="lazy" />
            <figcaption>
              <h4>{{ spot.title }}</h4>
              <p>{{ spot.caption }}</p>
            </figcaption>
          </figure>
        </article>
      </div>
    </section>
  </section>
</template>

<style scoped>
.home {
  display: flex;
  flex-direction: column;
  gap: 2.5rem;
}

.hero {
  border-radius: 2rem;
  padding: clamp(2rem, 4vw, 3rem);
  display: grid;
  grid-template-columns: minmax(0, 1.2fr) minmax(280px, 0.8fr);
  gap: 2rem;
  align-items: stretch;
  color: #fff;
  background-image: linear-gradient(120deg, rgba(4, 24, 39, 0.75), rgba(4, 24, 39, 0.35)), var(--hero-image);
  background-size: cover;
  background-position: center;
  box-shadow: 0 30px 60px rgba(4, 24, 39, 0.45);
}

.hero-content p {
  margin: 0 0 1.25rem;
  line-height: 1.7;
}

.eyebrow {
  text-transform: uppercase;
  letter-spacing: 0.25em;
  font-size: 0.8rem;
  font-weight: 600;
  color: #475569;
}

.hero .eyebrow {
  color: rgba(226, 232, 240, 0.9);
}

h1 {
  font-size: clamp(2.5rem, 5vw, 3.2rem);
  margin: 0 0 1rem;
}

.hero-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 1rem;
}

.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  border-radius: 999px;
  padding: 0.85rem 1.6rem;
  font-weight: 600;
  border: 1px solid transparent;
  transition: transform 0.2s ease, opacity 0.2s ease;
}

.btn.primary {
  background: #38bdf8;
  color: #0f172a;
}

.btn.ghost {
  border-color: rgba(226, 232, 240, 0.4);
  color: #e2e8f0;
}

.btn:hover {
  transform: translateY(-2px);
  opacity: 0.95;
}

.hero-panel {
  display: grid;
  gap: 1rem;
}

.panel-card {
  background: rgba(15, 23, 42, 0.45);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 1.25rem;
  padding: 1.25rem;
  text-align: center;
}

.panel-card h2 {
  margin: 0.35rem 0 0;
  font-size: 2.4rem;
  color: #fff;
}

.panel-card small {
  color: #f1f5f9;
}

.highlights header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
}

.highlights h2 {
  margin: 0.3rem 0 0;
}

.link {
  color: #2563eb;
  font-weight: 600;
}

.features {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 1.5rem;
}

.features article {
  background: #fff;
  border-radius: 1.5rem;
  padding: 1.5rem;
  box-shadow: 0 20px 40px rgba(15, 23, 42, 0.12);
}

.features h3 {
  margin-top: 0;
}

.features a {
  margin-top: 1rem;
  display: inline-flex;
  color: #2563eb;
  font-weight: 600;
}

.collections {
  background: #fff;
  border-radius: 1.75rem;
  padding: 2rem;
  box-shadow: 0 25px 45px rgba(15, 23, 42, 0.1);
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.collections header .hint {
  color: #64748b;
  margin-top: 0.5rem;
}

.collection-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 1.25rem;
}

.collection-grid article {
  background: #fffdfa;
  border-radius: 1.25rem;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  box-shadow: 0 20px 40px rgba(250, 204, 21, 0.15);
}

.collection-grid figure {
  height: 200px;
  margin: 0;
  position: relative;
}

.collection-grid figure img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.collection-grid figure::after {
  content: '';
  position: absolute;
  inset: 0;
  background: linear-gradient(180deg, rgba(255, 255, 255, 0) 0%, rgba(15, 23, 42, 0.15) 100%);
  pointer-events: none;
}

.collection-content {
  padding: 1.25rem;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.collection-meta span {
  font-size: 0.85rem;
  color: #b45309;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.1em;
}

.collection-content h3 {
  margin: 0.25rem 0;
}

.collection-content p {
  margin: 0;
  color: #1f2937;
  line-height: 1.5;
}

.collection-content .tips {
  margin-top: 0.5rem;
  font-size: 0.9rem;
  color: #7c2d12;
  background: rgba(251, 191, 36, 0.25);
  padding: 0.5rem 0.75rem;
  border-radius: 0.75rem;
}

.gallery {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.gallery-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
  gap: 1rem;
}

.gallery-grid figure {
  border-radius: 1.25rem;
  overflow: hidden;
  margin: 0;
  position: relative;
  box-shadow: 0 20px 40px rgba(15, 23, 42, 0.15);
}

.gallery-grid img {
  height: 260px;
}

.gallery-grid figcaption {
  position: absolute;
  inset: auto 0 0 0;
  background: linear-gradient(180deg, transparent, rgba(0, 0, 0, 0.75));
  color: #fff;
  padding: 1rem;
}

.gallery-grid h4 {
  margin: 0;
}

.gallery-grid p {
  margin: 0.25rem 0 0;
  font-size: 0.9rem;
  line-height: 1.4;
}

@media (max-width: 900px) {
  .hero {
    grid-template-columns: 1fr;
  }
}
</style>




