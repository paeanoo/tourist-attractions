<script setup>
import { computed, onMounted, ref, watch } from 'vue';
import { RouterLink, useRouter } from 'vue-router';

import LandmarkCard from '../components/LandmarkCard.vue';
import { fetchLandmarksByRegion, fetchRegions } from '../services/landmarkApi';

const props = defineProps({
  regionId: {
    type: [String, Number],
    required: true,
  },
});

const router = useRouter();

const regions = ref([]);
const landmarks = ref([]);
const loading = ref(false);
const errorMessage = ref('');
const selectedRegionId = ref(null);

const currentRegionName = computed(() => {
  const match = regions.value.find((region) => region.id === selectedRegionId.value);
  return match?.region_name ?? '未选择地区';
});

const loadRegions = async () => {
  try {
    regions.value = await fetchRegions();
  } catch (error) {
    errorMessage.value = error.message ?? '地区列表加载失败。';
  }
};

const loadLandmarks = async (regionId) => {
  if (!regionId) return;
  loading.value = true;
  errorMessage.value = '';
  try {
    landmarks.value = await fetchLandmarksByRegion(regionId);
  } catch (error) {
    errorMessage.value = error.message ?? '地区景点加载失败。';
  } finally {
    loading.value = false;
  }
};

const handleRegionChange = (event) => {
  const regionId = event.target.value;
  if (!regionId) return;
  router.push({ name: 'region', params: { regionId } });
};

watch(
  () => props.regionId,
  (value) => {
    const numericId = Number(value);
    if (Number.isNaN(numericId) || numericId <= 0) {
      selectedRegionId.value = null;
      landmarks.value = [];
      return;
    }
    selectedRegionId.value = numericId;
    loadLandmarks(numericId);
  },
  { immediate: true }
);

onMounted(async () => {
  await loadRegions();
});
</script>

<template>
  <section>
    <RouterLink class="back-link" to="/">← 返回首页</RouterLink>

    <div class="region-header">
      <h1>{{ currentRegionName }} · 景点推荐</h1>
      <select :value="selectedRegionId" @change="handleRegionChange">
        <option value="" disabled>选择其他地区</option>
        <option v-for="region in regions" :key="region.id" :value="region.id">
          {{ region.region_name }}
        </option>
      </select>
    </div>

    <div v-if="loading" class="loading">地区景点加载中...</div>
    <div v-else-if="errorMessage" class="error">{{ errorMessage }}</div>
    <div v-else-if="landmarks.length === 0" class="loading">该地区暂无景点数据。</div>
    <div v-else class="grid">
      <LandmarkCard v-for="landmark in landmarks" :key="landmark.id" :landmark="landmark" />
    </div>
  </section>
</template>

<style scoped>
.back-link {
  display: inline-flex;
  color: #2563eb;
  margin-bottom: 1rem;
}

.region-header {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  margin-bottom: 1.5rem;
}

select {
  border: 1px solid #cbd5f5;
  border-radius: 0.75rem;
  padding: 0.5rem 0.75rem;
  font-size: 0.95rem;
  background-color: #fff;
}
</style>

