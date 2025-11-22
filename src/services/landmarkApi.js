import { supabase } from './supabaseClient';

const ensureClient = () => {
  if (!supabase) {
    throw new Error('未检测到远程数据服务配置，请设置 VITE_SUPABASE_URL 与 VITE_SUPABASE_ANON_KEY。');
  }
};

const LANDMARK_BASE_FIELDS = `
  id,
  name,
  location,
  description,
  image_url,
  average_rating,
  categories:category_id(id, category_name),
  regions:region_id(id, region_name)
`;

const LANDMARK_MEDIA_FIELDS = `
  id,
  image_url,
  source_name,
  source_url,
  license,
  is_verified,
  captured_at
`;

const normalizeMedia = (media) => {
  if (!media) return [];
  return [...media]
    .filter((item) => !!item?.image_url)
    .map((item) => ({
      ...item,
      is_verified: Boolean(item.is_verified),
    }))
    .sort((a, b) => Number(b.is_verified) - Number(a.is_verified));
};

const pickPrimaryMedia = (media, fallbackUrl) => {
  if (media.length > 0) {
    return media[0];
  }
  if (fallbackUrl) {
    return {
      image_url: fallbackUrl,
      source_name: null,
      source_url: null,
      is_verified: false,
    };
  }
  return null;
};

const normalizeLandmark = (landmark) => {
  if (!landmark) return null;
  const ratings = landmark.ratings ?? [];
  
  // 只使用每个用户的最新评分来计算平均分（去重）
  const userLatestRatings = new Map();
  ratings.forEach((rating) => {
    if (!rating.user_id) return; // 跳过没有 user_id 的记录（旧数据）
    const userId = rating.user_id;
    const ratingDate = new Date(rating.created_at || rating.rating_date || 0);
    
    if (!userLatestRatings.has(userId)) {
      userLatestRatings.set(userId, rating);
    } else {
      const existing = userLatestRatings.get(userId);
      const existingDate = new Date(existing.created_at || existing.rating_date || 0);
      if (ratingDate > existingDate) {
        userLatestRatings.set(userId, rating);
      }
    }
  });
  
  const uniqueRatings = Array.from(userLatestRatings.values());
  const averageFromRatings =
    uniqueRatings.length > 0
      ? Number(
          (
            uniqueRatings.reduce((sum, item) => sum + (item.user_rating ?? 0), 0) / uniqueRatings.length
          ).toFixed(1)
        )
      : null;

  const media = normalizeMedia(landmark.media ?? landmark.landmark_media);
  const primaryMedia = pickPrimaryMedia(media, landmark.image_url);

  return {
    ...landmark,
    region: landmark.regions ?? null,
    category: landmark.categories ?? null,
    computed_average_rating: averageFromRatings ?? landmark.average_rating ?? null,
    media,
    primary_image_url: primaryMedia?.image_url ?? null,
    primary_image_source_name: primaryMedia?.source_name ?? null,
    primary_image_source_url: primaryMedia?.source_url ?? null,
    primary_image_is_verified: primaryMedia?.is_verified ?? false,
    primary_image_license: primaryMedia?.license ?? null,
  };
};

const attachMediaToLandmarks = async (landmarks) => {
  const ids = landmarks.map((item) => item.id).filter(Boolean);
  if (ids.length === 0) return landmarks;

  const { data, error } = await supabase
    .from('landmark_media')
    .select(`landmark_id, ${LANDMARK_MEDIA_FIELDS}`)
    .in('landmark_id', ids);

  if (error) throw error;

  const mediaMap = data.reduce((acc, item) => {
    const current = acc.get(item.landmark_id) ?? [];
    current.push({
      id: item.id,
      image_url: item.image_url,
      source_name: item.source_name,
      source_url: item.source_url,
      license: item.license,
      is_verified: item.is_verified,
      captured_at: item.captured_at,
    });
    acc.set(item.landmark_id, current);
    return acc;
  }, new Map());

  return landmarks.map((landmark) => {
    const media = mediaMap.get(landmark.id) ?? [];
    return {
      ...landmark,
      media,
      landmark_media: media,
    };
  });
};

export async function fetchLandmarks(filters = {}) {
  ensureClient();
  let query = supabase
    .from('landmarks')
    .select(LANDMARK_BASE_FIELDS)
    .order('average_rating', { ascending: false, nullsFirst: false });

  if (filters.regionId) {
    query = query.eq('region_id', filters.regionId);
  }
  if (filters.categoryId) {
    query = query.eq('category_id', filters.categoryId);
  }

  const { data, error } = await query;
  if (error) throw error;

  const enriched = await attachMediaToLandmarks(data ?? []);
  return enriched.map(normalizeLandmark);
}

export async function fetchRegions() {
  ensureClient();
  const { data, error } = await supabase.from('regions').select('id, region_name').order('region_name');
  if (error) throw error;
  return data ?? [];
}

export async function fetchCategories() {
  ensureClient();
  const { data, error } = await supabase.from('categories').select('id, category_name').order('category_name');
  if (error) throw error;
  return data ?? [];
}

