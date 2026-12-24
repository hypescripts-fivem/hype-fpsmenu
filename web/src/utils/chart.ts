const STEPS = [10, 30, 60, 100]
const SAMPLES = 60

export interface Scale {
  min: number
  max: number
  ticks: number[]
}

export function chartScale(values: number[]): Scale {
  const lowest = values.length ? Math.min(...values) : 60
  const highest = values.length ? Math.max(...values) : 60
  const floor = (step: number) => Math.max(0, Math.floor((lowest - step / 2) / step) * step)

  const step = STEPS.find((size) => floor(size) + 3 * size >= highest) ?? STEPS[STEPS.length - 1]
  const min = floor(step)
  return { min, max: min + 3 * step, ticks: [3, 2, 1, 0].map((index) => min + index * step) }
}

export function chartPaths(values: number[], scale: Scale, width: number, height: number) {
  if (!values.length) return { line: '', area: '' }

  const round = (value: number) => Math.round(value * 10) / 10
  const points = values.slice(-SAMPLES).map((value, index, list) => {
    const x = ((SAMPLES - list.length + index) / (SAMPLES - 1)) * width
    const share = Math.min(Math.max((value - scale.min) / (scale.max - scale.min), 0), 1)
    return [round(x), round(height - share * height)]
  })

  const line = `M${points.map(([x, y]) => `${x} ${y}`).join('L')}`
  return { line, area: `${line}L${points[points.length - 1][0]} ${height}L${points[0][0]} ${height}Z` }
}
