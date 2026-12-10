import { useField, useForm } from '@tanstack/react-form'
import type { SubmitEvent } from 'react'
import { newItemSchema } from './types.ts'

function useItemForm(onAdd: (name: string) => Promise<boolean>) {
  const form = useForm({
    defaultValues: { name: '' },
    validators: { onChange: newItemSchema },
    onSubmit: async ({ value }) => {
      // walidator sprawdza dane, ale ich nie zmienia, wiec trim jeszcze raz
      const added = await onAdd(value.name.trim())
      // przy bledzie serwera nazwa zostaje w polu
      if (added) {
        form.reset()
      }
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
