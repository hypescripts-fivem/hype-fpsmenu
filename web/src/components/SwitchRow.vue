<script setup lang="ts">
import SettingRow from './SettingRow.vue'
import UiSwitch from './UiSwitch.vue'

const model = defineModel<boolean>({ required: true })
defineProps<{ title: string; hint: string }>()
</script>

<template>
  <SettingRow :title="title" :hint="hint">
    <UiSwitch v-model="model" :label="title" />
  </SettingRow>
</template>
