import { useField, useForm } from '@tanstack/react-form'
import type { SubmitEvent } from 'react'
import { newItemSchema } from './types.ts'

function useItemForm(onAdd: (name: string) => void) {
  const form = useForm({
    defaultValues: { name: '' },
    validators: { onChange: newItemSchema },
    onSubmit: ({ value }) => {
      // walidator sprawdza dane, ale ich nie zmienia, wiec trim jeszcze raz
      onAdd(value.name.trim())
      form.reset()
    },
  })
  const nameField = useField({ form, name: 'name' })

  function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    form.handleSubmit()
  }

  return { nameField, handleSubmit }
}

export default useItemForm
