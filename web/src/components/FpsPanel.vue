<script setup lang="ts">
import { computed } from 'vue'
import { useMenu } from '@/stores/menu'
import { chartPaths, chartScale } from '@/utils/chart'

const { compact } = defineProps<{ compact: boolean }>()

const WIDTH = 760
const LABEL_HEIGHT = 18

const store = useMenu()
const hasFps = computed(() => store.fps.now > 0)
const height = computed(() => (compact ? 118 : 158))
const scale = computed(() => chartScale(store.fps.history))
const paths = computed(() => chartPaths(store.fps.history, scale.value, WIDTH, height.value))

const ticks = computed(() =>
  scale.value.ticks.map((value, index, { length }) => {
    const y = (index / (length - 1)) * height.value
    const top = Math.min(Math.max(y - LABEL_HEIGHT / 2, 0), height.value - LABEL_HEIGHT)
    return { value, y, top }
  }),
)
</script>

<template>
  <section class="flex gap-[28px] rounded-[12px] bg-row p-[20px]" :class="compact ? 'h-[180px]' : 'h-[220px]'">
    <div class="flex w-[210px] flex-col justify-between whitespace-nowrap">
      <div>
        <p
          class="font-semibold text-primary-text"
          :class="compact ? 'text-[56px] leading-[62px]' : 'text-[76px] leading-[84px]'"
        >
          {{ hasFps ? store.fps.now : '–' }}
        </p>
        <p class="text-[15px] leading-[21px] font-medium text-soft">{{ store.t('fpsNow') }}</p>
      </div>
      <dl class="flex gap-[24px]">
        <div v-for="key in ['average', 'lowest'] as const" :key="key">
          <dt class="text-[13px] leading-[18px] text-faint">{{ store.t(key) }}</dt>
          <dd class="text-[18px] leading-[25px] font-medium">{{ hasFps ? store.fps[key] : '–' }}</dd>
        </div>
      </dl>
    </div>

    <div class="relative flex-1 text-[13px] leading-[18px] text-faint" role="img" :aria-label="store.t('chart')">
      <span v-for="tick in ticks" :key="tick.value" class="absolute left-0 w-[30px] text-right" :style="{ top: `${tick.top}px` }">
        {{ tick.value }}
      </span>
      <svg class="absolute top-0 left-[42px] overflow-visible" :width="WIDTH" :height="height" fill="none">
        <defs>
          <linearGradient id="fps-area" x1="0" y1="0" x2="0" y2="1">
            <stop stop-color="var(--primary-text)" stop-opacity="0.35" />
            <stop offset="1" stop-color="var(--primary-text)" stop-opacity="0" />
          </linearGradient>
        </defs>
        <path v-for="tick in ticks" :key="tick.value" :d="`M0 ${tick.y}H${WIDTH}`" stroke="var(--color-line)" />
        <path :d="paths.area" fill="url(#fps-area)" />
        <path :d="paths.line" stroke="var(--primary-text)" stroke-width="2.5" stroke-linejoin="round" />
      </svg>
      <span class="absolute bottom-0 left-[42px] translate-y-px">{{ store.t('minuteAgo') }}</span>
      <span class="absolute right-0 bottom-0 translate-y-px">{{ store.t('now') }}</span>
    </div>
  </section>
</template>
