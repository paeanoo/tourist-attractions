<script setup>
import { onMounted, ref, watch } from 'vue';
import { useRoute, useRouter } from 'vue-router';

import FilterBar from '../components/FilterBar.vue';
import LandmarkCard from '../components/LandmarkCard.vue';
import { fetchCategories, fetchLandmarks, fetchRegions } from '../services/landmarkApi';

const route = useRoute();
const router = useRouter();

const regions = ref([]);
const categories = ref([]);
const landmarks = ref([]);
const loading = ref(false);
const errorMessage = ref('');

const selectedRegion = ref(null);
const selectedCategory = ref(null);

// 从 URL 查询参数初始化筛选条件
const initializeFromQuery = () => {
  const regionParam = route.query.region;
  const categoryParam = route.query.category;
  
  if (regionParam) {
    const regionId = Number(regionParam);
    if (!Number.isNaN(regionId) && regionId > 0) {
      selectedRegion.value = regionId;
    }
  }
  
  if (categoryParam) {
    const categoryId = Number(categoryParam);
    if (!Number.isNaN(categoryId) && categoryId > 0) {
      selectedCategory.value = categoryId;
    }
  }
};

const loadFilters = async () => {
  try {
    const [regionData, categoryData] = await Promise.all([fetchRegions(), fetchCategories()]);
    regions.value = regionData;
    categories.value = categoryData;
    // 加载完筛选项后，再从 URL 初始化（确保 ID 有效）
    initializeFromQuery();
  } catch (error) {
    errorMessage.value = error.message ?? '筛选项加载失败，请检查数据服务配置。';
  }
};

const loadLandmarks = async () => {
  loading.value = true;
  errorMessage.value = '';
  try {
    landmarks.value = await fetchLandmarks({
      regionId: selectedRegion.value,
      categoryId: selectedCategory.value,
    });
  } catch (error) {
    errorMessage.value = error.message ?? '景点数据加载失败，请稍后重试。';
  } finally {
    loading.value = false;
  }
};

// 更新 URL 查询参数
const updateQuery = () => {
  const query = {};
  if (selectedRegion.value) {
    query.region = selectedRegion.value;
  }
  if (selectedCategory.value) {
    query.category = selectedCategory.value;
  }
  
  router.replace({ query });
};

// 防止初始化时重复加载
const isInitialized = ref(false);

watch([selectedRegion, selectedCategory], () => {
  if (!isInitialized.value) return;
  
  updateQuery();
  loadLandmarks();
});

onMounted(async () => {
  await loadFilters(); // 这里会调用 initializeFromQuery，设置 selectedRegion/selectedCategory
  isInitialized.value = true;
  await loadLandmarks(); // 初始加载
});
</script>

<template>
  <section class="explore">
    <header class="page-header">
      <div>
        <p class="eyebrow">实时筛选 · 灵感自来</p>
        <h1>智能筛选中国热门景点</h1>
        <p class="intro">
          基于地区与类别快速定位心仪目的地，结果按照评分实时排序，便于立即做出出行决定。
        </p>
      </div>
      <div class="tips-box">
        <p>Tip · 可以组合地区与类别得到更精准的推荐结果。</p>
        <p>Tip · 点击卡片进入详情页即可直接提交评分。</p>
      </div>
    </header>

    <FilterBar
      :regions="regions"
      :categories="categories"
      :selected-region="selectedRegion"
      :selected-category="selectedCategory"
      @update:region="selectedRegion = $event"
      @update:category="selectedCategory = $event"
    />

    <div v-if="loading" class="loading">数据加载中...</div>
    <div v-else-if="errorMessage" class="error">{{ errorMessage }}</div>
    <div v-else-if="landmarks.length === 0" class="loading">暂无符合筛选条件的景点。</div>
    <div v-else class="grid">
      <LandmarkCard v-for="landmark in landmarks" :key="landmark.id" :landmark="landmark" />
    </div>
  </section>
</template>

<style scoped>
.explore {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.page-header {
  display: grid;
  grid-template-columns: minmax(0, 1.4fr) minmax(220px, 0.6fr);
  gap: 1.5rem;
  align-items: stretch;
}

.eyebrow {
  font-size: 0.9rem;
  letter-spacing: 0.1em;
  text-transform: uppercase;
  color: #38bdf8;
  font-weight: 600;
  margin-bottom: 0.5rem;
}

h1 {
  font-size: clamp(2rem, 4vw, 2.8rem);
  margin: 0 0 1rem;
}

.intro {
  color: #475569;
  line-height: 1.7;
  max-width: 52ch;
}

.tips-box {
  background: #fff7ed;
  color: #7c2d12;
  border-radius: 1rem;
  padding: 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  font-size: 0.95rem;
  border: 1px solid rgba(248, 180, 0, 0.2);
  box-shadow: 0 20px 35px rgba(249, 115, 22, 0.15);
}

@media (max-width: 900px) {
  .page-header {
    grid-template-columns: 1fr;
  }
}
</style>

