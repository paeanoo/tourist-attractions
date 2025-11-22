<script setup>
import { computed } from 'vue';
import { useFavorite } from '../composables/useFavorite';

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

const { isFavorite, toggleFavorite } = useFavorite();

const isFavorited = computed(() => isFavorite(props.landmarkId));

const buttonText = computed(() => {
  return isFavorited.value ? '已收藏' : '收藏';
});

const buttonClass = computed(() => {
  return {
    'favorite-btn': true,
    [`size-${props.size}`]: true,
    'is-favorited': isFavorited.value,
  };
});

const handleClick = async () => {
  const success = await toggleFavorite(props.landmarkId);
  emit('change', { landmarkId: props.landmarkId, isFavorited: isFavorite(props.landmarkId), success });
};
</script>

<template>
  <button :class="buttonClass" @click="handleClick">
    <span class="icon">{{ isFavorited ? '❤️' : '🤍' }}</span>
    <span class="text">{{ buttonText }}</span>
  </button>
</template>

<style scoped>
.favorite-btn {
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

.favorite-btn:hover {
  background: #fef2f2;
  border-color: #fecaca;
  transform: translateY(-1px);
}

.favorite-btn.is-favorited {
  background: #fee2e2;
  border-color: #fca5a5;
  color: #dc2626;
}

.favorite-btn.is-favorited:hover {
  background: #fecaca;
  border-color: #f87171;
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
  transition: transform 0.2s ease;
}

.favorite-btn:hover .icon {
  transform: scale(1.1);
}

.text {
  white-space: nowrap;
}
</style>
