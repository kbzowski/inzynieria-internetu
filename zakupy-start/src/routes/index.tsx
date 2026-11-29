import { createFileRoute, useRouter } from '@tanstack/react-router'
import { useState, type SubmitEvent } from 'react'
import {
  createItem,
  deleteItem,
  getItems,
  toggleBought,
} from '../items/items.functions.ts'

export const Route = createFileRoute('/')({
  loader: () => getItems(),
  component: ShoppingList,
})

function ShoppingList() {
  const items = Route.useLoaderData()
  const router = useRouter()
  const [name, setName] = useState('')
  const [error, setError] = useState('')

  const left = items.filter((item) => !item.bought).length

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    try {
      await createItem({ data: { name } })
      setName('')
      setError('')
      // po zmianie w bazie loader pobiera liste od nowa
      await router.invalidate()
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Nie udało się dodać')
    }
  }

  async function handleToggle(id: number) {
    await toggleBought({ data: { id } })
    await router.invalidate()
  }

  async function handleDelete(id: number) {
    await deleteItem({ data: { id } })
    await router.invalidate()
  }

  return (
    <>
      <h1>Do kupienia</h1>
      <form onSubmit={handleSubmit}>
        <input
          aria-label="Nazwa produktu"
          required
          maxLength={50}
          pattern=".*\S.*"
          title="Wpisz nazwę produktu"
          value={name}
          onChange={(e) => setName(e.target.value)}
        />
        <button type="submit">Dodaj</button>
      </form>
      {error && <p role="alert">{error}</p>}
      {items.length === 0 && <p>Lista jest pusta.</p>}
      <ul>
        {items.map((item) => (
          <li key={item.id}>
            <label className={item.bought ? 'bought' : ''}>
              <input
                type="checkbox"
                checked={item.bought}
                onChange={() => handleToggle(item.id)}
              />
              {item.name}
            </label>
            <button
              aria-label={`Usuń ${item.name}`}
              onClick={() => handleDelete(item.id)}
            >
              Usuń
            </button>
          </li>
        ))}
      </ul>
      <p>Zostało do kupienia: {left}</p>
    </>
  )
}
