import { Route, Routes } from 'react-router'
import useAuthState from './auth/useAuthState.ts'
import { AuthContext } from './auth/AuthContext.ts'
import Layout from './Layout.tsx'
import GuestRoute from './auth/GuestRoute.tsx'
import ProtectedRoute from './auth/ProtectedRoute.tsx'
import LoginPage from './auth/LoginPage.tsx'
import RegisterPage from './auth/RegisterPage.tsx'
import ShoppingList from './items/ShoppingList.tsx'
import NotFoundPage from './NotFoundPage.tsx'

function App() {
  const auth = useAuthState()

  // inaczej trasy przekieruja, zanim serwer odpowie
  if (auth.checking) {
    return null
  }

  return (
    <AuthContext value={auth}>
      <Routes>
        <Route element={<Layout />}>
          <Route
            index
            element={
              <ProtectedRoute>
                <ShoppingList />
              </ProtectedRoute>
            }
          />
          <Route
            path="login"
            element={
              <GuestRoute>
                <LoginPage />
              </GuestRoute>
            }
          />
          <Route
            path="register"
            element={
              <GuestRoute>
                <RegisterPage />
              </GuestRoute>
            }
          />
          <Route path="*" element={<NotFoundPage />} />
        </Route>
      </Routes>
    </AuthContext>
  )
}

export default App
