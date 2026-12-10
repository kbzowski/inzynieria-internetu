import type { ReactNode } from 'react'
import { Navigate } from 'react-router'
import { useAuth } from './AuthContext.ts'

type ProtectedRouteProps = {
  children: ReactNode
}

function ProtectedRoute({ children }: ProtectedRouteProps) {
  const { user } = useAuth()
  if (user === null) {
    // replace: Wstecz nie wraca na adres, ktory znow by tu przekierowal
    return <Navigate to="/login" replace />
  }
  return children
}

export default ProtectedRoute
