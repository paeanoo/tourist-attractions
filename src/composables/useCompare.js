import { ref, computed } from 'vue';
import { getUserCompareList, addToCompare, removeFromCompare, clearAllCompare } from '@/services/userDataService';

const MAX_COMPARE_ITEMS = 5;

// 全局状态
const compareList = ref([]);
let isLoading = false;

// 从数据库加载对比列表
const loadFromDatabase = async () => {
  if (isLoading) return;
  try {
    isLoading = true;
    const ids = await getUserCompareList();
    compareList.value = Array.isArray(ids) ? ids : [];
  } catch (error) {
    console.error('加载对比列表失败:', error);
    compareList.value = [];
  } finally {
    isLoading = false;
  }
};

export function useCompare() {
  const count = computed(() => compareList.value.length);
  
  const isFull = computed(() => compareList.value.length >= MAX_COMPARE_ITEMS);
  
  const isEmpty = computed(() => compareList.value.length === 0);
  
  const isInCompare = (landmarkId) => {
    return compareList.value.includes(Number(landmarkId));
  };
  
  const addToCompareList = async (landmarkId) => {
    const id = Number(landmarkId);
    if (!id || id <= 0) return false;
    
    if (isInCompare(id)) {
      return false; // 已存在
    }
    
    if (isFull.value) {
      return false; // 已达到最大数量
    }
    
    try {
      const result = await addToCompare(id);
      if (result.success) {
        compareList.value.push(id);
        return true;
      }
      return false;
    } catch (error) {
      console.error('添加对比失败:', error);
      return false;
    }
  };
  
  const removeFromCompareList = async (landmarkId) => {
    const id = Number(landmarkId);
    if (!isInCompare(id)) {
      return false;
    }
    
    try {
      const success = await removeFromCompare(id);
      if (success) {
        const index = compareList.value.indexOf(id);
        if (index > -1) {
          compareList.value.splice(index, 1);
        }
      }
      return success;
    } catch (error) {
      console.error('移除对比失败:', error);
      return false;
    }
  };
  
  const toggleCompare = async (landmarkId) => {
    const id = Number(landmarkId);
    if (isInCompare(id)) {
      return await removeFromCompareList(id);
    } else {
      return await addToCompareList(id);
    }
  };
  
  const clearCompare = async () => {
    try {
      const success = await clearAllCompare();
      if (success) {
        compareList.value = [];
      }
      return success;
    } catch (error) {
      console.error('清空对比列表失败:', error);
      return false;
    }
  };
  
  const getCompareList = () => {
    return [...compareList.value];
  };
  
  const refreshCompare = async () => {
    await loadFromDatabase();
  };
  
  return {
    count,
    isFull,
    isEmpty,
    isInCompare,
    addToCompare: addToCompareList,
    removeFromCompare: removeFromCompareList,
    toggleCompare,
    clearCompare,
    getCompareList,
    refreshCompare,
  };
}