export async function fetchLandmarkById(id) {
  ensureClient();
  
  // 先获取景点基本信息
  const { data: landmarkData, error: landmarkError } = await supabase
    .from('landmarks')
    .select(LANDMARK_BASE_FIELDS)
    .eq('id', id)
    .single();

  if (landmarkError) throw landmarkError;
  if (!landmarkData) throw new Error('景点不存在');

  // 单独获取评分和评论，并关联用户信息
  // 注意：获取所有评分记录，包括有评论和没有评论的
  const { data: ratingsData, error: ratingsError } = await supabase
    .from('ratings')
    .select(`
      id,
      user_rating,
      rating_date,
      comment,
      created_at,
      updated_at,
      user_id
    `)
    .eq('landmark_id', id)
    .order('created_at', { ascending: false });
  
  if (ratingsError) {
    console.error('获取评分失败:', ratingsError);
    // 如果获取评分失败，继续返回景点信息，只是没有评分数据
    landmarkData.ratings = [];
  } else if (ratingsData && ratingsData.length > 0) {
    // 实现"一人一物一评"原则：只保留每个用户的最新一条评价
    // 使用 Map 来存储每个用户的最新评价（按 updated_at/created_at 排序）
    const userLatestRatings = new Map();
    
    ratingsData.forEach((rating) => {
      if (!rating.user_id) return; // 跳过没有 user_id 的记录
      
      const userId = rating.user_id;
      const ratingDate = new Date(rating.updated_at || rating.created_at || rating.rating_date || 0);
      
      if (!userLatestRatings.has(userId)) {
        // 如果还没有该用户的记录，直接添加
        userLatestRatings.set(userId, rating);
      } else {
        // 如果已有该用户的记录，比较时间，保留最新的
        const existing = userLatestRatings.get(userId);
        const existingDate = new Date(existing.updated_at || existing.created_at || existing.rating_date || 0);
        if (ratingDate > existingDate) {
          userLatestRatings.set(userId, rating);
        }
      }
    });
    
    // 转换为数组并排序：优先按 updated_at，其次按 created_at
    const uniqueRatings = Array.from(userLatestRatings.values());
    uniqueRatings.sort((a, b) => {
      const dateA = new Date(a.updated_at || a.created_at || a.rating_date || 0);
      const dateB = new Date(b.updated_at || b.created_at || b.rating_date || 0);
      return dateB - dateA; // 降序排列，最新的在前
    });
    
    // 获取所有用户 ID
    const userIds = [...new Set(uniqueRatings.map(r => r.user_id).filter(Boolean))];
    
    // 批量获取用户资料
    let profilesMap = {};
    if (userIds.length > 0) {
      const { data: profilesData, error: profilesError } = await supabase
        .from('profiles')
        .select('id, email, username')
        .in('id', userIds);
      
      if (profilesError) {
        console.error('获取用户资料失败:', profilesError);
      } else if (profilesData) {
        profilesMap = profilesData.reduce((acc, profile) => {
          acc[profile.id] = profile;
          return acc;
        }, {});
      }
    }
    
    // 合并评分和用户信息
    landmarkData.ratings = uniqueRatings.map(rating => {
      const profile = profilesMap[rating.user_id];
      return {
        ...rating,
        profiles: profile || null
      };
    });
  } else {
    landmarkData.ratings = [];
  }

  const [enriched] = await attachMediaToLandmarks([landmarkData]);
  return normalizeLandmark(enriched ?? landmarkData);
}

export async function fetchLandmarksByRegion(regionId) {
  return fetchLandmarks({ regionId });
}

export async function submitRating(landmarkId, rating) {
  ensureClient();
  
  // 获取当前登录用户
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    throw new Error('请先登录后再提交评分');
  }
  
  // 查找用户对该景点的最新评分记录（用于更新评分）
  const { data: existingRatings, error: checkError } = await supabase
    .from('ratings')
    .select('id, user_rating, created_at, rating_date')
    .eq('landmark_id', landmarkId)
    .eq('user_id', user.id)
    .order('created_at', { ascending: false })
    .order('rating_date', { ascending: false })
    .limit(1);
    
  if (checkError) {
    throw checkError;
  }
  
  if (existingRatings && existingRatings.length > 0) {
    // 如果已有评分记录，更新最新的那条记录的评分
    const latestRating = existingRatings[0];
    const { error: updateError } = await supabase
      .from('ratings')
      .update({ 
        user_rating: rating,
        rating_date: new Date().toISOString(),
        updated_at: new Date().toISOString()
      })
      .eq('id', latestRating.id);
      
    if (updateError) throw updateError;
  } else {
    // 如果没有评分记录，插入新记录
    const payload = {
      landmark_id: landmarkId,
      user_id: user.id,
      user_rating: rating,
      rating_date: new Date().toISOString(),
    };
    
    const { error: insertError } = await supabase
      .from('ratings')
      .insert(payload);
      
    if (insertError) throw insertError;
  }
  
  return true;
}

