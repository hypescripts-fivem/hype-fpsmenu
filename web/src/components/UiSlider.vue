<script setup lang="ts">
import { computed } from 'vue'

const model = defineModel<number>({ required: true })
const { min = 0, max = 100, step = 1, text } = defineProps<{
  label: string
  text: string
  min?: number
  max?: number
  step?: number
}>()

const fill = computed(() => `${((model.value - min) / (max - min)) * 100}%`)
</script>

<template>
  <div class="flex items-center gap-[16px]">
    <input
      v-model.number="model"
      type="range"
      :min="min"
      :max="max"
      :step="step"
      :aria-label="label"
      :aria-valuetext="text"
      :style="{ '--fill': fill }"
    />
    <output class="w-[64px] text-right text-[15px] leading-[21px] font-medium tabular-nums">{{ text }}</output>
  </div>
</template>

<style scoped>
input {
  width: 300px;
  height: 18px;
  margin: 0;
  appearance: none;
  background: transparent;
  border-radius: 9px;
  cursor: pointer;
}

input::-webkit-slider-runnable-track {
  height: 6px;
  border-radius: 3px;
  background: linear-gradient(to right, var(--primary) var(--fill), var(--color-track) var(--fill));
}

input::-webkit-slider-thumb {
  width: 18px;
  height: 18px;
  margin-top: -6px;
  appearance: none;
  border-radius: 50%;
  background: var(--color-text);
}
</style>
