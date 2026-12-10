import type { ReactNode } from 'react'
import { Navigate } from 'react-router'
import { useAuth } from './AuthContext.ts'

type GuestRouteProps = {
  children: ReactNode
}

function GuestRoute({ children }: GuestRouteProps) {
  const { user } = useAuth()
  if (user !== null) {
    return <Navigate to="/" replace />
  }
  return children
}

export default GuestRoute
