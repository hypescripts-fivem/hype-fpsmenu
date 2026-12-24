<script setup lang="ts" generic="T extends string">
import { useTemplateRef } from 'vue'

const model = defineModel<T>({ required: true })
const { options } = defineProps<{
  label: string
  options: { value: T; label: string }[]
}>()

const buttons = useTemplateRef('buttons')

function move(offset: number) {
  const index = options.findIndex(({ value }) => value === model.value)
  const next = (index + offset + options.length) % options.length
  model.value = options[next].value
  buttons.value?.[next]?.focus()
}
</script>

<template>
  <div
    role="radiogroup"
    :aria-label="label"
    class="flex gap-[4px] rounded-[8px] bg-panel p-[4px]"
    @keydown.right.prevent="move(1)"
    @keydown.down.prevent="move(1)"
    @keydown.left.prevent="move(-1)"
    @keydown.up.prevent="move(-1)"
  >
    <button
      v-for="option in options"
      :key="option.value"
      ref="buttons"
      type="button"
      role="radio"
      :aria-checked="option.value === model"
      :tabindex="option.value === model ? 0 : -1"
      class="flex h-[32px] items-center rounded-[6px] px-[14px] text-[13px] leading-[18px] transition-colors duration-150"
      :class="option.value === model ? 'bg-primary font-semibold text-on-primary' : 'font-medium text-soft hover:text-text'"
      @click="model = option.value"
    >
      {{ option.label }}
    </button>
  </div>
</template>
