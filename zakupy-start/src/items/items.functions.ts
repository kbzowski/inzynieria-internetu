import { createServerFn } from '@tanstack/react-start'
import { requireUser } from '../auth/auth.server.ts'
import { prisma } from '../db.server.ts'
import { itemIdSchema, newItemSchema } from './items.schema.ts'

// kazde zapytanie dotyczy tylko produktow zalogowanego uzytkownika
export const getItems = createServerFn({ method: 'GET' }).handler(async () => {
  const user = await requireUser()
  return prisma.item.findMany({
    where: { userId: user.id },
    orderBy: { id: 'asc' },
    select: { id: true, name: true, bought: true },
  })
})

export const createItem = createServerFn({ method: 'POST' })
  .validator(newItemSchema)
  .handler(async ({ data }) => {
    const user = await requireUser()
    await prisma.item.create({ data: { name: data.name, userId: user.id } })
  })

export const toggleBought = createServerFn({ method: 'POST' })
  .validator(itemIdSchema)
  .handler(async ({ data }) => {
    const user = await requireUser()
    const item = await prisma.item.findFirst({
      where: { id: data.id, userId: user.id },
    })
    if (item) {
      await prisma.item.update({
        where: { id: item.id },
        data: { bought: !item.bought },
      })
    }
  })

export const deleteItem = createServerFn({ method: 'POST' })
  .validator(itemIdSchema)
  .handler(async ({ data }) => {
    const user = await requireUser()
    await prisma.item.deleteMany({ where: { id: data.id, userId: user.id } })
  })
