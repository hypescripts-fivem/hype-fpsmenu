export type PresetId = 'best' | 'balanced' | 'most' | 'potato'
export type Filter = 'none' | 'warm' | 'cold' | 'movie'
export type Shadows = 'off' | 'low' | 'high'

export interface Settings {
  viewDistance: number
  lights: number
  shadows: Shadows
  traffic: number
  pedestrians: number
  vehicleDetail: boolean
  characterDetail: boolean
  cleanup: boolean
  marks: boolean
  sunGlare: boolean
  filter: Filter
}

export type SettingKey = keyof Settings

export interface MenuState {
  settings: Settings
  preset?: PresetId
  averages: Partial<Record<PresetId, number>>
  supported: Partial<Record<SettingKey, boolean>>
  cleanupMinutes: number
  counter: boolean
}

export interface FpsSnapshot {
  now: number
  average: number
  lowest: number
  history: number[]
}

export const PRESETS: PresetId[] = ['best', 'balanced', 'most', 'potato']
