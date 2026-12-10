import ky, { isHTTPError, isNetworkError } from 'ky'
import { z } from 'zod'

export const api = ky.create({
  baseUrl: 'http://localhost:3000',
  // obsluga ciasteczek
  credentials: 'include',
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
