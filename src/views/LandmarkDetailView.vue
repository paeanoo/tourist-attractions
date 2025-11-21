<script setup>
import { computed, onMounted, ref, watch } from 'vue';
import { RouterLink, useRoute } from 'vue-router';

import RatingStars from '../components/RatingStars.vue';
import { fetchLandmarkById, submitRating, submitComment } from '../services/landmarkApi';
import { useAuth } from '../composables/useAuth';

const props = defineProps({
  id: {
    type: [String, Number],
    required: true,
  },
});

const route = useRoute();
const { isAuthenticated } = useAuth();

const landmark = ref(null);
const loading = ref(false);
const errorMessage = ref('');
const successMessage = ref('');
const userRating = ref(0);
const userComment = ref('');
const commentSubmitting = ref(false);

const landmarkId = computed(() => Number(props.id ?? route.params.id));

const displayedRating = computed(() => {
  if (!landmark.value) return 0;
  return landmark.value.computed_average_rating ?? landmark.value.average_rating ?? 0;
});

const primaryImageUrl = computed(() => landmark.value?.primary_image_url ?? landmark.value?.image_url ?? '');

const primaryImageSource = computed(() => {
  if (!landmark.value) return null;
  return {
    name: landmark.value.primary_image_source_name,
    url: landmark.value.primary_image_source_url,
    isVerified: landmark.value.primary_image_is_verified,
    license: landmark.value.primary_image_license,
  };
});

const loadLandmark = async () => {
  loading.value = true;
  errorMessage.value = '';
  try {
    landmark.value = await fetchLandmarkById(landmarkId.value);
  } catch (error) {
    errorMessage.value = error.message ?? '景点详情获取失败。';
  } finally {
    loading.value = false;
  }
};

const handleRatingSubmit = async () => {
  if (!userRating.value) return;
  try {
    errorMessage.value = '';
    await submitRating(landmarkId.value, userRating.value);
    successMessage.value = '评分提交成功！';
    userRating.value = 0;
    await loadLandmark();
  } catch (error) {
    errorMessage.value = error.message ?? '评分提交失败，请稍后重试。';
    successMessage.value = '';
  }
};

const handleCommentSubmit = async () => {
  if (!userComment.value.trim()) return;
  if (!isAuthenticated.value) {
    errorMessage.value = '请先登录后再提交评论';
    return;
  }
  
  commentSubmitting.value = true;
  try {
    errorMessage.value = '';
    // 如果用户输入了评分，使用该评分；否则只提交评论（如果用户已经评分过）
    const rating = userRating.value || null;
    
    // 保存当前评论列表的长度，用于验证
    const commentsCountBefore = commentsList.value.length;
    
    await submitComment(landmarkId.value, userComment.value.trim(), rating);
    
    // 清空输入框
    userComment.value = '';
    userRating.value = 0;
    
    // 重新加载数据，确保所有评论都显示
    await loadLandmark();
    
    // 验证评论是否保存成功
    const commentsCountAfter = commentsList.value.length;
    console.log(`评论数量: 提交前 ${commentsCountBefore}, 提交后 ${commentsCountAfter}`);
    
    successMessage.value = '评论提交成功！';
    
    // 延迟清除成功消息
    setTimeout(() => {
      successMessage.value = '';
    }, 3000);
  } catch (error) {
    console.error('评论提交错误:', error);
    errorMessage.value = error.message ?? '评论提交失败，请稍后重试。';
    successMessage.value = '';
  } finally {
    commentSubmitting.value = false;
  }
};

// 获取有评论的评分列表
const commentsList = computed(() => {
  if (!landmark.value?.ratings) return [];
  return landmark.value.ratings
    .filter(r => r.comment && r.comment.trim())
    .sort((a, b) => new Date(b.updated_at || b.created_at || b.rating_date) - new Date(a.updated_at || a.created_at || a.rating_date));
});

onMounted(loadLandmark);
watch(
  () => route.params.id,
  () => {
    loadLandmark();
  }
);
</script>

