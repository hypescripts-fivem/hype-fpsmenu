<script setup lang="ts">
import type { MenuState } from '@/data/settings'
import { useMenu } from '@/stores/menu'
import FpsPanel from './FpsPanel.vue'
import GraphicsTab from './GraphicsTab.vue'
import MenuHeader from './MenuHeader.vue'
import PerformanceTab from './PerformanceTab.vue'

defineProps<{ state: MenuState }>()
const store = useMenu()
</script>

<template>
  <div class="flex w-[1120px] flex-col gap-[10px] rounded-[20px] bg-panel/97 p-[20px] shadow-[0_20px_60px_#00000080]">
    <MenuHeader />
    <FpsPanel :compact="store.tab === 'graphics'" />
    <PerformanceTab v-if="store.tab === 'performance'" :state="state" />
    <GraphicsTab v-else :state="state" />
  </div>
</template>
