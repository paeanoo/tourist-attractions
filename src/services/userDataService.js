import { supabase } from './supabaseClient';

const ensureClient = () => {
  if (!supabase) {
    throw new Error('未检测到远程数据服务配置，请设置 VITE_SUPABASE_URL 与 VITE_SUPABASE_ANON_KEY。');
  }
};

/**
 * 获取当前用户ID
 * @returns {Promise<string|null>}
 */
async function getCurrentUserId() {
  if (!supabase) return null;
  try {
    const { data: { user }, error } = await supabase.auth.getUser();
    if (error || !user) return null;
    return user.id;
  } catch (error) {
    console.error('获取用户ID失败:', error);
    return null;
  }
}

// ============================================================================
// 收藏相关 API
// ============================================================================

/**
 * 获取用户的所有收藏
 * @returns {Promise<number[]>} 收藏的景点ID数组
 */
export async function getUserFavorites() {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) return [];

  try {
    const { data, error } = await supabase
      .from('user_favorites')
      .select('landmark_id')
      .eq('user_id', userId)
      .order('created_at', { ascending: false });

    if (error) throw error;
    return data.map(item => Number(item.landmark_id));
  } catch (error) {
    console.error('获取收藏列表失败:', error);
    return [];
  }
}

/**
 * 添加收藏
 * @param {number} landmarkId - 景点ID
 * @returns {Promise<boolean>}
 */
export async function addFavorite(landmarkId) {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) {
    throw new Error('请先登录');
  }

  try {
    const { error } = await supabase
      .from('user_favorites')
      .insert({
        user_id: userId,
        landmark_id: Number(landmarkId)
      });

    if (error) {
      // 如果是唯一约束错误，说明已经收藏过了
      if (error.code === '23505') {
        return false;
      }
      throw error;
    }
    return true;
  } catch (error) {
    console.error('添加收藏失败:', error);
    throw error;
  }
}

/**
 * 移除收藏
 * @param {number} landmarkId - 景点ID
 * @returns {Promise<boolean>}
 */
export async function removeFavorite(landmarkId) {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) return false;

  try {
    const { error } = await supabase
      .from('user_favorites')
      .delete()
      .eq('user_id', userId)
      .eq('landmark_id', Number(landmarkId));

    if (error) throw error;
    return true;
  } catch (error) {
    console.error('移除收藏失败:', error);
    return false;
  }
}

/**
 * 清空用户的所有收藏
 * @returns {Promise<boolean>}
 */
export async function clearAllFavorites() {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) return false;

  try {
    const { error } = await supabase
      .from('user_favorites')
      .delete()
      .eq('user_id', userId);

    if (error) throw error;
    return true;
  } catch (error) {
    console.error('清空收藏失败:', error);
    return false;
  }
}

// ============================================================================
// 对比相关 API
// ============================================================================

/**
 * 获取用户的所有对比项
 * @returns {Promise<number[]>} 对比的景点ID数组
 */
export async function getUserCompareList() {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) return [];

  try {
    const { data, error } = await supabase
      .from('user_compare')
      .select('landmark_id')
      .eq('user_id', userId)
      .order('created_at', { ascending: false });

    if (error) throw error;
    return data.map(item => Number(item.landmark_id));
  } catch (error) {
    console.error('获取对比列表失败:', error);
    return [];
  }
}

/**
 * 添加对比项
 * @param {number} landmarkId - 景点ID
 * @returns {Promise<{success: boolean, error?: string}>}
 */
export async function addToCompare(landmarkId) {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) {
    return { success: false, error: '请先登录' };
  }

  try {
    const { error } = await supabase
      .from('user_compare')
      .insert({
        user_id: userId,
        landmark_id: Number(landmarkId)
      });

    if (error) {
      // 如果是唯一约束错误，说明已经在对比列表中了
      if (error.code === '23505') {
        return { success: false, error: '已在对比列表中' };
      }
      // 如果是触发器抛出的错误（超过5个），返回错误信息
      if (error.message && error.message.includes('对比列表已满')) {
        return { success: false, error: error.message };
      }
      throw error;
    }
    return { success: true };
  } catch (error) {
    console.error('添加对比失败:', error);
    return { success: false, error: error.message || '添加失败' };
  }
}

/**
 * 移除对比项
 * @param {number} landmarkId - 景点ID
 * @returns {Promise<boolean>}
 */
export async function removeFromCompare(landmarkId) {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) return false;

  try {
    const { error } = await supabase
      .from('user_compare')
      .delete()
      .eq('user_id', userId)
      .eq('landmark_id', Number(landmarkId));

    if (error) throw error;
    return true;
  } catch (error) {
    console.error('移除对比失败:', error);
    return false;
  }
}

/**
 * 清空用户的所有对比项
 * @returns {Promise<boolean>}
 */
export async function clearAllCompare() {
  ensureClient();
  const userId = await getCurrentUserId();
  if (!userId) return false;

  try {
    const { error } = await supabase
      .from('user_compare')
      .delete()
      .eq('user_id', userId);

    if (error) throw error;
    return true;
  } catch (error) {
    console.error('清空对比列表失败:', error);
    return false;
  }
}