<template>
  <section>
    <RouterLink class="back-link" to="/">← 返回首页</RouterLink>

    <div v-if="loading" class="loading">获取景点详情...</div>
    <div v-else-if="errorMessage" class="error">{{ errorMessage }}</div>
    <div v-else-if="!landmark" class="loading">暂无景点信息。</div>
    <article v-else class="detail-card">
      <div class="image-column">
        <img
          :src="primaryImageUrl"
          :alt="landmark.name"
          @error="(e) => (e.target.src = 'https://placehold.co/900x600?text=No+Image')"
        />
        <p v-if="primaryImageSource?.name" class="image-source">
          图片来源：
          <template v-if="primaryImageSource.url">
            <a :href="primaryImageSource.url" target="_blank" rel="noopener">{{ primaryImageSource.name }}</a>
          </template>
          <template v-else>{{ primaryImageSource.name }}</template>
          <span
            v-if="primaryImageSource.isVerified"
            class="source-badge verified"
          >
            已核实
          </span>
          <span v-else class="source-badge pending">待核实</span>
        </p>
        <p v-if="primaryImageSource?.license" class="license">
          使用授权：{{ primaryImageSource.license }}
        </p>
        <RatingStars :model-value="displayedRating" :editable="false" size="32" label="平均评分" />
      </div>

      <div class="info-column">
        <h1>{{ landmark.name }}</h1>
        <p class="meta">
          地区：{{ landmark.region?.region_name || '未知' }} · 类别：{{ landmark.category?.category_name || '未知' }}
        </p>
        <p class="location">位置：{{ landmark.location }}</p>
        <p class="description">{{ landmark.description }}</p>

        <div class="rate-box">
          <h2>为该景点评分</h2>
          <p>评分范围 1-5 分，旅迹会即时同步到榜单与洞察。</p>
          <RatingStars v-model="userRating" :editable="true" />
          <button :disabled="!userRating" @click="handleRatingSubmit">提交评分</button>
          <p v-if="successMessage" class="success">{{ successMessage }}</p>
        </div>

        <div class="comment-box">
          <h2>发表评论</h2>
          <p v-if="!isAuthenticated" class="auth-hint">
            请先 <RouterLink to="/auth">登录</RouterLink> 后再发表评论
          </p>
          <template v-else>
            <p>分享您对该景点的看法和体验。</p>
            <div class="comment-form">
              <textarea
                v-model="userComment"
                placeholder="请输入您的评论..."
                rows="4"
                class="comment-input"
              ></textarea>
              <div class="comment-actions">
                <p class="hint">提示：可以同时提交评分和评论，或只提交评论（如果您已评分过）</p>
                <button 
                  :disabled="!userComment.trim() || commentSubmitting" 
                  @click="handleCommentSubmit"
                  class="comment-submit-btn"
                >
                  {{ commentSubmitting ? '提交中...' : '提交评论' }}
                </button>
              </div>
            </div>
          </template>
        </div>

        <div v-if="commentsList.length > 0" class="comments-section">
          <h2>用户评论 ({{ commentsList.length }})</h2>
          <div class="comments-list">
            <div v-for="comment in commentsList" :key="comment.id" class="comment-item">
              <div class="comment-header">
                <div class="comment-user">
                  <span class="user-name">{{ comment.profiles?.username || comment.profiles?.email?.split('@')[0] || '匿名用户' }}</span>
                  <RatingStars 
                    :model-value="comment.user_rating" 
                    :editable="false" 
                    size="16" 
                  />
                </div>
                <span class="comment-date">
                  {{ new Date(comment.updated_at || comment.created_at || comment.rating_date).toLocaleDateString('zh-CN') }}
                </span>
              </div>
              <p class="comment-content">{{ comment.comment }}</p>
            </div>
          </div>
        </div>

        <div v-if="landmark.media?.length" class="media-gallery">
          <h3>图片档案</h3>
          <div class="media-strip">
            <figure v-for="mediaItem in landmark.media" :key="mediaItem.id">
              <img :src="mediaItem.image_url" :alt="mediaItem.source_name" loading="lazy" />
              <figcaption>
                <span>{{ mediaItem.source_name }}</span>
                <small>{{ mediaItem.is_verified ? '已核实' : '待核实' }}</small>
              </figcaption>
            </figure>
          </div>
        </div>
      </div>
    </article>
  </section>
</template>

<style scoped>
.back-link {
  display: inline-flex;
  color: #2563eb;
  margin-bottom: 1rem;
}

.detail-card {
  background-color: #fff;
  border-radius: 1.25rem;
  box-shadow: 0 20px 45px rgba(15, 23, 42, 0.15);
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
  overflow: hidden;
}

