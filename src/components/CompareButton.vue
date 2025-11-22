<script setup>
import { computed } from 'vue';
import { useCompare } from '../composables/useCompare';

const props = defineProps({
  landmarkId: {
    type: [String, Number],
    required: true,
  },
  size: {
    type: String,
    default: 'medium', // small, medium, large
  },
});

const emit = defineEmits(['change']);

const { isInCompare, isFull, toggleCompare } = useCompare();

const isComparing = computed(() => isInCompare(props.landmarkId));

const buttonText = computed(() => {
  if (isComparing.value) {
    return '已对比';
  }
  return isFull.value && !isComparing.value ? '已满' : '加入对比';
});

const buttonClass = computed(() => {
  return {
    'compare-btn': true,
    [`size-${props.size}`]: true,
    'is-comparing': isComparing.value,
    'is-full': isFull.value && !isComparing.value,
  };
});

const handleClick = async () => {
  const success = await toggleCompare(props.landmarkId);
  emit('change', { landmarkId: props.landmarkId, isComparing: isInCompare(props.landmarkId), success });
  
  if (!success && !isComparing.value && isFull.value) {
    alert(`对比列表已满（最多5个），请先移除其他景点后再添加。`);
  }
};
</script>

<template>
  <button :class="buttonClass" @click="handleClick" :disabled="isFull && !isComparing" :title="isFull && !isComparing ? '对比列表已满（最多5个）' : ''">
    <span class="icon">⚖️</span>
    <span class="text">{{ buttonText }}</span>
  </button>
</template>

<style scoped>
.compare-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.4rem;
  padding: 0.5rem 1rem;
  border-radius: 0.5rem;
  border: 1px solid #e2e8f0;
  background: #fff;
  color: #475569;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
  font-size: 0.9rem;
}

.compare-btn:hover:not(:disabled) {
  background: #f1f5f9;
  border-color: #cbd5e1;
  transform: translateY(-1px);
}

.compare-btn.is-comparing {
  background: #dbeafe;
  border-color: #93c5fd;
  color: #1e40af;
}

.compare-btn.is-comparing:hover {
  background: #bfdbfe;
  border-color: #60a5fa;
}

.compare-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.compare-btn.is-full:not(.is-comparing) {
  color: #94a3b8;
}

.size-small {
  padding: 0.35rem 0.75rem;
  font-size: 0.85rem;
  gap: 0.3rem;
}

.size-small .icon {
  font-size: 0.9rem;
}

.size-large {
  padding: 0.7rem 1.3rem;
  font-size: 1rem;
  gap: 0.5rem;
}

.size-large .icon {
  font-size: 1.2rem;
}

.icon {
  font-size: 1rem;
  line-height: 1;
}

.text {
  white-space: nowrap;
}
</style>