/**
 * 提交评论（已弃用，请使用 submitRatingAndComment）
 * 注意：根据新的需求，不允许只评论不评价，评分是必填项
 * 此函数已修改为要求评分必填，以符合新的业务逻辑
 * @deprecated 请使用 submitRatingAndComment 代替
 */
export async function submitComment(landmarkId, comment, rating = null) {
  ensureClient();
  
  // 验证评分必填：不允许只评论不评价
  if (!rating || rating < 1 || rating > 5) {
    throw new Error('不允许只提交评论而不评分，请同时提供评分和评论。评分是必填项（1-5分）。');
  }
  
  // 获取当前登录用户
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    throw new Error('请先登录后再提交评论');
  }
  
  // 由于评分和评论绑定在一起，直接使用 submitRatingAndComment 的逻辑
  // 这样可以确保"一人一物一评"原则的一致性
  return await submitRatingAndComment(landmarkId, rating, comment);
}

/**
 * 提交评价（评分必填，评论可选）
 * 实现"一人一物一评"原则：如果用户已评价，新评价会覆盖旧评价
 * @param {number} landmarkId - 景点ID
 * @param {number} rating - 评分（必填，1-5）
 * @param {string|null} comment - 评论内容（可选）
 * @returns {Promise<boolean>}
 */
export async function submitRatingAndComment(landmarkId, rating, comment = null) {
  ensureClient();
  
  // 验证评分
  if (!rating || rating < 1 || rating > 5) {
    throw new Error('评分是必填项，且必须在1-5之间');
  }
  
  // 获取当前登录用户
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    throw new Error('请先登录后再提交评价');
  }
  
  // 查找用户对该景点的现有评价记录
  const { data: existingRatings, error: checkError } = await supabase
    .from('ratings')
    .select('id')
    .eq('landmark_id', landmarkId)
    .eq('user_id', user.id)
    .order('created_at', { ascending: false })
    .order('rating_date', { ascending: false })
    .limit(1);
    
  if (checkError && checkError.code !== 'PGRST116') {
    throw checkError;
  }
  
  const now = new Date().toISOString();
  const payload = {
    landmark_id: landmarkId,
    user_id: user.id,
    user_rating: rating,
    rating_date: now,
    updated_at: now,
  };
  
  // 如果提供了评论，添加到payload中；如果没有评论，设置为null或空字符串
  if (comment !== null && comment.trim()) {
    payload.comment = comment.trim();
  } else {
    payload.comment = null;
  }
  
  if (existingRatings && existingRatings.length > 0) {
    // 如果已有评价记录，更新该记录（覆盖旧评价）
    const existingRatingId = existingRatings[0].id;
    const { error: updateError } = await supabase
      .from('ratings')
      .update(payload)
      .eq('id', existingRatingId);
      
    if (updateError) throw updateError;
  } else {
    // 如果没有评价记录，插入新记录
    const { error: insertError } = await supabase
      .from('ratings')
      .insert(payload);
      
    if (insertError) throw insertError;
  }
  
  return true;
}

/**
 * 删除评价
 * 只有评价的所有者才能删除自己的评价
 * @param {number} ratingId - 评价ID
 * @returns {Promise<boolean>}
 */
export async function deleteRating(ratingId) {
  ensureClient();
  
  // 获取当前登录用户
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    throw new Error('请先登录后再删除评价');
  }
  
  // 首先验证该评价是否属于当前用户
  const { data: ratingData, error: fetchError } = await supabase
    .from('ratings')
    .select('id, user_id')
    .eq('id', ratingId)
    .single();
    
  if (fetchError) {
    throw new Error('评价不存在或已被删除');
  }
  
  if (ratingData.user_id !== user.id) {
    throw new Error('您只能删除自己的评价');
  }
  
  // 删除评价
  const { error: deleteError } = await supabase
    .from('ratings')
    .delete()
    .eq('id', ratingId);
    
  if (deleteError) throw deleteError;
  
  return true;
}

// Home page content APIs
export async function fetchHomeHero() {
  ensureClient();
  const { data, error } = await supabase
    .from('home_hero')
    .select('image_url')
    .eq('is_active', true)
    .order('display_order', { ascending: true })
    .limit(1)
    .single();
  if (error) throw error;
  return data?.image_url ?? null;
}

export async function fetchTravelCollections() {
  ensureClient();
  const { data, error } = await supabase
    .from('home_travel_collections')
    .select('title, location, description, tips, image_url')
    .eq('is_active', true)
    .order('display_order', { ascending: true });
  if (error) throw error;
  return (data ?? []).map((item) => ({
    title: item.title,
    location: item.location,
    description: item.description,
    tips: item.tips,
    image: item.image_url,
  }));
}

export async function fetchInspirationGallery() {
  ensureClient();
  const { data, error } = await supabase
    .from('home_inspiration_gallery')
    .select('title, caption, image_url')
    .eq('is_active', true)
    .order('display_order', { ascending: true });
  if (error) throw error;
  return (data ?? []).map((item) => ({
    title: item.title,
    caption: item.caption,
    image: item.image_url,
  }));
}





