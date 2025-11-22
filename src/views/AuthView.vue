<template>
  <div class="auth-container">
    <div class="auth-card">
      <div class="auth-header">
        <h1>{{ isLogin ? '登录' : '注册' }}</h1>
        <p>{{ isLogin ? '欢迎回来' : '创建新账户' }}</p>
      </div>

      <form @submit.prevent="handleSubmit" class="auth-form">
        <div v-if="!isLogin" class="form-group">
          <label for="name">姓名（可选）</label>
          <input
            id="name"
            v-model="name"
            type="text"
            placeholder="请输入您的姓名"
            autocomplete="name"
          />
        </div>

        <div class="form-group">
          <label for="email">邮箱</label>
          <input
            id="email"
            v-model="email"
            type="email"
            placeholder="请输入邮箱地址"
            required
            autocomplete="email"
          />
        </div>

        <div class="form-group">
          <label for="password">密码</label>
          <input
            id="password"
            v-model="password"
            type="password"
            placeholder="请输入密码"
            required
            autocomplete="current-password"
            minlength="6"
          />
        </div>

        <div v-if="errorMessage" class="error-message">
          {{ errorMessage }}
        </div>

        <div v-if="successMessage" class="success-message">
          {{ successMessage }}
        </div>

        <button type="submit" class="btn-primary" :disabled="loading">
          {{ loading ? '处理中...' : isLogin ? '登录' : '注册' }}
        </button>
      </form>

      <div class="auth-footer">
        <p>
          {{ isLogin ? '还没有账户？' : '已有账户？' }}
          <button type="button" @click="toggleMode" class="link-button">
            {{ isLogin ? '立即注册' : '立即登录' }}
          </button>
        </p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue';
import { useRouter } from 'vue-router';
import { useAuth } from '@/composables/useAuth';

const router = useRouter();
const { login, register } = useAuth();

const isLogin = ref(true);
const email = ref('');
const password = ref('');
const name = ref('');
const errorMessage = ref('');
const successMessage = ref('');
const loading = ref(false);

const toggleMode = () => {
  isLogin.value = !isLogin.value;
  errorMessage.value = '';
  successMessage.value = '';
};

const handleSubmit = async () => {
  errorMessage.value = '';
  successMessage.value = '';
  loading.value = true;

  try {
    let result;
    if (isLogin.value) {
      result = await login(email.value, password.value);
    } else {
      result = await register(email.value, password.value, name.value);
    }

    if (result.success) {
      if (isLogin.value) {
        // 登录成功，跳转到首页
        successMessage.value = '登录成功！';
        setTimeout(() => {
          router.push('/');
        }, 1000);
      } else {
        // 注册成功
        if (result.needsEmailConfirmation) {
          // 需要邮箱确认
          successMessage.value = '注册成功！我们已向您的邮箱发送确认邮件，请查收并点击确认链接完成注册。';
          // 清空密码和姓名，保留邮箱，切换到登录模式
          password.value = '';
          name.value = '';
          // 延迟切换，让用户看到提示信息
          setTimeout(() => {
            isLogin.value = true;
            errorMessage.value = '';
            successMessage.value = '请先确认邮箱后再登录。确认后，您可以使用上方邮箱地址登录。';
          }, 3000);
        } else {
          // 不需要邮箱确认，直接登录成功
          successMessage.value = '注册成功！';
          setTimeout(() => {
            router.push('/');
          }, 1000);
        }
      }
    } else {
      errorMessage.value = result.error || '操作失败，请重试';
    }
  } catch (error) {
    errorMessage.value = error.message || '发生未知错误';
  } finally {
    loading.value = false;
  }
};
</script>

<style scoped>
.auth-container {
  min-height: calc(100vh - 200px);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
}

.auth-card {
  width: 100%;
  max-width: 420px;
  background: white;
  border-radius: 1rem;
  padding: 2.5rem;
  box-shadow: 0 10px 40px rgba(15, 23, 42, 0.1);
  border: 1px solid rgba(15, 23, 42, 0.05);
}

.auth-header {
  text-align: center;
  margin-bottom: 2rem;
}

.auth-header h1 {
  font-size: 2rem;
  font-weight: 700;
  color: #1f2937;
  margin: 0 0 0.5rem;
}

.auth-header p {
  color: #6b7280;
  margin: 0;
}

.auth-form {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.form-group label {
  font-weight: 600;
  color: #374151;
  font-size: 0.9rem;
}

.form-group input {
  padding: 0.75rem 1rem;
  border: 1px solid #d1d5db;
  border-radius: 0.5rem;
  font-size: 1rem;
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
}

.form-group input:focus {
  outline: none;
  border-color: #f4b454;
  box-shadow: 0 0 0 3px rgba(244, 180, 84, 0.1);
}

.btn-primary {
  padding: 0.875rem 1.5rem;
  background: #f4b454;
  color: #1f2937;
  border: none;
  border-radius: 0.5rem;
  font-weight: 600;
  font-size: 1rem;
  cursor: pointer;
  transition: background 0.2s ease, transform 0.2s ease;
  margin-top: 0.5rem;
}

.btn-primary:hover:not(:disabled) {
  background: #e0a040;
  transform: translateY(-1px);
}

.btn-primary:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.error-message {
  padding: 0.75rem 1rem;
  background: #fee2e2;
  color: #dc2626;
  border-radius: 0.5rem;
  font-size: 0.9rem;
  text-align: center;
}

.success-message {
  padding: 0.75rem 1rem;
  background: #d1fae5;
  color: #059669;
  border-radius: 0.5rem;
  font-size: 0.9rem;
  text-align: center;
}

.auth-footer {
  margin-top: 1.5rem;
  text-align: center;
  color: #6b7280;
  font-size: 0.9rem;
}

.link-button {
  background: none;
  border: none;
  color: #f4b454;
  font-weight: 600;
  cursor: pointer;
  text-decoration: underline;
  padding: 0;
  margin-left: 0.25rem;
}

.link-button:hover {
  color: #e0a040;
}
</style>


