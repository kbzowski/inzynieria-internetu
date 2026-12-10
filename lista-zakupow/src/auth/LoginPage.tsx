import useLoginForm from './useLoginForm.ts'

function LoginPage() {
  const { handleSubmit } = useLoginForm()

  return (
    <>
      <h2>Logowanie</h2>
      <form onSubmit={handleSubmit}>
        <input
          type="email"
          placeholder="E-mail"
          aria-label="E-mail"
          autoComplete="email"
        />
        <input
          type="password"
          placeholder="Hasło"
          aria-label="Hasło"
          autoComplete="current-password"
        />
        <button type="submit">Zaloguj</button>
      </form>
    </>
  )
}

export default LoginPage
