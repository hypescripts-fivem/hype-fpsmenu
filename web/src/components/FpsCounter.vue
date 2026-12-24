<script setup lang="ts">
import { computed } from 'vue'
import { useMenu } from '@/stores/menu'

const store = useMenu()
const hasFps = computed(() => store.fps.now > 0)
</script>

<template>
  <div class="flex items-center gap-[12px] rounded-[10px] bg-panel/85 px-[14px] py-[8px] font-medium whitespace-nowrap">
    <div class="flex items-center gap-[6px]">
      <span
        class="text-[22px] leading-[31px] font-semibold"
        :class="hasFps && store.fps.now < store.config.lowFps ? 'text-low' : 'text-text'"
      >
        {{ hasFps ? store.fps.now : '–' }}
      </span>
      <span class="text-[13px] leading-[18px] text-soft">{{ store.t('fps') }}</span>
    </div>
    <span class="h-[20px] w-px bg-track" />
    <div class="flex items-center gap-[6px]">
      <span class="text-[15px] leading-[21px]">{{ store.counter.ping }}</span>
      <span class="text-[13px] leading-[18px] text-soft">{{ store.t('ping') }}</span>
    </div>
  </div>
</template>
