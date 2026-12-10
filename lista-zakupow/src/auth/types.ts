import { z } from 'zod'

// te same reguly co w zakupy-api
export const credentialsSchema = z.object({
  email: z.email('Podaj poprawny adres e-mail'),
  password: z.string().min(8, 'Hasło musi mieć co najmniej 8 znaków'),
})

export type Credentials = z.infer<typeof credentialsSchema>

export const userSchema = z.object({
  id: z.string(),
  email: z.string(),
})

export type User = z.infer<typeof userSchema>
