import { useEffect, useState } from 'react'
import { z } from 'zod'
import { isHTTPError } from 'ky'
import { api, errorText } from '../api.ts'
import { useAuth } from '../auth/AuthContext.ts'
import { itemSchema, type Item } from './types.ts'

const itemsSchema = z.array(itemSchema)

function useShoppingList() {
  const [items, setItems] = useState<Item[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const { endSession } = useAuth()

  function handleError(e: unknown) {
    // 401 tutaj to koniec sesji
    if (isHTTPError(e) && e.response.status === 401) {
      endSession()
      return
    }
    setError(errorText(e))
  }

  useEffect(() => {
    async function loadItems() {
      try {
        setItems(await api.get('/items').json(itemsSchema))
      } catch (e) {
        setError(errorText(e))
      } finally {
        setLoading(false)
      }
    }
    loadItems()
  }, [])

  const left = items.filter((item) => !item.bought).length

  // true, gdy serwer przyjal produkt
  async function addItem(name: string) {
    setError('')
    try {
      const item = await api.post('/items', { json: { name } }).json(itemSchema)
      // po await items moze byc nieaktualne
      setItems((current) => [...current, item])
      return true
    } catch (e) {
      handleError(e)
      return false
    }
  }

  async function toggleItem(id: string) {
    const toggled = items.find((item) => item.id === id)
    if (!toggled) {
      return
    }
    setError('')
    try {
      const updated = await api
        .patch(`/items/${id}`, { json: { bought: !toggled.bought } })
        .json(itemSchema)
      setItems((current) =>
        current.map((item) => (item.id === id ? updated : item)),
      )
    } catch (e) {
      handleError(e)
    }
  }

  async function removeItem(id: string) {
    setError('')
    try {
      await api.delete(`/items/${id}`)
      setItems((current) => current.filter((item) => item.id !== id))
    } catch (e) {
      handleError(e)
    }
  }

  return { items, left, loading, error, addItem, toggleItem, removeItem }
}

export default useShoppingList
