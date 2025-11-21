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
  const averageFromRatings =
    ratings.length > 0
      ? Number(
          (
            ratings.reduce((sum, item) => sum + (item.user_rating ?? 0), 0) / ratings.length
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
  
  // 在客户端进行排序：优先按 updated_at，其次按 created_at
  if (ratingsData && ratingsData.length > 0) {
    ratingsData.sort((a, b) => {
      const dateA = new Date(a.updated_at || a.created_at || a.rating_date || 0);
      const dateB = new Date(b.updated_at || b.created_at || b.rating_date || 0);
      return dateB - dateA; // 降序排列
    });
  }

  if (ratingsError) {
    console.error('获取评分失败:', ratingsError);
    // 如果获取评分失败，继续返回景点信息，只是没有评分数据
    landmarkData.ratings = [];
  } else {
    // 获取所有用户 ID
    const userIds = [...new Set(ratingsData.map(r => r.user_id).filter(Boolean))];
    
    console.log('评分记录中的用户 ID:', userIds);
    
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
        console.log('获取到的用户资料:', profilesData);
        profilesMap = profilesData.reduce((acc, profile) => {
          acc[profile.id] = profile;
          return acc;
        }, {});
        
        // 检查是否有用户 ID 没有对应的 profiles 记录
        const missingUserIds = userIds.filter(id => !profilesMap[id]);
        if (missingUserIds.length > 0) {
          console.warn('以下用户 ID 在 profiles 表中没有记录:', missingUserIds);
        }
      }
    }
    
    // 合并评分和用户信息
    landmarkData.ratings = ratingsData.map(rating => {
      const profile = profilesMap[rating.user_id];
      if (!profile && rating.user_id) {
        console.warn(`用户 ID ${rating.user_id} 没有对应的 profiles 记录`);
      }
      return {
        ...rating,
        profiles: profile || null
      };
    });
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
  
  const payload = {
    landmark_id: landmarkId,
    user_id: user.id,
    user_rating: rating,
    rating_date: new Date().toISOString(),
  };
  
  // 使用 upsert 来处理用户可能已经评分过的情况（更新而不是插入）
  const { error } = await supabase
    .from('ratings')
    .upsert(payload, { onConflict: 'landmark_id,user_id' });
    
  if (error) throw error;
  return true;
}

export async function submitComment(landmarkId, comment, rating = null) {
  ensureClient();
  
  // 获取当前登录用户
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    throw new Error('请先登录后再提交评论');
  }
  
  // 检查用户是否已经对该景点评分
  const { data: existingRating, error: checkError } = await supabase
    .from('ratings')
    .select('id, user_rating')
    .eq('landmark_id', landmarkId)
    .eq('user_id', user.id)
    .single();
    
  if (checkError && checkError.code !== 'PGRST116') { // PGRST116 表示没有找到记录
    throw checkError;
  }
  
  if (existingRating) {
    // 如果已有评分，更新评论（如果提供了新评分，也更新评分）
    const updateData = { 
      comment, 
      updated_at: new Date().toISOString() 
    };
    if (rating !== null) {
      updateData.user_rating = rating;
    }
    
    const { error: updateError } = await supabase
      .from('ratings')
      .update(updateData)
      .eq('id', existingRating.id);
      
    if (updateError) {
      console.error('更新评论失败:', updateError);
      throw new Error(updateError.message || '更新评论失败，请检查数据库表结构是否正确');
    }
    
    // 验证更新是否成功
    const { data: verifyData, error: verifyError } = await supabase
      .from('ratings')
      .select('id, comment, updated_at')
      .eq('id', existingRating.id)
      .single();
      
    if (verifyError) {
      console.error('验证更新失败:', verifyError);
    } else {
      console.log('评论更新成功:', verifyData);
    }
  } else {
    // 如果没有评分记录，需要同时提供评分（因为数据库要求 user_rating 不能为 null）
    if (rating === null) {
      throw new Error('请先为该景点评分后再提交评论');
    }
    
    const payload = {
      landmark_id: landmarkId,
      user_id: user.id,
      user_rating: rating,
      comment: comment,
      rating_date: new Date().toISOString(),
    };
    
    const { error: insertError } = await supabase.from('ratings').insert(payload);
    if (insertError) {
      console.error('插入评论失败:', insertError);
      throw new Error(insertError.message || '提交评论失败，请检查数据库表结构是否正确');
    }
    
    // 验证插入是否成功
    const { data: verifyData, error: verifyError } = await supabase
      .from('ratings')
      .select('id, comment, created_at')
      .eq('landmark_id', landmarkId)
      .eq('user_id', user.id)
      .single();
      
    if (verifyError) {
      console.error('验证插入失败:', verifyError);
    } else {
      console.log('评论插入成功:', verifyData);
    }
  }
  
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




