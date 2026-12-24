import { describe, expect, it } from 'vitest'
import { contrast, resolvePrimary } from './color'

describe('resolvePrimary', () => {
  it('keeps the design yellow with dark text', () => {
    expect(resolvePrimary('#FFD65C')).toEqual({ primary: '#FFD65C', onPrimary: '#111114', primaryText: '#FFD65C' })
  })

  it('puts white text on a dark color and lightens it where it is text', () => {
    const { onPrimary, primaryText } = resolvePrimary('#1E3A8A')
    expect(onPrimary).toBe('#FFFFFF')
    expect(contrast(primaryText, '#1B1B1F')).toBeGreaterThanOrEqual(4.5)
  })

  it.each(['kirmizi', '', '#12', undefined])('falls back to the default for %s', (value) => {
    expect(resolvePrimary(value).primary).toBe('#FFD65C')
  })
})
