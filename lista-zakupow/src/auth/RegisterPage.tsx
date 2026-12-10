import CredentialsForm from './CredentialsForm.tsx'
import { useAuth } from './AuthContext.ts'

function RegisterPage() {
  const { register } = useAuth()

  return (
    <>
      <h2>Nowe konto</h2>
      <CredentialsForm
        submitLabel="Załóż konto"
        passwordAutoComplete="new-password"
        onSubmit={register}
      />
    </>
  )
}

export default RegisterPage
