import type { SubmitEvent } from 'react'
import { useNavigate } from 'react-router'

// na razie formularz wpuszcza kazdego, logowanie dochodzi w kroku 12
function useLoginForm() {
  const navigate = useNavigate()

  function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    navigate('/')
  }

  return { handleSubmit }
}

export default useLoginForm
