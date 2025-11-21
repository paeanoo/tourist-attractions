<script setup>
import { computed } from 'vue';

const props = defineProps({
  modelValue: {
    type: Number,
    default: 0,
  },
  max: {
    type: Number,
    default: 5,
  },
  editable: {
    type: Boolean,
    default: false,
  },
  size: {
    type: Number,
    default: 28,
  },
  label: {
    type: String,
    default: '',
  },
});

const emit = defineEmits(['update:modelValue']);

const stars = computed(() => Array.from({ length: props.max }, (_, index) => index + 1));

const selectStar = (value) => {
  if (!props.editable) return;
  emit('update:modelValue', value);
};
</script>

<template>
  <div class="rating">
    <span v-if="label" class="rating-label">{{ label }}</span>
    <button
      v-for="star in stars"
      :key="star"
      type="button"
      class="star"
      :class="{ active: star <= props.modelValue, editable: props.editable }"
      :style="{ fontSize: `${size}px` }"
      @click="selectStar(star)"
    >
      ★
    </button>
  </div>
</template>

<style scoped>
.rating {
  display: flex;
  align-items: center;
  gap: 0.25rem;
  flex-wrap: wrap;
}

.rating-label {
  font-weight: 600;
  margin-right: 0.5rem;
}

.star {
  border: none;
  background: transparent;
  color: #cbd5f5;
  cursor: default;
  transition: transform 0.2s ease, color 0.2s ease;
  padding: 0;
  line-height: 1;
}

.star.active {
  color: #fbbf24;
}

.star.editable {
  cursor: pointer;
}

.star.editable:hover {
  transform: scale(1.1);
}
</style>




