<script setup lang="ts">
const model = defineModel<boolean>({ required: true })
defineProps<{ label: string }>()
</script>

<template>
  <button
    type="button"
    role="switch"
    :aria-checked="model"
    :aria-label="label"
    class="h-[24px] w-[44px] shrink-0 rounded-[12px] p-[3px] transition-colors duration-150"
    :class="model ? 'bg-primary' : 'bg-track'"
    @click="model = !model"
  >
    <span
      class="block size-[18px] rounded-full transition duration-150"
      :class="model ? 'translate-x-[20px] bg-on-primary' : 'bg-soft'"
    />
  </button>
</template>
