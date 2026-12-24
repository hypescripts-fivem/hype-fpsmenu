<script setup lang="ts">
import { PRESETS, type MenuState } from '@/data/settings'
import { useMenu } from '@/stores/menu'
import UiIcon from './UiIcon.vue'

defineProps<{ state: MenuState }>()
const store = useMenu()
</script>

<template>
  <div role="group" :aria-label="store.t('presets')" class="flex gap-[10px]">
    <button
      v-for="id in PRESETS"
      :key="id"
      type="button"
      :aria-pressed="state.preset === id"
      class="flex h-[72px] flex-1 items-center justify-between rounded-[12px] px-[18px] text-left transition-colors duration-150"
      :class="state.preset === id ? 'bg-primary text-on-primary' : 'bg-row hover:bg-key'"
      @click="store.applyPreset(id)"
    >
      <span class="flex flex-col gap-px">
        <span class="text-[16px] leading-[22px] font-semibold">{{ store.t(id) }}</span>
        <span class="text-[13px] leading-[18px]" :class="state.preset === id ? 'opacity-75' : 'text-faint'">
          {{ state.averages[id] ? store.t('about', { n: state.averages[id] }) : store.t(`${id}Hint`) }}
        </span>
      </span>
      <UiIcon v-if="state.preset === id" name="check" :size="22" />
    </button>
  </div>
</template>
