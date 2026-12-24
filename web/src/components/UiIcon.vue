<script setup lang="ts">
import bolt from '@/assets/icons/bolt.svg'
import check from '@/assets/icons/check.svg'
import close from '@/assets/icons/close.svg'
import image from '@/assets/icons/image.svg'

const ICONS = { bolt, check, close, image }

export type IconName = keyof typeof ICONS

defineProps<{ name: IconName; size: number }>()
</script>

<template>
  <span
    aria-hidden="true"
    class="icon shrink-0 bg-current"
    :style="{ '--icon': `url(&quot;${ICONS[name]}&quot;)`, width: `${size}px`, height: `${size}px` }"
  />
</template>

<style scoped>
.icon {
  -webkit-mask: var(--icon) center / 100% 100% no-repeat;
  mask: var(--icon) center / 100% 100% no-repeat;
}
</style>