.image-column {
  position: relative;
  padding: 1.5rem;
}

.image-column img {
  border-radius: 1rem;
  box-shadow: inset 0 0 0 1px rgba(15, 23, 42, 0.05);
  width: 100%;
  object-fit: cover;
}

.image-source {
  margin: 0.75rem 0 0.25rem;
  color: #475569;
  font-size: 0.9rem;
}

.image-source a {
  color: #2563eb;
  font-weight: 600;
}

.source-badge {
  margin-left: 0.5rem;
  padding: 0.2rem 0.5rem;
  border-radius: 999px;
  font-size: 0.75rem;
  font-weight: 600;
}

.source-badge.verified {
  background: rgba(34, 197, 94, 0.15);
  color: #15803d;
}

.source-badge.pending {
  background: rgba(249, 115, 22, 0.15);
  color: #c2410c;
}

.license {
  margin: 0;
  font-size: 0.8rem;
  color: #94a3b8;
}

.info-column {
  padding: 2rem;
}

.meta,
.location {
  color: #64748b;
  margin-top: 0.5rem;
}

.description {
  margin-top: 1rem;
  line-height: 1.7;
  color: #475569;
}

.rate-box {
  margin-top: 2rem;
  padding: 1.5rem;
  background: #f8fafc;
  border-radius: 1rem;
}

button {
  margin-top: 1rem;
  padding: 0.7rem 1.2rem;
  border-radius: 0.75rem;
  border: none;
  background: #2563eb;
  color: #fff;
  font-weight: 600;
  cursor: pointer;
}

button:disabled {
  background-color: #94a3b8;
  cursor: not-allowed;
}

.media-gallery {
  margin-top: 2rem;
}

.media-strip {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
  gap: 1rem;
  margin-top: 1rem;
}

.media-strip figure {
  margin: 0;
  border-radius: 0.75rem;
  overflow: hidden;
  background: #f8fafc;
  border: 1px solid rgba(148, 163, 184, 0.3);
}

.media-strip img {
  width: 100%;
  height: 120px;
  object-fit: cover;
  display: block;
}

.media-strip figcaption {
  padding: 0.75rem;
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  font-size: 0.85rem;
  color: #475569;
}

.media-strip small {
  color: #94a3b8;
}

.success {
  color: #16a34a;
  margin-top: 0.5rem;
}

.comment-box {
  margin-top: 2rem;
  padding: 1.5rem;
  background: #f8fafc;
  border-radius: 1rem;
}

.auth-hint {
  color: #64748b;
  margin-top: 0.5rem;
}

.auth-hint a {
  color: #2563eb;
  font-weight: 600;
  text-decoration: none;
}

.auth-hint a:hover {
  text-decoration: underline;
}

.comment-form {
  margin-top: 1rem;
}

.comment-input {
  width: 100%;
  padding: 0.75rem;
  border: 1px solid #e2e8f0;
  border-radius: 0.5rem;
  font-family: inherit;
  font-size: 0.9rem;
  resize: vertical;
  min-height: 100px;
}

.comment-input:focus {
  outline: none;
  border-color: #2563eb;
  box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
}

.comment-actions {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: 0.75rem;
}

.hint {
  color: #64748b;
  font-size: 0.85rem;
  margin: 0;
}

.comment-submit-btn {
  padding: 0.6rem 1.2rem;
  border-radius: 0.5rem;
  border: none;
  background: #2563eb;
  color: #fff;
  font-weight: 600;
  cursor: pointer;
  font-size: 0.9rem;
}

.comment-submit-btn:disabled {
  background-color: #94a3b8;
  cursor: not-allowed;
}

.comments-section {
  margin-top: 2rem;
}

.comments-list {
  margin-top: 1rem;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.comment-item {
  padding: 1rem;
  background: #fff;
  border: 1px solid #e2e8f0;
  border-radius: 0.75rem;
}

.comment-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 0.5rem;
}

.comment-user {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.user-name {
  font-weight: 600;
  color: #1e293b;
  font-size: 0.9rem;
}

.comment-date {
  color: #94a3b8;
  font-size: 0.85rem;
}

.comment-content {
  color: #475569;
  line-height: 1.6;
  margin: 0;
  white-space: pre-wrap;
  word-break: break-word;
}
</style>

