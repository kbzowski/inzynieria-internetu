import { createContext, use } from 'react'
import type useAuthState from './useAuthState.ts'

type Auth = ReturnType<typeof useAuthState>

export const AuthContext = createContext<Auth | null>(null)

export function useAuth() {
  const auth = use(AuthContext)
  if (auth === null) {
    throw new Error('useAuth dziala tylko wewnatrz AuthContext')
  }
  return auth
}
