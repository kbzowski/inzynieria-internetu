import { useRouter } from '@tanstack/react-router'
import { useState, type SubmitEvent } from 'react'
import { signIn, signUp } from './auth.functions.ts'

function useLoginForm() {
  const router = useRouter()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    // ten sam formularz sluzy do logowania i zakladania konta
    const submitter = event.nativeEvent.submitter
    const action =
      submitter?.getAttribute('value') === 'register' ? signUp : signIn
    try {
      await action({ data: { email, password } })
      // po zmianie sesji beforeLoad musi odczytac uzytkownika od nowa
      await router.invalidate()
      await router.navigate({ to: '/' })
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Nie udało się zalogować')
    }
  }

  return { email, setEmail, password, setPassword, error, handleSubmit }
}

export default useLoginForm
