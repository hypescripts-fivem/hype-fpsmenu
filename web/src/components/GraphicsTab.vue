<script setup lang="ts">
import { computed } from 'vue'
import type { Filter, MenuState } from '@/data/settings'
import { useMenu } from '@/stores/menu'
import SettingRow from './SettingRow.vue'
import SwitchRow from './SwitchRow.vue'
import UiChoices from './UiChoices.vue'

const { state } = defineProps<{ state: MenuState }>()
const store = useMenu()

const FILTERS: Filter[] = ['none', 'warm', 'cold', 'movie']
const SWITCHES = ['vehicleDetail', 'characterDetail', 'marks', 'cleanup', 'sunGlare'] as const

const switches = computed(() => SWITCHES.filter((key) => state.supported[key] !== false))
</script>

<template>
  <div v-if="state.supported.filter !== false" class="flex">
    <SettingRow :title="store.t('filter')" :hint="store.t('filterHint')">
      <UiChoices
        :model-value="state.settings.filter"
        :label="store.t('filter')"
        :options="FILTERS.map((value) => ({ value, label: store.t(value) }))"
        @update:model-value="store.set('filter', $event)"
      />
    </SettingRow>
  </div>

  <div class="grid grid-cols-2 gap-[10px]">
    <SwitchRow
      v-for="key in switches"
      :key="key"
      :title="store.t(key)"
      :hint="store.t(`${key}Hint`, { n: state.cleanupMinutes })"
      :model-value="state.settings[key]"
      @update:model-value="store.set(key, $event)"
    />
    <SwitchRow
      :title="store.t('counter')"
      :hint="store.t('counterHint')"
      :model-value="state.counter"
      @update:model-value="store.setCounter($event)"
    />
  </div>
</template>
