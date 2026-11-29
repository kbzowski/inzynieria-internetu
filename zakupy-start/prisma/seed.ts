import { prisma } from '../src/db.server.ts'

await prisma.item.deleteMany()
await prisma.item.createMany({
  data: [{ name: 'Mleko' }, { name: 'Chleb', bought: true }, { name: 'Jajka' }],
})
console.log('Dodano 3 produkty')
