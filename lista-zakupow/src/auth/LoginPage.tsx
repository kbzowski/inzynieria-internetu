import CredentialsForm from './CredentialsForm.tsx'
import { useAuth } from './AuthContext.ts'

function LoginPage() {
  const { login } = useAuth()

  return (
    <>
      <h2>Logowanie</h2>
      <CredentialsForm
        submitLabel="Zaloguj"
        passwordAutoComplete="current-password"
        onSubmit={login}
      />
    </>
  )
}

export default LoginPage
