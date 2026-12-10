import useShoppingList from './useShoppingList.ts'
import ItemForm from './ItemForm.tsx'
import ItemList from './ItemList.tsx'

function ShoppingList() {
  const { items, left, loading, error, addItem, toggleItem, removeItem } =
    useShoppingList()

  if (loading) {
    return <p>Wczytywanie listy...</p>
  }

  return (
    <>
      <ItemForm onAdd={addItem} />
      {error !== '' && <p role="alert">{error}</p>}
      <ItemList items={items} onToggle={toggleItem} onRemove={removeItem} />
      <p>Do kupienia: {left}</p>
    </>
  )
}

export default ShoppingList
