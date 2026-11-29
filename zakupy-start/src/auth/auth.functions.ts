import { createServerFn } from '@tanstack/react-start'
import { getRequestHeaders } from '@tanstack/react-start/server'
import { credentialsSchema } from './auth.schema.ts'
import { auth, findCurrentUser } from './auth.server.ts'

export const getUser = createServerFn({ method: 'GET' }).handler(async () => {
  return findCurrentUser()
})

export const signUp = createServerFn({ method: 'POST' })
  .validator(credentialsSchema)
  .handler(async ({ data }) => {
    try {
      // Better Auth wymaga nazwy uzytkownika, wiec zapisujemy tam e-mail
      await auth.api.signUpEmail({ body: { ...data, name: data.email } })
    } catch {
      throw new Error('Nie udało się założyć konta, e-mail może być zajęty')
    }
  })

export const signIn = createServerFn({ method: 'POST' })
  .validator(credentialsSchema)
  .handler(async ({ data }) => {
    try {
      await auth.api.signInEmail({ body: data })
    } catch {
      throw new Error('Zły e-mail lub hasło')
    }
  })

export const signOut = createServerFn({ method: 'POST' }).handler(async () => {
  await auth.api.signOut({ headers: getRequestHeaders() })
})
