<script setup>
import { ref, onMounted, computed } from 'vue';
import { RouterLink } from 'vue-router';
import { useCompare } from '../composables/useCompare';
import { fetchLandmarkById } from '../services/landmarkApi';

const { count, isEmpty, getCompareList, removeFromCompare, clearCompare, refreshCompare } = useCompare();

const landmarks = ref([]);
const loading = ref(false);
const errorMessage = ref('');

const loadCompareLandmarks = async () => {
  const compareIds = getCompareList();
  
  if (compareIds.length === 0) {
    landmarks.value = [];
    return;
  }
  
  loading.value = true;
  errorMessage.value = '';
  
  try {
    // 并行获取所有景点的详细信息
    const promises = compareIds.map(id => fetchLandmarkById(id));
    const results = await Promise.allSettled(promises);
    
    landmarks.value = results
      .map((result, index) => {
        if (result.status === 'fulfilled') {
          return result.value;
        } else {
          console.error(`加载景点 ${compareIds[index]} 失败:`, result.reason);
          return null;
        }
      })
      .filter(Boolean);
    
    if (landmarks.value.length === 0) {
      errorMessage.value = '对比列表为空或所有景点加载失败';
    }
  } catch (error) {
    console.error('加载对比景点失败:', error);
    errorMessage.value = error.message ?? '加载对比景点失败，请稍后重试';
  } finally {
    loading.value = false;
  }
};

const handleRemove = async (landmarkId) => {
  await removeFromCompare(landmarkId);
  loadCompareLandmarks();
};

const handleClear = async () => {
  if (confirm('确定要清空所有对比吗？')) {
    await clearCompare();
    landmarks.value = [];
  }
};

// 对比维度
const compareDimensions = computed(() => {
  if (landmarks.value.length === 0) return [];
  
  return [
    { key: 'name', label: '景点名称' },
    { key: 'location', label: '位置' },
    { key: 'region', label: '地区', getValue: (landmark) => landmark.region?.region_name || '未知' },
    { key: 'category', label: '类别', getValue: (landmark) => landmark.category?.category_name || '未知' },
    { key: 'rating', label: '评分', getValue: (landmark) => {
      const rating = landmark.computed_average_rating ?? landmark.average_rating;
      return rating ? `${rating.toFixed(1)} 分` : '暂无评分';
    }},
    { key: 'description', label: '描述', getValue: (landmark) => landmark.description || '暂无描述' },
  ];
});

onMounted(async () => {
  // 先刷新对比列表数据
  await refreshCompare();
  // 然后加载景点详情
  loadCompareLandmarks();
});
</script>

<template>
  <section class="compare">
    <header class="page-header">
      <div>
        <p class="eyebrow">智能对比 · 理性决策</p>
        <h1>景点对比</h1>
        <p class="intro">
          将多个景点放在一起对比，帮助您快速做出最佳选择。
        </p>
      </div>
      <div v-if="!isEmpty" class="actions">
        <button @click="handleClear" class="btn-clear">清空对比</button>
      </div>
    </header>

    <div v-if="loading" class="loading">加载对比数据中...</div>
    <div v-else-if="errorMessage" class="error">{{ errorMessage }}</div>
    <div v-else-if="landmarks.length === 0" class="empty-state">
      <p>对比列表为空</p>
      <p class="hint">在景点卡片或详情页点击"加入对比"按钮，将景点添加到对比列表（最多5个）</p>
      <RouterLink to="/explore" class="btn-primary">去探索景点</RouterLink>
    </div>
    <div v-else class="compare-table-wrapper">
      <table class="compare-table">
        <thead>
          <tr>
            <th class="dimension-col">对比维度</th>
            <th v-for="landmark in landmarks" :key="landmark.id" class="landmark-col">
              <div class="landmark-header">
                <img 
                  :src="landmark.primary_image_url ?? landmark.image_url" 
                  :alt="landmark.name"
                  class="thumbnail"
                  @error="(e) => (e.target.src = 'https://placehold.co/100x100?text=No+Image')"
                />
                <div class="landmark-info">
                  <h3>{{ landmark.name }}</h3>
                  <button 
                    @click="handleRemove(landmark.id)" 
                    class="btn-remove"
                    title="移除"
                  >
                    移除
                  </button>
                </div>
              </div>
            </th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="dimension in compareDimensions" :key="dimension.key">
            <td class="dimension-label">{{ dimension.label }}</td>
            <td v-for="landmark in landmarks" :key="`${dimension.key}-${landmark.id}`" class="dimension-value">
              <div v-if="dimension.getValue" class="value">
                {{ dimension.getValue(landmark) }}
              </div>
              <div v-else class="value">
                {{ landmark[dimension.key] || '—' }}
              </div>
            </td>
          </tr>
          <tr class="action-row">
            <td class="dimension-label">操作</td>
            <td v-for="landmark in landmarks" :key="`action-${landmark.id}`" class="action-cell">
              <RouterLink 
                :to="{ name: 'landmark-detail', params: { id: landmark.id } }" 
                class="btn-detail"
              >
                查看详情
              </RouterLink>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </section>
