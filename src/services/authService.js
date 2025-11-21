import { supabase } from './supabaseClient';

const ensureClient = () => {
  if (!supabase) {
    throw new Error('未检测到远程数据服务配置，请设置 VITE_SUPABASE_URL 与 VITE_SUPABASE_ANON_KEY。');
  }
};

/**
 * 用户注册
 * @param {string} email - 用户邮箱
 * @param {string} password - 用户密码
 * @param {string} name - 用户姓名（可选）
 * @returns {Promise<{user: object, session: object}>}
 */
export async function signUp(email, password, name = '') {
  ensureClient();
  
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: {
      data: {
        name: name || email.split('@')[0],
      },
    },
  });

  if (error) throw error;
  return data;
}

/**
 * 用户登录
 * @param {string} email - 用户邮箱
 * @param {string} password - 用户密码
 * @returns {Promise<{user: object, session: object}>}
 */
export async function signIn(email, password) {
  ensureClient();
  
  const { data, error } = await supabase.auth.signInWithPassword({
    email,
    password,
  });

  if (error) throw error;
  return data;
}

/**
 * 用户登出
 * @returns {Promise<void>}
 */
export async function signOut() {
  ensureClient();
  
  const { error } = await supabase.auth.signOut();
  if (error) throw error;
}

/**
 * 获取当前登录用户
 * @returns {Promise<object|null>}
 */
export async function getCurrentUser() {
  if (!supabase) {
    console.warn('Supabase 客户端未初始化，无法获取用户信息');
    return null;
  }
  
  try {
    const { data: { user }, error } = await supabase.auth.getUser();
    if (error) {
      console.error('获取用户信息失败:', error);
      return null;
    }
    return user;
  } catch (error) {
    console.error('获取用户信息异常:', error);
    return null;
  }
}

/**
 * 获取当前会话
 * @returns {Promise<object|null>}
 */
export async function getCurrentSession() {
  ensureClient();
  
  const { data: { session }, error } = await supabase.auth.getSession();
  if (error) throw error;
  return session;
}

/**
 * 监听认证状态变化
 * @param {Function} callback - 状态变化回调函数
 * @returns {Function} 取消监听的函数
 */
export function onAuthStateChange(callback) {
  if (!supabase) {
    console.warn('Supabase 客户端未初始化，无法监听认证状态');
    // 返回一个模拟的订阅对象
    return {
      data: {
        subscription: {
          unsubscribe: () => {}
        }
      }
    };
  }
  
  return supabase.auth.onAuthStateChange((event, session) => {
    callback(event, session);
  });
}


