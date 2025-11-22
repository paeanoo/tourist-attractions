import { createRouter, createWebHistory } from 'vue-router';

import HomeView from '../views/HomeView.vue';
import ExploreView from '../views/ExploreView.vue';
import InsightsView from '../views/InsightsView.vue';
import LandmarkDetailView from '../views/LandmarkDetailView.vue';
import CompareView from '../views/CompareView.vue';
import FavoritesView from '../views/FavoritesView.vue';
import AuthView from '../views/AuthView.vue';

const routes = [
  {
    path: '/',
    name: 'home',
    component: HomeView,
  },
  {
    path: '/explore',
    name: 'explore',
    component: ExploreView,
  },
  {
    path: '/insights',
    name: 'insights',
    component: InsightsView,
  },
  {
    path: '/landmark/:id',
    name: 'landmark-detail',
    component: LandmarkDetailView,
    props: true,
  },
  {
    path: '/compare',
    name: 'compare',
    component: CompareView,
  },
  {
    path: '/favorites',
    name: 'favorites',
    component: FavoritesView,
  },
  {
    path: '/auth',
    name: 'auth',
    component: AuthView,
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/',
  },
];

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() {
    return { top: 0 };
  },
});

// 路由错误处理
router.onError((error) => {
  console.error('路由错误:', error);
});

// 导航守卫 - 捕获路由错误
router.beforeEach((to, from, next) => {
  // 确保路由正常进行
  next();
});

export default router;




