import { getRouteApi, useRouter } from '@tanstack/react-router'
import { createItem, deleteItem, toggleBought } from './items.functions.ts'

// dostep do danych trasy z pliku innego niz plik trasy
const route = getRouteApi('/_authed/')

function useShoppingList() {
  const items = route.useLoaderData()
  const router = useRouter()

  const left = items.filter((item) => !item.bought).length

  // po kazdej zmianie w bazie loader pobiera liste od nowa
  async function addItem(name: string) {
    await createItem({ data: { name } })
    await router.invalidate()
  }

  async function toggleItem(id: number) {
    await toggleBought({ data: { id } })
    await router.invalidate()
  }

  async function removeItem(id: number) {
    await deleteItem({ data: { id } })
    await router.invalidate()
  }

  return { items, left, addItem, toggleItem, removeItem }
}

export default useShoppingList
