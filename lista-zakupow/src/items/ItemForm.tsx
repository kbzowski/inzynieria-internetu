import useItemForm from './useItemForm.ts'

type ItemFormProps = {
  onAdd: (name: string) => Promise<boolean>
}

function ItemForm({ onAdd }: ItemFormProps) {
  const { nameField, handleSubmit } = useItemForm(onAdd)

  return (
    <form onSubmit={handleSubmit}>
      <input
        value={nameField.state.value}
        onChange={(event) => nameField.handleChange(event.target.value)}
        placeholder="Co kupić?"
        aria-label="Nazwa produktu"
      />
      <button type="submit">Dodaj</button>
      {nameField.state.meta.errors.length > 0 && (
        <p role="alert">{nameField.state.meta.errors[0]?.message}</p>
      )}
    </form>
  )
}

export default ItemForm
