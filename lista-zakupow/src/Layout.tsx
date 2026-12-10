import { NavLink, Outlet } from 'react-router'
import { useAuth } from './auth/AuthContext.ts'

function Layout() {
  const { user, logout } = useAuth()

  return (
    <main>
      <h1>Lista zakupów</h1>
      <nav>
        {/* end: link jest aktywny tylko pod samym /, a nie pod kazdym adresem */}
        <NavLink to="/" end>
          Lista
        </NavLink>
        {user === null ? (
          <>
            <NavLink to="/login">Logowanie</NavLink>
            <NavLink to="/register">Nowe konto</NavLink>
          </>
        ) : (
          <>
            <span>Zalogowano jako {user.email}</span>
            <button onClick={logout}>Wyloguj</button>
          </>
        )}
      </nav>
      {/* tu trafia strona pasujaca do adresu */}
      <Outlet />
    </main>
  )
}

export default Layout
