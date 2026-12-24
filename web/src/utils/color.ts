const DEFAULT_PRIMARY = '#FFD65C'
const DARK = '#111114'
const SURFACE = '#1B1B1F'
const LIGHT = '#FFFFFF'
const MIN_TEXT_CONTRAST = 4.5

type Rgb = [number, number, number]

function normalize(hex: string | undefined): string | null {
  const match = /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(hex?.trim() ?? '')
  if (!match) return null
  const digits = match[1].length === 3 ? [...match[1]].map((digit) => digit + digit).join('') : match[1]
  return `#${digits.toUpperCase()}`
}

function toRgb(hex: string): Rgb {
  return [1, 3, 5].map((start) => parseInt(hex.slice(start, start + 2), 16)) as Rgb
}

function luminance(hex: string): number {
  const [r, g, b] = toRgb(hex).map((channel) => {
    const value = channel / 255
    return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4
  })
  return 0.2126 * r + 0.7152 * g + 0.0722 * b
}

export function contrast(a: string, b: string): number {
  const [low, high] = [luminance(a), luminance(b)].sort((x, y) => x - y)
  return (high + 0.05) / (low + 0.05)
}

function lighten(hex: string, amount: number): string {
  const mixed = toRgb(hex).map((channel) => Math.round(channel + (255 - channel) * amount))
  return `#${mixed.map((channel) => channel.toString(16).padStart(2, '0')).join('').toUpperCase()}`
}

export function resolvePrimary(hex: string | undefined) {
  const primary = normalize(hex) ?? DEFAULT_PRIMARY
  const onPrimary = contrast(primary, DARK) >= contrast(primary, LIGHT) ? DARK : LIGHT

  let primaryText = primary
  for (let amount = 0.1; contrast(primaryText, SURFACE) < MIN_TEXT_CONTRAST; amount += 0.1) {
    primaryText = lighten(primary, amount)
  }

  return { primary, onPrimary, primaryText }
}
