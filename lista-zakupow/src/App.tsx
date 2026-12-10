import { Route, Routes } from 'react-router'
import Layout from './Layout.tsx'
import LoginPage from './auth/LoginPage.tsx'
import ShoppingList from './items/ShoppingList.tsx'
import NotFoundPage from './NotFoundPage.tsx'

function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<ShoppingList />} />
        <Route path="login" element={<LoginPage />} />
        <Route path="*" element={<NotFoundPage />} />
      </Route>
    </Routes>
  )
}

export default App
