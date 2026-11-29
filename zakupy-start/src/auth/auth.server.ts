import argon2 from 'argon2'
import { betterAuth } from 'better-auth'
import { prismaAdapter } from 'better-auth/adapters/prisma'
import { tanstackStartCookies } from 'better-auth/tanstack-start'
import { getRequestHeaders } from '@tanstack/react-start/server'
import { prisma } from '../db.server.ts'

export const auth = betterAuth({
  database: prismaAdapter(prisma, { provider: 'sqlite' }),
  emailAndPassword: {
    enabled: true,
    password: {
      hash: (password) => argon2.hash(password),
      verify: ({ hash, password }) => argon2.verify(hash, password),
    },
  },
  // ustawia ciasteczko sesji w odpowiedzi funkcji serwerowej
  plugins: [tanstackStartCookies()],
})

export async function findCurrentUser() {
  const session = await auth.api.getSession({ headers: getRequestHeaders() })
  return session?.user ?? null
}

export async function requireUser() {
  const user = await findCurrentUser()
  if (!user) {
    throw new Error('Zaloguj się')
  }
  return user
}
