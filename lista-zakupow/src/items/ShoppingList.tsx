import useShoppingList from './useShoppingList.ts'
import ItemForm from './ItemForm.tsx'
import ItemList from './ItemList.tsx'

function ShoppingList() {
  const { items, left, addItem, toggleItem, removeItem } = useShoppingList()

  return (
    <>
      <ItemForm onAdd={addItem} />
      <ItemList items={items} onToggle={toggleItem} onRemove={removeItem} />
      <p>Do kupienia: {left}</p>
    </>
  )
}

export default ShoppingList
