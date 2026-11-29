import { createServerFn } from '@tanstack/react-start'
import { prisma } from '../db.server.ts'
import { itemIdSchema, newItemSchema } from './items.schema.ts'

export const getItems = createServerFn({ method: 'GET' }).handler(async () => {
  return prisma.item.findMany({ orderBy: { id: 'asc' } })
})

export const createItem = createServerFn({ method: 'POST' })
  .validator(newItemSchema)
  .handler(async ({ data }) => {
    await prisma.item.create({ data: { name: data.name } })
  })

export const toggleBought = createServerFn({ method: 'POST' })
  .validator(itemIdSchema)
  .handler(async ({ data }) => {
    const item = await prisma.item.findUnique({ where: { id: data.id } })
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
    await prisma.item.delete({ where: { id: data.id } })
  })
