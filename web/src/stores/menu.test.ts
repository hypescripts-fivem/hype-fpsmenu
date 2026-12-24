import { createPinia, setActivePinia } from 'pinia'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import type { MenuState } from '@/data/settings'
import { mockFps, mockInit, mockState } from '@/dev/mock'
import { fetchNui } from '@/utils/nui'
import { useMenu } from './menu'

vi.mock('@/utils/nui', () => ({ fetchNui: vi.fn() }))

const send = vi.mocked(fetchNui)

function withSettings(changes: Partial<MenuState['settings']>): MenuState {
  return { ...structuredClone(mockState), settings: { ...mockState.settings, ...changes } }
}

describe('menu store', () => {
  beforeEach(() => {
    vi.useFakeTimers()
    setActivePinia(createPinia())
    send.mockReset()
  })

  afterEach(() => vi.useRealTimers())

  function opened() {
    const store = useMenu()
    store.init(mockInit)
    store.open(structuredClone(mockState), mockFps)
    return store
  }

  it('shows a change right away and takes the answer from the game', async () => {
    const store = opened()
    send.mockResolvedValue({ ...withSettings({ shadows: 'off' }), preset: undefined })
    store.set('shadows', 'off')
    expect(store.state?.settings.shadows).toBe('off')
    await vi.runAllTimersAsync()
    expect(send).toHaveBeenCalledWith('set', { key: 'shadows', value: 'off' })
    expect(store.state?.preset).toBeUndefined()
  })

  it('sends a dragged slider at most every 100 ms, with the last value', async () => {
    const store = opened()
    send.mockImplementation(async (_, data) => withSettings({ traffic: (data as { value: number }).value }))
    for (let value = 36; value <= 60; value++) {
      store.set('traffic', value)
      await vi.advanceTimersByTimeAsync(10)
    }
    await vi.runAllTimersAsync()
    expect(send.mock.calls.length).toBeLessThanOrEqual(4)
    expect(send).toHaveBeenLastCalledWith('set', { key: 'traffic', value: 60 })
    expect(store.state?.settings.traffic).toBe(60)
  })

  it('does not drop a change when another setting follows quickly', async () => {
    const store = opened()
    send.mockResolvedValue(mockState)
    store.set('traffic', 50)
    store.set('traffic', 51)
    store.set('viewDistance', 80)
    await vi.runAllTimersAsync()
    expect(send).toHaveBeenCalledWith('set', { key: 'traffic', value: 51 })
    expect(send).toHaveBeenCalledWith('set', { key: 'viewDistance', value: 80 })
  })

  it('ignores a late answer when there is a newer choice', async () => {
    const store = opened()
    let late = (_: unknown) => {}
    send.mockReturnValueOnce(new Promise((resolve) => (late = resolve)))
    store.set('traffic', 10)
    await vi.advanceTimersByTimeAsync(150)
    send.mockResolvedValue(withSettings({ traffic: 90 }))
    store.set('traffic', 90)
    late(withSettings({ traffic: 10 }))
    await vi.advanceTimersByTimeAsync(0)
    expect(store.state?.settings.traffic).toBe(90)
    await vi.runAllTimersAsync()
    expect(store.state?.settings.traffic).toBe(90)
  })

  it('goes back to the last known state when the game does not answer', async () => {
    const error = vi.spyOn(console, 'error').mockImplementation(() => {})
    const store = opened()
    send.mockRejectedValue(new Error('offline'))
    store.set('marks', false)
    await vi.runAllTimersAsync()
    expect(store.state?.settings.marks).toBe(true)
    error.mockRestore()
  })

  it('switches the counter and takes the answer from the game', async () => {
    const store = opened()
    send.mockResolvedValue({ ...withSettings({}), counter: true })
    store.setCounter(true)
    await vi.runAllTimersAsync()
    expect(send).toHaveBeenCalledWith('counter', { visible: true })
    expect(store.state?.counter).toBe(true)
  })

  it('applies a preset', async () => {
    const store = opened()
    send.mockResolvedValue({ ...withSettings({ traffic: 0 }), preset: 'most' })
    store.applyPreset('most')
    await vi.runAllTimersAsync()
    expect(send).toHaveBeenCalledWith('preset', { id: 'most' })
    expect(store.state?.preset).toBe('most')
  })

  it('fills numbers into texts', () => {
    expect(opened().t('about', { n: 95 })).toBe('About 95 FPS')
  })
})
