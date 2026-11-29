import { createFileRoute } from '@tanstack/react-router'
import useLoginForm from '../auth/useLoginForm.ts'

export const Route = createFileRoute('/login')({
  component: LoginPage,
})

function LoginPage() {
  const { email, setEmail, password, setPassword, error, handleSubmit } =
    useLoginForm()

  return (
    <>
      <h1>Logowanie</h1>
      <form onSubmit={handleSubmit}>
        <label>
          E-mail
          <input
            type="email"
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
        </label>
        <label>
          Hasło
          <input
            type="password"
            required
            minLength={8}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
          />
        </label>
        <button type="submit" value="login">
          Zaloguj
        </button>
        <button type="submit" value="register">
          Załóż konto
        </button>
      </form>
      {error && <p role="alert">{error}</p>}
    </>
  )
}
