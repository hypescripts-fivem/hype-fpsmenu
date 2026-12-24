<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import FpsCounter from '@/components/FpsCounter.vue'
import FpsMenu from '@/components/FpsMenu.vue'
import LowFpsMessage from '@/components/LowFpsMessage.vue'
import { useMenu } from '@/stores/menu'
import { resolvePrimary } from '@/utils/color'
import { fetchNui } from '@/utils/nui'

const STAGE = { width: 1920, height: 1080 }

const store = useMenu()
const scale = ref(1)

const colors = computed(() => {
  const { primary, onPrimary, primaryText } = resolvePrimary(store.config.primaryColor)
  return { '--primary': primary, '--on-primary': onPrimary, '--primary-text': primaryText }
})

function fit() {
  scale.value = Math.min(window.innerWidth / STAGE.width, window.innerHeight / STAGE.height)
}

function onMessage({ data: message }: MessageEvent) {
  const data = message?.data
  switch (message?.action) {
    case 'init': return store.init(data)
    case 'open': return store.open(data.state, data.fps)
    case 'close': return store.hide()
    case 'fps': return void (store.fps = { ...store.fps, ...data.fps })
    case 'counter': return void (store.counter = data)
    case 'warning': return void (store.warning = { ...store.warning, ...data })
  }
}

function onKeydown(event: KeyboardEvent) {
  if (store.visible && event.key === 'Escape') store.close()
}

onMounted(() => {
  fit()
  window.addEventListener('resize', fit)
  window.addEventListener('message', onMessage)
  window.addEventListener('keydown', onKeydown)
  if (import.meta.env.PROD) void fetchNui('ready')
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', fit)
  window.removeEventListener('message', onMessage)
  window.removeEventListener('keydown', onKeydown)
})
</script>

<template>
  <div class="font-sans text-text" :lang="store.config.lang" :style="colors">
    <div
      class="fixed flex origin-top-right flex-col items-end gap-[13px]"
      :style="{ top: `${32 * scale}px`, right: `${32 * scale}px`, transform: `scale(${scale})` }"
    >
      <FpsCounter v-if="store.counter.visible" />
      <Transition name="fade">
        <LowFpsMessage v-if="store.warning.visible" />
      </Transition>
    </div>

    <Transition name="fade">
      <main v-if="store.visible && store.state" class="fixed inset-0 bg-black/45">
        <div class="absolute top-1/2 left-1/2" :style="{ transform: `translate(-50%, -50%) scale(${scale})` }">
          <FpsMenu :state="store.state" />
        </div>
      </main>
    </Transition>
  </div>
</template>

<style scoped>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 140ms ease-out;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
