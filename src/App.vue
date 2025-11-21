<script setup>
import { RouterLink, RouterView } from 'vue-router';
import { useAuth } from '@/composables/useAuth';

const { isAuthenticated, userName, logout } = useAuth();

const handleLogout = async () => {
  await logout();
};
</script>

<template>
  <div class="layout">
    <header class="app-header">
      <div class="brand">
        <div class="brand-text">
          <span>旅迹</span>
          <small>中国旅行灵感指南</small>
        </div>
        <div class="brand-pill">
          <span>灵感精选</span>
        </div>
      </div>
      <nav class="nav">
        <RouterLink to="/">首页</RouterLink>
        <RouterLink to="/explore">探索景点</RouterLink>
        <RouterLink to="/insights">数据洞察</RouterLink>
        <RouterLink :to="{ name: 'region', params: { regionId: 1 } }">地区精选</RouterLink>
        <div v-if="isAuthenticated" class="user-menu">
          <span class="user-name">{{ userName }}</span>
          <button @click="handleLogout" class="btn-logout">登出</button>
        </div>
        <div v-else class="auth-buttons">
          <RouterLink to="/auth" class="btn-auth btn-login">登录</RouterLink>
          <RouterLink to="/auth" class="btn-auth btn-register">注册</RouterLink>
        </div>
      </nav>
    </header>

    <main class="page-container">
      <RouterView />
    </main>

    <footer class="app-footer">
      <p>灵感每日更新 · 发掘旅途亮点</p>
    </footer>
  </div>
</template>

<style scoped>
.layout {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

.app-header {
  background: linear-gradient(120deg, #fff4de 0%, #ffffff 70%);
  color: #0f172a;
  padding: 1.5rem 2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1.5rem;
  box-shadow: 0 18px 35px rgba(15, 23, 42, 0.08);
  border-bottom: 1px solid rgba(15, 23, 42, 0.05);
}

.brand {
  display: flex;
  align-items: center;
  gap: 1.25rem;
}

.brand-text {
  display: flex;
  flex-direction: column;
  line-height: 1.2;
}

.brand-text span {
  font-weight: 700;
  font-size: 1.45rem;
  letter-spacing: 0.08rem;
  color: #1f2937;
}

.brand-text small {
  font-size: 0.9rem;
  font-weight: 400;
  color: #b45309;
}

.brand-pill {
  padding: 0.45rem 0.9rem;
  border-radius: 999px;
  background: rgba(244, 180, 84, 0.15);
  border: 1px solid rgba(244, 180, 84, 0.35);
  font-size: 0.85rem;
  font-weight: 600;
  color: #b45309;
  letter-spacing: 0.08em;
}

.nav {
  display: flex;
  gap: 1rem;
  flex-wrap: wrap;
}

.nav a {
  color: #475569;
  font-weight: 600;
  padding: 0.25rem 0.5rem;
  border-radius: 0.5rem;
  transition: background 0.2s ease, color 0.2s ease;
}

.nav a:hover,
.nav :global(.router-link-active),
.nav :global(.router-link-exact-active) {
  color: #b45309;
  background: rgba(244, 180, 84, 0.15);
}

.auth-buttons {
  display: flex;
  gap: 0.5rem;
  margin-left: 1rem;
}

.btn-auth {
  padding: 0.5rem 1rem;
  border-radius: 0.5rem;
  font-weight: 600;
  transition: all 0.2s ease;
  text-decoration: none;
  border: 1px solid transparent;
}

.btn-login {
  color: #475569;
  background: transparent;
}

.btn-login:hover {
  color: #b45309;
  background: rgba(244, 180, 84, 0.15);
}

.btn-register {
  color: #fff;
  background: #f4b454;
  border-color: #f4b454;
}

.btn-register:hover {
  background: #e0a040;
  border-color: #e0a040;
  transform: translateY(-1px);
}

.user-menu {
  display: flex;
  align-items: center;
  gap: 1rem;
  margin-left: 1rem;
  padding-left: 1rem;
  border-left: 1px solid rgba(15, 23, 42, 0.1);
}

.user-name {
  color: #475569;
  font-weight: 600;
  font-size: 0.9rem;
}

.btn-logout {
  padding: 0.5rem 1rem;
  background: transparent;
  border: 1px solid #d1d5db;
  border-radius: 0.5rem;
  color: #475569;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s ease;
  font-size: 0.9rem;
}

.btn-logout:hover {
  background: rgba(244, 180, 84, 0.15);
  border-color: #f4b454;
  color: #b45309;
}

.page-container {
  flex: 1;
  width: 100%;
}

.app-footer {
  text-align: center;
  padding: 1.5rem 0;
  color: #475569;
  font-size: 0.9rem;
}
</style>
