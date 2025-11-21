import { createRouter, createWebHistory } from 'vue-router';

import HomeView from '../views/HomeView.vue';
import ExploreView from '../views/ExploreView.vue';
import InsightsView from '../views/InsightsView.vue';
import LandmarkDetailView from '../views/LandmarkDetailView.vue';
import RegionView from '../views/RegionView.vue';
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
    path: '/region/:regionId',
    name: 'region',
    component: RegionView,
    props: true,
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

export default router;




