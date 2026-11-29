import { auth } from '../src/auth/auth.server.ts'
import { prisma } from '../src/db.server.ts'

// usuniecie uzytkownikow usuwa tez ich konta i sesje (onDelete: Cascade)
await prisma.user.deleteMany()
await prisma.item.deleteMany()
await auth.api.signUpEmail({
  body: {
    email: 'ala@example.com',
    password: 'haslo1234',
    name: 'ala@example.com',
  },
})
// signUpEmail od razu loguje, a seed nie potrzebuje sesji
await prisma.session.deleteMany()
await prisma.item.createMany({
  data: [{ name: 'Mleko' }, { name: 'Chleb', bought: true }, { name: 'Jajka' }],
})
console.log('Dane startowe: ala@example.com / haslo1234, 3 produkty')
