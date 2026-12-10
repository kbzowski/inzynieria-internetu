import ky, { isHTTPError, isNetworkError } from 'ky'
import { z } from 'zod'

const API_URL = 'http://localhost:3000'

// kilka zadan z 401 naraz czeka na jedno odswiezenie
let refreshing: Promise<boolean> | null = null

function refreshSession() {
  if (refreshing === null) {
    // zwykly ky, bo hook z api czekalby na samego siebie
    refreshing = ky
      .post(`${API_URL}/auth/refresh`, { credentials: 'include' })
      .then(() => true)
      .catch(() => false)
      .finally(() => {
        refreshing = null
      })
  }
  return refreshing
}

export const api = ky.create({
  baseUrl: API_URL,
  // obsluga ciasteczek
  credentials: 'include',
  hooks: {
    afterResponse: [
      async ({ request, response, retryCount }) => {
        // 401 przy logowaniu to zle haslo
        const isLogin = request.url.endsWith('/auth/login')
        if (response.status !== 401 || isLogin || retryCount > 0) {
          return
        }
        if (await refreshSession()) {
          return ky.retry()
        }
      },
    ],
  },
})

// przy bledzie walidacji Nest zwraca tablice komunikatow
const errorSchema = z.object({
  message: z.union([z.string(), z.array(z.string())]),
})

export function errorText(error: unknown) {
  if (isNetworkError(error)) {
    return 'Brak połączenia z serwerem'
  }
  if (isHTTPError(error)) {
    const result = errorSchema.safeParse(error.data)
    if (!result.success) {
      return `Błąd serwera (${error.response.status})`
    }
    const { message } = result.data
    return Array.isArray(message) ? message.join(', ') : message
  }
  return error instanceof Error ? error.message : 'Nieznany błąd'
}
