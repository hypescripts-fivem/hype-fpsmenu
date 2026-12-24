declare global {
  interface Window {
    GetParentResourceName?: () => string
  }
}

export async function fetchNui<T>(event: string, data: unknown = {}): Promise<T> {
  const resource = window.GetParentResourceName?.() ?? 'hype-fpsmenu'
  const response = await fetch(`https://${resource}/${event}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data),
  })
  return response.json()
}
