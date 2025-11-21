<script setup>
const props = defineProps({
  regions: {
    type: Array,
    default: () => [],
  },
  categories: {
    type: Array,
    default: () => [],
  },
  selectedRegion: {
    type: [Number, String, null],
    default: null,
  },
  selectedCategory: {
    type: [Number, String, null],
    default: null,
  },
});

const emit = defineEmits(['update:region', 'update:category']);

const handleRegionChange = (event) => {
  const value = event.target.value || null;
  emit('update:region', value ? Number(value) : null);
};

const handleCategoryChange = (event) => {
  const value = event.target.value || null;
  emit('update:category', value ? Number(value) : null);
};
</script>

<template>
  <section class="filter-bar">
    <div class="filters">
      <label>
        地区
        <select :value="selectedRegion ?? ''" @change="handleRegionChange">
          <option value="">全部地区</option>
          <option v-for="region in props.regions" :key="region.id" :value="region.id">
            {{ region.region_name }}
          </option>
        </select>
      </label>

      <label>
        类别
        <select :value="selectedCategory ?? ''" @change="handleCategoryChange">
          <option value="">全部类别</option>
          <option v-for="category in props.categories" :key="category.id" :value="category.id">
            {{ category.category_name }}
          </option>
        </select>
      </label>
    </div>
  </section>
</template>

<style scoped>
.filter-bar {
  background-color: #fff;
  border-radius: 1rem;
  padding: 1.25rem;
  box-shadow: 0 15px 35px rgba(15, 23, 42, 0.1);
  margin-bottom: 1.5rem;
}

.filters {
  display: flex;
  flex-wrap: wrap;
  gap: 1.5rem;
}

label {
  font-weight: 600;
  color: #0f172a;
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
  font-size: 0.95rem;
}

select {
  border: 1px solid #cbd5f5;
  border-radius: 0.75rem;
  padding: 0.65rem 0.9rem;
  font-size: 0.95rem;
  background-color: #f8fafc;
}
</style>




