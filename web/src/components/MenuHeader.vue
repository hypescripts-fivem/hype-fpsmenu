<script setup lang="ts">
import logo from '@/assets/logo.svg'
import { useMenu } from '@/stores/menu'
import UiIcon from './UiIcon.vue'

const store = useMenu()
const tabs = [
  { id: 'performance', icon: 'bolt' },
  { id: 'graphics', icon: 'image' },
] as const
</script>

<template>
  <header class="flex items-center justify-between pl-[4px]">
    <div class="flex items-center gap-[14px]">
      <img :src="logo" alt="" />
      <div>
        <h1 class="text-[18px] leading-[25px] font-semibold">{{ store.t('title') }}</h1>
        <p class="text-[13px] leading-[18px] text-faint">{{ store.t('subtitle') }}</p>
      </div>
    </div>

    <div class="flex items-center gap-[10px]">
      <nav class="flex gap-[4px] rounded-[10px] bg-row p-[4px]">
        <button
          v-for="{ id, icon } in tabs"
          :key="id"
          type="button"
          :aria-current="store.tab === id"
          class="flex h-[36px] items-center gap-[8px] rounded-[7px] px-[14px] text-[14px] leading-[20px] transition-colors duration-150"
          :class="store.tab === id ? 'bg-primary font-semibold text-on-primary' : 'font-medium text-soft hover:text-text'"
          @click="store.tab = id"
        >
          <UiIcon :name="icon" :size="16" />
          {{ store.t(id) }}
        </button>
      </nav>
      <button
        type="button"
        :aria-label="store.t('close')"
        class="flex size-[44px] items-center justify-center rounded-[10px] bg-row text-soft transition-colors duration-150 hover:text-text"
        @click="store.close()"
      >
        <UiIcon name="close" :size="20" />
      </button>
    </div>
  </header>
</template>
