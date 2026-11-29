import { z } from 'zod'

export const newItemSchema = z.object({
  name: z
    .string()
    .trim()
    .min(1, 'Wpisz nazwę produktu')
    .max(50, 'Nazwa może mieć najwyżej 50 znaków'),
})

export const itemIdSchema = z.object({ id: z.number() })
