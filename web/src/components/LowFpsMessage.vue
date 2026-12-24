<script setup lang="ts">
import { computed } from 'vue'
import { useMenu } from '@/stores/menu'

const store = useMenu()
const actions = computed(() => [
  { key: store.warning.acceptKey, label: store.t('switch') },
  { key: store.warning.dismissKey, label: store.t('notNow') },
])
</script>

<template>
  <div role="status" class="flex w-[340px] flex-col gap-[10px] rounded-[12px] bg-panel/92 p-[16px] text-[13px] leading-[18px]">
    <p class="text-[15px] leading-[21px] font-semibold">{{ store.t('lowTitle') }}</p>
    <p class="text-soft">{{ store.t('lowText') }}</p>
    <div class="flex gap-[18px]">
      <div v-for="action in actions" :key="action.label" class="flex items-center gap-[8px]">
        <kbd class="flex h-[24px] min-w-[24px] items-center justify-center rounded-[5px] bg-key px-[6px] font-sans font-medium">
          {{ action.key }}
        </kbd>
        {{ action.label }}
      </div>
    </div>
  </div>
</template>
