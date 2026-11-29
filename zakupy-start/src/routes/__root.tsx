import {
  HeadContent,
  Link,
  Scripts,
  createRootRoute,
  useRouter,
} from '@tanstack/react-router'
import { getUser, signOut } from '../auth/auth.functions.ts'

import appCss from '../styles.css?url'

export const Route = createRootRoute({
  // wynik trafia do kontekstu wszystkich tras potomnych
  beforeLoad: async () => ({ user: await getUser() }),
  head: () => ({
    meta: [
      {
        charSet: 'utf-8',
      },
      {
        name: 'viewport',
        content: 'width=device-width, initial-scale=1',
      },
      {
        title: 'Lista zakupów',
      },
    ],
    links: [
      {
        rel: 'stylesheet',
        href: appCss,
      },
    ],
  }),
  shellComponent: RootDocument,
})

function RootDocument({ children }: { children: React.ReactNode }) {
  const { user } = Route.useRouteContext()
  const router = useRouter()

  async function handleLogout() {
    await signOut()
    await router.navigate({ to: '/login' })
    await router.invalidate()
  }

  return (
    <html lang="pl">
      <head>
        <HeadContent />
      </head>
      <body>
        <nav>
          <Link to="/">Lista zakupów</Link>
          {user && (
            <>
              <span>{user.email}</span>
              <button onClick={handleLogout}>Wyloguj</button>
            </>
          )}
        </nav>
        <main>{children}</main>

        <Scripts />
      </body>
    </html>
  )
}
