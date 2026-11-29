import { auth } from '../src/auth/auth.server.ts'
import { prisma } from '../src/db.server.ts'

// usuniecie uzytkownikow usuwa tez ich produkty, konta i sesje (onDelete: Cascade)
await prisma.user.deleteMany()
const { user } = await auth.api.signUpEmail({
  body: {
    email: 'ala@example.com',
    password: 'haslo1234',
    name: 'ala@example.com',
  },
})
await prisma.item.createMany({
  data: [
    { name: 'Mleko', userId: user.id },
    { name: 'Chleb', bought: true, userId: user.id },
    { name: 'Jajka', userId: user.id },
  ],
})
// signUpEmail od razu loguje, a seed nie potrzebuje sesji
await prisma.session.deleteMany()
console.log('Dane startowe: ala@example.com / haslo1234, 3 produkty')
