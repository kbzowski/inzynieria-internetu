import { createFileRoute } from '@tanstack/react-router'
import { useState, type SubmitEvent } from 'react'
import { getItems } from '../../items/items.functions.ts'
import useShoppingList from '../../items/useShoppingList.ts'

export const Route = createFileRoute('/_authed/')({
  loader: () => getItems(),
  component: ShoppingList,
})

function ShoppingList() {
  const { items, left, addItem, toggleItem, removeItem } = useShoppingList()
  const [name, setName] = useState('')
  const [error, setError] = useState('')

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    try {
      await addItem(name)
      setName('')
      setError('')
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Nie udało się dodać')
    }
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
                onChange={() => toggleItem(item.id)}
              />
              {item.name}
            </label>
            <button
              aria-label={`Usuń ${item.name}`}
              onClick={() => removeItem(item.id)}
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
