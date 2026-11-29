import { z } from 'zod'

export const credentialsSchema = z.object({
  email: z.email('Niepoprawny e-mail'),
  password: z.string().min(8, 'Hasło musi mieć co najmniej 8 znaków'),
})
