import { useEffect, useState } from 'react'
import { api } from '../api.ts'
import { userSchema, type Credentials, type User } from './types.ts'

function useAuthState() {
  const [user, setUser] = useState<User | null>(null)
  const [checking, setChecking] = useState(true)

  // ciasteczka httpOnly nie widac w JS, wiec pytamy serwer
  useEffect(() => {
    async function loadUser() {
      try {
        setUser(await api.get('/auth/me').json(userSchema))
      } catch {
        setUser(null)
      } finally {
        setChecking(false)
      }
    }
    loadUser()
  }, [])

  async function login(credentials: Credentials) {
    const loggedIn = await api
      .post('/auth/login', { json: credentials })
      .json(userSchema)
    setUser(loggedIn)
  }

  // rejestracja nie loguje
  async function register(credentials: Credentials) {
    await api.post('/auth/register', { json: credentials })
    await login(credentials)
  }

  async function logout() {
    await api.post('/auth/logout')
    setUser(null)
  }

  function endSession() {
    setUser(null)
  }

  return { user, checking, login, register, logout, endSession }
}

export default useAuthState
