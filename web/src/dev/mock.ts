import en from '../../../locales/en.json'
import tr from '../../../locales/tr.json'
import { useMenu } from '@/stores/menu'
import type { FpsSnapshot, MenuState } from '@/data/settings'

export const mockState: MenuState = {
  settings: {
    viewDistance: 60, lights: 70, shadows: 'low', traffic: 50, pedestrians: 50,
    vehicleDetail: true, characterDetail: true, cleanup: true,
    marks: true, sunGlare: false, filter: 'warm',
  },
  preset: 'balanced',
  averages: { best: 95, balanced: 124, most: 170, potato: 190 },
  supported: {},
  cleanupMinutes: 10,
  counter: false,
}

const history = [
  122, 127, 125, 124, 127, 127, 121, 121, 125, 124, 121, 125, 129, 126, 123, 125, 124, 116, 111, 112, 108, 102, 104, 109, 109, 108,
  114, 119, 102, 96, 94, 99, 100, 115, 120, 120, 119, 126, 131, 130, 133, 132, 125, 122, 122, 117, 110, 111, 114, 111, 109, 115, 117,
  112, 111, 114, 104, 133, 121, 124,
]

export const mockFps: FpsSnapshot = { now: 124, average: 117, lowest: 94, history }
export const mockInit = { primaryColor: '#FFD65C', lowFps: 50, lang: 'en', locales: en.ui as Record<string, string> }

export function startPreview() {
  const query = new URLSearchParams(location.search)
  const state = structuredClone(mockState)
  const post = (action: string, data?: unknown) => window.postMessage({ action, data })

  if (query.has('hide')) state.supported = Object.fromEntries(query.get('hide')!.split(',').map((key) => [key, false]))
  if (query.get('tab') === 'graphics') useMenu().tab = 'graphics'

  window.fetch = async (input, init) => {
    const event = String(input).split('/').pop()
    const body = JSON.parse(String(init?.body))
    if (event === 'set') Object.assign(state, { settings: { ...state.settings, [body.key]: body.value }, preset: undefined })
    if (event === 'preset') state.preset = body.id
    if (event === 'counter') state.counter = body.visible
    if (event === 'close') post('close')
    return new Response(JSON.stringify(state))
  }

  post('init', {
    ...mockInit,
    ...(query.get('lang') === 'tr' && { lang: 'tr', locales: tr.ui }),
    ...(query.has('color') && { primaryColor: `#${query.get('color')}` }),
  })

  if (query.get('view') === 'game') {
    post('fps', { fps: { ...mockFps, now: 48 } })
    post('counter', { visible: true, ping: 38 })
    post('warning', { visible: true, acceptKey: 'O', dismissKey: 'U' })
  } else {
    post('open', { state, fps: mockFps })
  }
}
