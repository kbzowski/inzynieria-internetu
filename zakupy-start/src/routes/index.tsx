import { createFileRoute } from '@tanstack/react-router'
import { createServerFn } from '@tanstack/react-start'

const getItems = createServerFn({ method: 'GET' }).handler(async () => {
  console.log('getItems wywolane na serwerze')
  return [
    { id: 1, name: 'Mleko', bought: false },
    { id: 2, name: 'Chleb', bought: true },
  ]
})

export const Route = createFileRoute('/')({
  loader: () => getItems(),
  component: ShoppingList,
})

function ShoppingList() {
  const items = Route.useLoaderData()

  return (
    <>
      <h1>Do kupienia</h1>
      <ul>
        {items.map((item) => (
          <li key={item.id}>{item.name}</li>
        ))}
      </ul>
    </>
  )
}
