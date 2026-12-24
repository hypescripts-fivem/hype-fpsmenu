import { describe, expect, it } from 'vitest'
import { chartPaths, chartScale } from './chart'

describe('chartScale', () => {
  it('matches the design for its own values', () => {
    expect(chartScale([94, 135])).toEqual({ min: 60, max: 150, ticks: [150, 120, 90, 60] })
  })

  it.each([[[22, 41]], [[240]], [[3, 5]], [[]], [[20, 290]]])('fits %j', (values) => {
    const { min, max, ticks } = chartScale(values)
    expect(min).toBeGreaterThanOrEqual(0)
    expect(ticks).toHaveLength(4)
    for (const value of values) {
      expect(value).toBeGreaterThanOrEqual(min)
      expect(value).toBeLessThanOrEqual(max)
    }
  })
})

describe('chartPaths', () => {
  const scale = { min: 60, max: 150, ticks: [] }

  it('draws a full minute from edge to edge', () => {
    const { line, area } = chartPaths(Array(60).fill(150), scale, 760, 158)
    expect(line.startsWith('M0 0')).toBe(true)
    expect(line.endsWith('L760 0')).toBe(true)
    expect(area.endsWith('L760 158L0 158Z')).toBe(true)
  })

  it('keeps a short history on the right', () => {
    expect(chartPaths([60, 60], scale, 590, 100).line).toBe('M580 100L590 100')
  })

  it.each([[[]], [[80]]])('has no broken numbers for %j', (values) => {
    const { line, area } = chartPaths(values, scale, 760, 158)
    expect(line + area).not.toContain('NaN')
  })

  it('cuts values above the scale', () => {
    expect(chartPaths([900, 900], scale, 590, 100).line).toBe('M580 0L590 0')
  })
})
