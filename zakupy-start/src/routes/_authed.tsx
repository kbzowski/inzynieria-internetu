import { createFileRoute, redirect } from '@tanstack/react-router'

// trasa bez wlasnego adresu: chroni wszystkie trasy w katalogu _authed
export const Route = createFileRoute('/_authed')({
  beforeLoad: ({ context }) => {
    if (!context.user) {
      throw redirect({ to: '/login' })
    }
  },
})
