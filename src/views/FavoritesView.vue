<script setup>
import { ref, onMounted } from 'vue';
import { RouterLink } from 'vue-router';
import { useFavorite } from '../composables/useFavorite';
import { fetchLandmarkById } from '../services/landmarkApi';
import LandmarkCard from '../components/LandmarkCard.vue';

const { count, isEmpty, getFavoriteList, removeFromFavorite, clearFavorite, refreshFavorites } = useFavorite();

const landmarks = ref([]);
const loading = ref(false);
const errorMessage = ref('');

const loadFavoriteLandmarks = async () => {
  const favoriteIds = getFavoriteList();
  
  if (favoriteIds.length === 0) {
    landmarks.value = [];
    return;
  }
  
  loading.value = true;
  errorMessage.value = '';
  
  try {
    // 并行获取所有景点的详细信息
    const promises = favoriteIds.map(id => fetchLandmarkById(id));
    const results = await Promise.allSettled(promises);
    
    landmarks.value = results
      .map((result, index) => {
        if (result.status === 'fulfilled') {
          return result.value;
        } else {
          console.error(`加载景点 ${favoriteIds[index]} 失败:`, result.reason);
          return null;
        }
      })
      .filter(Boolean);
    
    if (landmarks.value.length === 0) {
      errorMessage.value = '收藏列表为空或所有景点加载失败';
    }
  } catch (error) {
    console.error('加载收藏景点失败:', error);
    errorMessage.value = error.message ?? '加载收藏景点失败，请稍后重试';
  } finally {
    loading.value = false;
  }
};

const handleRemove = async (landmarkId) => {
  await removeFromFavorite(landmarkId);
  loadFavoriteLandmarks();
};

const handleClear = async () => {
  if (confirm('确定要清空所有收藏吗？')) {
    await clearFavorite();
    landmarks.value = [];
  }
};

onMounted(async () => {
  // 先刷新收藏列表数据
  await refreshFavorites();
  // 然后加载景点详情
  loadFavoriteLandmarks();
});
</script>

<template>
  <section class="favorites">
    <header class="page-header">
      <div>
        <p class="eyebrow">我的收藏 · 精心挑选</p>
        <h1>收藏的景点</h1>
        <p class="intro">
          查看您收藏的所有景点，随时回顾和分享您的旅行灵感。
        </p>
      </div>
      <div v-if="!isEmpty && count > 0" class="actions">
        <button @click="handleClear" class="btn-clear">清空收藏</button>
      </div>
    </header>

    <div v-if="loading" class="loading">加载收藏数据中...</div>
    <div v-else-if="errorMessage" class="error">{{ errorMessage }}</div>
    <div v-else-if="landmarks.length === 0" class="empty-state">
      <p>收藏列表为空</p>
      <p class="hint">在景点卡片或详情页点击"收藏"按钮，将景点添加到收藏列表</p>
      <RouterLink to="/explore" class="btn-primary">去探索景点</RouterLink>
    </div>
    <div v-else>
      <div class="stats">
        <p>共收藏 <strong>{{ landmarks.length }}</strong> 个景点</p>
      </div>
      <div class="grid">
        <LandmarkCard v-for="landmark in landmarks" :key="landmark.id" :landmark="landmark" />
      </div>
    </div>
  </section>
</template>

<style scoped>
.favorites {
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
  color: #ec4899;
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
  background: #ec4899;
  color: #fff;
  font-weight: 600;
  text-decoration: none;
  transition: all 0.2s ease;
}

.btn-primary:hover {
  background: #db2777;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(236, 72, 153, 0.3);
}

.stats {
  padding: 1rem;
  background: #fef2f2;
  border-radius: 0.75rem;
  border: 1px solid #fecaca;
  color: #991b1b;
  font-size: 0.95rem;
}

.stats strong {
  color: #dc2626;
  font-weight: 700;
}

.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
  gap: 1.5rem;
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
  
  .grid {
    grid-template-columns: 1fr;
  }
}
</style>
