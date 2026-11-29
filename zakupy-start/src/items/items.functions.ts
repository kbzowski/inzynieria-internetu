import { createServerFn } from '@tanstack/react-start'
import { prisma } from '../db.server.ts'

export const getItems = createServerFn({ method: 'GET' }).handler(async () => {
  return prisma.item.findMany({ orderBy: { id: 'asc' } })
})
