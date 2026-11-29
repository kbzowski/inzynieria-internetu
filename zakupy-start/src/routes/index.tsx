import { createFileRoute } from '@tanstack/react-router'
import { getItems } from '../items/items.functions.ts'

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
