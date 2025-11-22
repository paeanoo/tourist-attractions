import { ref, computed } from 'vue';
import { getUserFavorites, addFavorite, removeFavorite, clearAllFavorites } from '@/services/userDataService';

// 全局状态
const favoriteList = ref([]);
let isLoading = false;

// 从数据库加载收藏列表
const loadFromDatabase = async () => {
  if (isLoading) return;
  try {
    isLoading = true;
    const ids = await getUserFavorites();
    favoriteList.value = Array.isArray(ids) ? ids : [];
  } catch (error) {
    console.error('加载收藏列表失败:', error);
    favoriteList.value = [];
  } finally {
    isLoading = false;
  }
};

export function useFavorite() {
  const count = computed(() => favoriteList.value.length);
  
  const isEmpty = computed(() => favoriteList.value.length === 0);
  
  const isFavorite = (landmarkId) => {
    return favoriteList.value.includes(Number(landmarkId));
  };
  
  const addToFavorite = async (landmarkId) => {
    const id = Number(landmarkId);
    if (!id || id <= 0) return false;
    
    if (isFavorite(id)) {
      return false; // 已存在
    }
    
    try {
      const success = await addFavorite(id);
      if (success) {
        favoriteList.value.push(id);
      }
      return success;
    } catch (error) {
      console.error('添加收藏失败:', error);
      return false;
    }
  };
  
  const removeFromFavorite = async (landmarkId) => {
    const id = Number(landmarkId);
    if (!isFavorite(id)) {
      return false;
    }
    
    try {
      const success = await removeFavorite(id);
      if (success) {
        const index = favoriteList.value.indexOf(id);
        if (index > -1) {
          favoriteList.value.splice(index, 1);
        }
      }
      return success;
    } catch (error) {
      console.error('移除收藏失败:', error);
      return false;
    }
  };
  
  const toggleFavorite = async (landmarkId) => {
    const id = Number(landmarkId);
    if (isFavorite(id)) {
      return await removeFromFavorite(id);
    } else {
      return await addToFavorite(id);
    }
  };
  
  const clearFavorite = async () => {
    try {
      const success = await clearAllFavorites();
      if (success) {
        favoriteList.value = [];
      }
      return success;
    } catch (error) {
      console.error('清空收藏失败:', error);
      return false;
    }
  };
  
  const getFavoriteList = () => {
    return [...favoriteList.value];
  };
  
  const refreshFavorites = async () => {
    await loadFromDatabase();
  };
  
  return {
    count,
    isEmpty,
    isFavorite,
    addToFavorite,
    removeFromFavorite,
    toggleFavorite,
    clearFavorite,
    getFavoriteList,
    refreshFavorites,
  };
}
