<script setup>
import { computed, onMounted, ref } from 'vue';

import { fetchLandmarks, fetchRegions } from '../services/landmarkApi';

const loading = ref(false);
const errorMessage = ref('');
const landmarks = ref([]);
const regions = ref([]);

const stats = computed(() => {
  if (!landmarks.value.length) {
    return {
      total: 0,
      avg: 0,
      highRated: 0,
      updatedAt: new Date(),
    };
  }

  const average =
    landmarks.value.reduce(
      (sum, item) => sum + (item.computed_average_rating ?? item.average_rating ?? 0),
      0
    ) / landmarks.value.length;

  const highRated = landmarks.value.filter(
    (item) => (item.computed_average_rating ?? item.average_rating ?? 0) >= 4.5
  ).length;

  return {
    total: landmarks.value.length,
    avg: Number(average.toFixed(2)),
    highRated,
    updatedAt: new Date(),
  };
});

const ratingBuckets = computed(() => {
  const buckets = [
    { label: '4.5 - 5.0', min: 4.5, max: 5 },
    { label: '4.0 - 4.4', min: 4, max: 4.49 },
    { label: '3.0 - 3.9', min: 3, max: 3.99 },
    { label: '< 3.0', min: 0, max: 2.99 },
  ];

  return buckets.map((bucket) => {
    const count = landmarks.value.filter((item) => {
      const rating = item.computed_average_rating ?? item.average_rating ?? 0;
      return rating >= bucket.min && rating <= bucket.max;
    }).length;
    return {
      ...bucket,
      count,
      percentage: stats.value.total ? Math.round((count / stats.value.total) * 100) : 0,
    };
  });
});

const topRegions = computed(() => {
  if (!regions.value.length || !landmarks.value.length) return [];

  const regionCountMap = landmarks.value.reduce((acc, landmark) => {
    const id = landmark.region?.id;
    if (!id) return acc;
    acc[id] = (acc[id] ?? 0) + 1;
    return acc;
  }, {});

  return Object.entries(regionCountMap)
    .map(([id, count]) => {
      const regionName = regions.value.find((region) => region.id === Number(id))?.region_name ?? '未知地区';
      return { id: Number(id), name: regionName, count };
    })
    .sort((a, b) => b.count - a.count)
    .slice(0, 5);
});

const loadInsights = async () => {
  loading.value = true;
  errorMessage.value = '';
  try {
    const [landmarkData, regionData] = await Promise.all([fetchLandmarks(), fetchRegions()]);
    landmarks.value = landmarkData;
    regions.value = regionData;
  } catch (error) {
    errorMessage.value = error.message ?? '数据洞察加载失败。';
  } finally {
    loading.value = false;
  }
};

onMounted(loadInsights);
</script>

<template>
  <section class="insights">
    <header class="page-header">
      <div>
        <p class="eyebrow">数据洞察</p>
        <h1>洞察国内热门景点的评分与区域分布</h1>
        <p>
          结合旅人实时评分与站内收藏，快速了解整体评分区间、五星景点占比以及地区分布情况，为内容运营或旅行规划提供参考坐标。
        </p>
      </div>
      <div class="cta-card">
        <p>持续同步旅迹评分与收藏记录</p>
        <p>最后刷新：{{ stats.updatedAt.toLocaleString() }}</p>
      </div>
    </header>

    <div v-if="loading" class="loading">洞察数据正在载入...</div>
    <div v-else-if="errorMessage" class="error">{{ errorMessage }}</div>
    <template v-else>
      <section class="stats-grid">
        <article>
          <p>景点总量</p>
          <h2>{{ stats.total }}</h2>
          <small>全部可检索条目</small>
        </article>
        <article>
          <p>平均评分</p>
          <h2>{{ stats.avg }}</h2>
          <small>含人工与系统评分</small>
        </article>
        <article>
          <p>4.5+ 高分景点</p>
          <h2>{{ stats.highRated }}</h2>
          <small>Top picks</small>
        </article>
      </section>

      <section class="rating-section">
        <div>
          <h3>评分区间分布</h3>
          <p>观察各评分段占比，判断库内数据的水准结构。</p>
        </div>
        <div class="rating-bars">
          <div v-for="bucket in ratingBuckets" :key="bucket.label" class="bucket">
            <div class="bucket-header">
              <span>{{ bucket.label }}</span>
              <span>{{ bucket.count }} · {{ bucket.percentage }}%</span>
            </div>
            <div class="progress">
              <div class="fill" :style="{ width: bucket.percentage + '%' }"></div>
            </div>
          </div>
        </div>
      </section>

      <section class="regions-section">
        <div>
          <h3>热门地区 Top 5</h3>
          <p>按景点数量排序，辅助做区域内容规划。</p>
        </div>
        <ul>
          <li v-for="region in topRegions" :key="region.id">
            <span>{{ region.name }}</span>
            <strong>{{ region.count }}</strong>
          </li>
        </ul>
      </section>
    </template>
  </section>
</template>

<style scoped>
.insights {
  display: flex;
  flex-direction: column;
  gap: 2.5rem;
}

.page-header {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 1.5rem;
  align-items: center;
}

.page-header p {
  max-width: 60ch;
  color: #475569;
  line-height: 1.7;
}

.cta-card {
  background: #fff;
  border-radius: 1.25rem;
  padding: 1.25rem 1.5rem;
  box-shadow: 0 20px 35px rgba(15, 23, 42, 0.15);
  font-weight: 500;
  color: #0f172a;
}

.eyebrow {
  text-transform: uppercase;
  letter-spacing: 0.2em;
  font-size: 0.85rem;
  font-weight: 600;
  color: #38bdf8;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 1rem;
}

.stats-grid article {
  background: #fff;
  border-radius: 1.5rem;
  padding: 1.5rem;
  box-shadow: 0 15px 35px rgba(15, 23, 42, 0.12);
}

.stats-grid h2 {
  margin: 0.35rem 0 0;
  font-size: 2.4rem;
}

.rating-section,
.regions-section {
  background: #fff;
  border-radius: 1.5rem;
  padding: 1.75rem;
  box-shadow: 0 15px 40px rgba(15, 23, 42, 0.1);
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.rating-bars {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.bucket-header {
  display: flex;
  justify-content: space-between;
  font-weight: 600;
  color: #0f172a;
}

.progress {
  background: #e2e8f0;
  border-radius: 999px;
  height: 0.75rem;
  overflow: hidden;
}

.fill {
  height: 100%;
  background: linear-gradient(90deg, #38bdf8, #2563eb);
  border-radius: 999px;
}

.regions-section ul {
  list-style: none;
  padding: 0;
  margin: 0;
  display: flex;
  flex-direction: column;
  gap: 0.85rem;
}

.regions-section li {
  display: flex;
  justify-content: space-between;
  font-weight: 600;
  padding: 0.9rem 1.1rem;
  border-radius: 0.9rem;
  background: #f8fafc;
}

@media (max-width: 768px) {
  .page-header {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>

