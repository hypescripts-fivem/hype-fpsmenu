import '@fontsource-variable/plus-jakarta-sans'
import { createPinia } from 'pinia'
import { createApp } from 'vue'
import App from './App.vue'
import './style.css'

createApp(App).use(createPinia()).mount('#app')

if (import.meta.env.DEV) void import('./dev/mock').then(({ startPreview }) => startPreview())
