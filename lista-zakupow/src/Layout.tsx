import { NavLink, Outlet } from 'react-router'

function Layout() {
  return (
    <main>
      <h1>Lista zakupów</h1>
      <nav>
        {/* end: link jest aktywny tylko pod samym /, a nie pod kazdym adresem */}
        <NavLink to="/" end>
          Lista
        </NavLink>
        <NavLink to="/login">Logowanie</NavLink>
      </nav>
      {/* tu trafia strona pasujaca do adresu */}
      <Outlet />
    </main>
  )
}

export default Layout
