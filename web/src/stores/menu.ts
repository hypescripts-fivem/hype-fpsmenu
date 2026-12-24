import { defineStore } from 'pinia'
import { ref } from 'vue'
import type { FpsSnapshot, MenuState, PresetId, SettingKey, Settings } from '@/data/settings'
import { fetchNui } from '@/utils/nui'

const SEND_EVERY_MS = 100

export interface InitPayload {
  primaryColor: string
  lowFps: number
  lang: string
  locales: Record<string, string>
}

export const useMenu = defineStore('menu', () => {
  const visible = ref(false)
  const tab = ref<'performance' | 'graphics'>('performance')
  const state = ref<MenuState | null>(null)
  const fps = ref<FpsSnapshot>({ now: 0, average: 0, lowest: 0, history: [] })
  const counter = ref({ visible: false, ping: 0 })
  const warning = ref({ visible: false, acceptKey: '', dismissKey: '' })
  const config = ref<InitPayload>({ primaryColor: '', lowFps: 50, lang: 'en', locales: {} })

  const waiting = new Map<SettingKey, Settings[SettingKey]>()
  let timer: ReturnType<typeof setTimeout> | undefined
  let lastRequest = 0
  let lastAnswer = 0
  let confirmed: MenuState | null = null

  function t(key: string, params: Record<string, string | number> = {}): string {
    const text = config.value.locales[key] ?? key
    return text.replace(/\{(\w+)\}/g, (_, name: string) => String(params[name] ?? ''))
  }

  function init(payload: InitPayload) {
    config.value = payload
  }

  function open(newState: MenuState, snapshot: FpsSnapshot) {
    waiting.clear()
    lastAnswer = ++lastRequest
    confirmed = newState
    state.value = newState
    fps.value = snapshot
    visible.value = true
  }

  function hide() {
    visible.value = false
  }

  async function request(event: string, data: unknown) {
    const id = ++lastRequest
    try {
      const answer = await fetchNui<MenuState>(event, data)
      if (id > lastAnswer) {
        lastAnswer = id
        confirmed = answer
      }
    } catch (error) {
      console.error(`[hype-fpsmenu] ${event} failed`, error)
    }
    if (id === lastRequest && waiting.size === 0) state.value = confirmed
  }

  function flush() {
    const changes = [...waiting]
    waiting.clear()
    for (const [key, value] of changes) void request('set', { key, value })
  }

  function schedule() {
    if (timer) return
    flush()
    timer = setTimeout(() => {
      timer = undefined
      if (waiting.size) schedule()
    }, SEND_EVERY_MS)
  }

  function set<K extends SettingKey>(key: K, value: Settings[K]) {
    if (!state.value) return
    state.value = { ...state.value, settings: { ...state.value.settings, [key]: value } }
    waiting.set(key, value)
    schedule()
  }

  function applyPreset(id: PresetId) {
    flush()
    void request('preset', { id })
  }

  function setCounter(visible: boolean) {
    flush()
    void request('counter', { visible })
  }

  function close() {
    flush()
    void fetchNui('close').catch(() => {})
  }

  return {
    visible, tab, state, fps, counter, warning, config,
    t, init, open, hide, set, applyPreset, setCounter, close,
  }
})