</template>

<style scoped>
.compare {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 1.5rem;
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

.actions {
  display: flex;
  gap: 1rem;
}

.btn-clear {
  padding: 0.6rem 1.2rem;
  border-radius: 0.75rem;
  border: 1px solid #e2e8f0;
  background: #fff;
  color: #64748b;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s ease;
}

.btn-clear:hover {
  background: #fee2e2;
  border-color: #fca5a5;
  color: #dc2626;
}

.empty-state {
  text-align: center;
  padding: 4rem 2rem;
  background: #f8fafc;
  border-radius: 1rem;
  border: 2px dashed #cbd5e1;
}

.empty-state p {
  margin: 0.5rem 0;
  color: #475569;
}

.empty-state .hint {
  color: #64748b;
  font-size: 0.9rem;
  margin: 1rem 0 2rem;
}

.btn-primary {
  display: inline-block;
  padding: 0.7rem 1.5rem;
  border-radius: 0.75rem;
  background: #2563eb;
  color: #fff;
  font-weight: 600;
  text-decoration: none;
  transition: all 0.2s ease;
}

.btn-primary:hover {
  background: #1d4ed8;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(37, 99, 235, 0.3);
}

.compare-table-wrapper {
  overflow-x: auto;
  background: #fff;
  border-radius: 1rem;
  box-shadow: 0 4px 12px rgba(15, 23, 42, 0.08);
}

.compare-table {
  width: 100%;
  border-collapse: collapse;
  min-width: 800px;
}

.compare-table thead {
  background: #f8fafc;
}

.compare-table th {
  padding: 1rem;
  text-align: left;
  font-weight: 600;
  color: #1e293b;
  border-bottom: 2px solid #e2e8f0;
}

.dimension-col {
  width: 150px;
  min-width: 150px;
  position: sticky;
  left: 0;
  background: #f8fafc;
  z-index: 1;
}

.landmark-col {
  min-width: 220px;
}

.landmark-header {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  align-items: center;
}

.thumbnail {
  width: 100px;
  height: 100px;
  object-fit: cover;
  border-radius: 0.75rem;
  border: 2px solid #e2e8f0;
}

.landmark-info {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.5rem;
  width: 100%;
}

.landmark-info h3 {
  margin: 0;
  font-size: 1rem;
  text-align: center;
  color: #1e293b;
}

.btn-remove {
  padding: 0.4rem 0.8rem;
  border-radius: 0.5rem;
  border: 1px solid #e2e8f0;
  background: #fff;
  color: #ef4444;
  font-size: 0.85rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
}

.btn-remove:hover {
  background: #fee2e2;
  border-color: #fca5a5;
}

.compare-table tbody tr {
  border-bottom: 1px solid #e2e8f0;
}

.compare-table tbody tr:hover {
  background: #f8fafc;
}

.compare-table td {
  padding: 1rem;
  vertical-align: top;
}

.dimension-label {
  font-weight: 600;
  color: #475569;
  position: sticky;
  left: 0;
  background: #fff;
  z-index: 1;
}

.dimension-value {
  color: #64748b;
}

.dimension-value .value {
  line-height: 1.6;
  max-width: 200px;
  word-wrap: break-word;
}

.action-row {
  background: #f8fafc;
}

.action-cell {
  text-align: center;
}

.btn-detail {
  display: inline-block;
  padding: 0.5rem 1rem;
  border-radius: 0.5rem;
  background: #2563eb;
  color: #fff;
  font-size: 0.9rem;
  font-weight: 600;
  text-decoration: none;
  transition: all 0.2s ease;
}

.btn-detail:hover {
  background: #1d4ed8;
  transform: translateY(-1px);
  box-shadow: 0 2px 8px rgba(37, 99, 235, 0.3);
}

@media (max-width: 900px) {
  .page-header {
    flex-direction: column;
  }
  
  .actions {
    width: 100%;
  }
  
  .btn-clear {
    width: 100%;
  }
}
</style>
