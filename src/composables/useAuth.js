import { ref, computed, onMounted, onUnmounted } from 'vue';
import { useRouter } from 'vue-router';
import { signIn, signUp, signOut, getCurrentUser, onAuthStateChange } from '@/services/authService';

export function useAuth() {
  const router = useRouter();
  const user = ref(null);
  const loading = ref(true);
  let authListener = null;

  // 初始化用户状态
  const initAuth = async () => {
    try {
      loading.value = true;
      user.value = await getCurrentUser();
    } catch (error) {
      console.error('获取用户信息失败:', error);
      user.value = null;
    } finally {
      loading.value = false;
    }
  };

  // 监听认证状态变化
  const setupAuthListener = () => {
    authListener = onAuthStateChange(async (event, session) => {
      if (event === 'SIGNED_IN' || event === 'TOKEN_REFRESHED') {
        user.value = session?.user || null;
      } else if (event === 'SIGNED_OUT') {
        user.value = null;
      }
    });
  };

  // 登录
  const login = async (email, password) => {
    try {
      const { user: loggedInUser } = await signIn(email, password);
      user.value = loggedInUser;
      return { success: true, user: loggedInUser };
    } catch (error) {
      return { success: false, error: error.message };
    }
  };

  // 注册
  const register = async (email, password, name = '') => {
    try {
      const { user: newUser, session } = await signUp(email, password, name);
      // 如果 session 为 null，说明需要邮箱确认
      const needsEmailConfirmation = !session;
      // 只有在有 session 的情况下才设置 user（已自动登录）
      if (session) {
        user.value = newUser;
      }
      return { 
        success: true, 
        user: newUser, 
        needsEmailConfirmation 
      };
    } catch (error) {
      return { success: false, error: error.message };
    }
  };

  // 登出
  const logout = async () => {
    try {
      await signOut();
      user.value = null;
      router.push('/');
      return { success: true };
    } catch (error) {
      return { success: false, error: error.message };
    }
  };

  // 计算属性
  const isAuthenticated = computed(() => !!user.value);
  const userEmail = computed(() => user.value?.email || '');
  const userName = computed(() => user.value?.user_metadata?.name || userEmail.value?.split('@')[0] || '用户');

  // 组件挂载时初始化
  onMounted(() => {
    initAuth();
    setupAuthListener();
  });

  // 组件卸载时清理
  onUnmounted(() => {
    if (authListener && authListener.data && authListener.data.subscription) {
      authListener.data.subscription.unsubscribe();
    }
  });

  return {
    user,
    loading,
    isAuthenticated,
    userEmail,
    userName,
    login,
    register,
    logout,
    initAuth,
  };
}


