import { createApp } from 'vue';
import App from './App.vue';
import router from './router';
import './assets/main.css';

// 全局错误处理
window.addEventListener('error', (event) => {
  console.error('全局错误:', event.error);
  // 确保错误不会导致页面完全空白
});

window.addEventListener('unhandledrejection', (event) => {
  console.error('未处理的 Promise 拒绝:', event.reason);
  event.preventDefault(); // 防止默认的错误处理
});

const app = createApp(App);

// 全局错误处理配置
app.config.errorHandler = (err, instance, info) => {
  console.error('Vue 错误:', err);
  console.error('错误信息:', info);
  console.error('组件实例:', instance);
};

app.use(router);

// 确保挂载成功
try {
  app.mount('#app');
  console.log('应用已成功挂载');
} catch (error) {
  console.error('应用挂载失败:', error);
  // 显示错误信息
  document.getElementById('app').innerHTML = `
    <div style="padding: 2rem; text-align: center; font-family: sans-serif;">
      <h1 style="color: #dc2626;">应用启动失败</h1>
      <p style="color: #6b7280;">错误: ${error.message}</p>
      <p style="color: #6b7280; font-size: 0.875rem; margin-top: 1rem;">请检查浏览器控制台获取更多信息</p>
    </div>
  `;
}
