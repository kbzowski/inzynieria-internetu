import useCredentialsForm from './useCredentialsForm.ts'
import type { Credentials } from './types.ts'

type CredentialsFormProps = {
  submitLabel: string
  passwordAutoComplete: 'current-password' | 'new-password'
  onSubmit: (credentials: Credentials) => Promise<void>
}

function CredentialsForm({
  submitLabel,
  passwordAutoComplete,
  onSubmit,
}: CredentialsFormProps) {
  const { emailField, passwordField, serverError, handleSubmit } =
    useCredentialsForm(onSubmit)

  // noValidate: bez dymkow przegladarki
  return (
    <form onSubmit={handleSubmit} noValidate>
      <input
        type="email"
        value={emailField.state.value}
        onChange={(event) => emailField.handleChange(event.target.value)}
        placeholder="E-mail"
        aria-label="E-mail"
        autoComplete="email"
      />
      {emailField.state.meta.errors.length > 0 && (
        <p role="alert">{emailField.state.meta.errors[0]?.message}</p>
      )}
      <input
        type="password"
        value={passwordField.state.value}
        onChange={(event) => passwordField.handleChange(event.target.value)}
        placeholder="Hasło"
        aria-label="Hasło"
        autoComplete={passwordAutoComplete}
      />
      {passwordField.state.meta.errors.length > 0 && (
        <p role="alert">{passwordField.state.meta.errors[0]?.message}</p>
      )}
      <button type="submit">{submitLabel}</button>
      {serverError !== '' && <p role="alert">{serverError}</p>}
    </form>
  )
}

export default CredentialsForm
