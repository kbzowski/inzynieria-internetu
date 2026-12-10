import { useField, useForm } from '@tanstack/react-form'
import { useState, type SubmitEvent } from 'react'
import { errorText } from '../api.ts'
import { credentialsSchema, type Credentials } from './types.ts'

function useCredentialsForm(
  submitCredentials: (credentials: Credentials) => Promise<void>,
) {
  const [serverError, setServerError] = useState('')

  const form = useForm({
    defaultValues: { email: '', password: '' },
    onSubmit: async ({ value }) => {
      setServerError('')
      try {
        await submitCredentials(value)
      } catch (error) {
        setServerError(errorText(error))
      }
    },
  })
  const emailField = useField({
    form,
    name: 'email',
    validators: { onChange: credentialsSchema.shape.email },
  })
  const passwordField = useField({
    form,
    name: 'password',
    validators: { onChange: credentialsSchema.shape.password },
  })

  function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    form.handleSubmit()
  }

  return { emailField, passwordField, serverError, handleSubmit }
}

export default useCredentialsForm
