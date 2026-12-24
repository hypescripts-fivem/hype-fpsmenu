<script setup lang="ts">
import type { MenuState, Shadows } from '@/data/settings'
import { useMenu } from '@/stores/menu'
import PresetPicker from './PresetPicker.vue'
import SettingRow from './SettingRow.vue'
import UiChoices from './UiChoices.vue'
import UiSlider from './UiSlider.vue'

defineProps<{ state: MenuState }>()
const store = useMenu()
const SLIDERS = ['viewDistance', 'lights', 'traffic', 'pedestrians'] as const
const SHADOWS: Shadows[] = ['off', 'low', 'high']
</script>

<template>
  <PresetPicker :state="state" />

  <div v-for="key in SLIDERS" :key="key" class="flex">
    <SettingRow :title="store.t(key)" :hint="store.t(`${key}Hint`)">
      <UiSlider
        :model-value="state.settings[key]"
        :label="store.t(key)"
        :text="`${state.settings[key]}%`"
        @update:model-value="store.set(key, $event)"
      />
    </SettingRow>
  </div>

  <div class="flex">
    <SettingRow :title="store.t('shadows')" :hint="store.t('shadowsHint')">
      <UiChoices
        :model-value="state.settings.shadows"
        :label="store.t('shadows')"
        :options="SHADOWS.map((value) => ({ value, label: store.t(value) }))"
        @update:model-value="store.set('shadows', $event)"
      />
    </SettingRow>
  </div>
</template>
