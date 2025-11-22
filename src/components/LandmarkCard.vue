<script setup>
import { computed } from 'vue';
import { RouterLink } from 'vue-router';
import CompareButton from './CompareButton.vue';
import FavoriteButton from './FavoriteButton.vue';

const props = defineProps({
  landmark: {
    type: Object,
    required: true,
  },
});

const ratingLabel = computed(() => {
  const rating = props.landmark.computed_average_rating ?? props.landmark.average_rating;
  return rating ? `${rating.toFixed(1)} 分` : '暂无评分';
});

const primaryImageUrl = computed(() => props.landmark.primary_image_url ?? props.landmark.image_url);

const imageSourceLabel = computed(() => {
  if (!props.landmark.primary_image_source_name) return '';
  return props.landmark.primary_image_source_name;
});
</script>

<template>
  <article class="card">
    <div class="image-wrapper">
      <img
        :src="primaryImageUrl"
        :alt="landmark.name"
        loading="lazy"
        @error="(e) => (e.target.src = 'https://placehold.co/600x400?text=No+Image')"
      />
      <span class="rating-chip">{{ ratingLabel }}</span>
      <span v-if="landmark.primary_image_is_verified" class="verified-chip">已核实</span>
    </div>

    <div class="content">
      <h3>{{ landmark.name }}</h3>
      <p class="meta">
        {{ landmark.location }} · {{ landmark.region?.region_name || '未知地区' }} ·
        {{ landmark.category?.category_name || '未分类' }}
      </p>
      <p class="description">
        {{ landmark.description }}
      </p>
      <p v-if="imageSourceLabel" class="image-source">
        图片来源：
        <template v-if="landmark.primary_image_source_url">
          <a :href="landmark.primary_image_source_url" target="_blank" rel="noopener">{{ imageSourceLabel }}</a>
        </template>
        <template v-else>{{ imageSourceLabel }}</template>
      </p>

      <div class="actions">
        <CompareButton :landmark-id="landmark.id" size="small" />
        <FavoriteButton :landmark-id="landmark.id" size="small" />
        <RouterLink class="detail-link" :to="{ name: 'landmark-detail', params: { id: landmark.id } }">
          查看详情
        </RouterLink>
      </div>
    </div>
  </article>
</template>

<style scoped>
.card {
  border-radius: 1rem;
  background-color: #fff;
  box-shadow: 0 15px 35px rgba(15, 23, 42, 0.12);
  overflow: hidden;
  display: flex;
  flex-direction: column;
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.card:hover {
  transform: translateY(-4px);
  box-shadow: 0 20px 40px rgba(15, 23, 42, 0.18);
}

.image-wrapper {
  position: relative;
  height: 220px;
  border-radius: 1rem;
  overflow: hidden;
}

.image-wrapper img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  transition: transform 0.3s ease;
}

.card:hover .image-wrapper img {
  transform: scale(1.04);
}

.rating-chip {
  position: absolute;
  right: 1rem;
  bottom: 1rem;
  background-color: rgba(15, 23, 42, 0.65);
  color: #fff;
  border-radius: 999px;
  padding: 0.35rem 0.9rem;
  font-size: 0.9rem;
}

.verified-chip {
  position: absolute;
  left: 1rem;
  bottom: 1rem;
  background: rgba(34, 197, 94, 0.85);
  color: #0f172a;
  border-radius: 999px;
  padding: 0.3rem 0.75rem;
  font-size: 0.8rem;
  font-weight: 600;
}

.content {
  padding: 1.25rem;
  display: flex;
  flex-direction: column;
  flex: 1;
}

h3 {
  margin: 0;
  font-size: 1.25rem;
}

.meta {
  color: #64748b;
  font-size: 0.9rem;
  margin: 0.35rem 0 0.75rem;
}

.description {
  flex: 1;
  color: #475569;
  line-height: 1.5;
  margin-bottom: 1rem;
}

.image-source {
  margin: 0 0 1rem;
  font-size: 0.85rem;
  color: #94a3b8;
}

.image-source a {
  color: #2563eb;
}

.actions {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-wrap: wrap;
}

.detail-link {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: #2563eb;
  color: #fff;
  padding: 0.5rem 1rem;
  border-radius: 0.5rem;
  font-weight: 500;
  font-size: 0.9rem;
  text-decoration: none;
  transition: all 0.2s ease;
  white-space: nowrap;
  height: fit-content;
}

.detail-link:hover {
  background: #1d4ed8;
  transform: translateY(-1px);
  box-shadow: 0 2px 8px rgba(37, 99, 235, 0.3);
}
</style>




