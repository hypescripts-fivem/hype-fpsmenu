<script setup lang="ts">
defineProps<{ title: string; hint: string }>()
</script>

<template>
  <div class="flex h-[62px] min-w-0 flex-1 items-center justify-between rounded-[10px] bg-row px-[18px]">
    <div class="flex flex-col gap-px whitespace-nowrap">
      <span class="text-[15px] leading-[21px] font-medium">{{ title }}</span>
      <span class="text-[13px] leading-[18px] text-faint">{{ hint }}</span>
    </div>
    <slot />
  </div>
</template>
