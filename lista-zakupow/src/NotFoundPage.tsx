import { Link } from 'react-router'

function NotFoundPage() {
  return (
    <>
      <h2>Nie ma takiej strony</h2>
      <p>
        <Link to="/">Wróć na stronę startową</Link>
      </p>
    </>
  )
}

export default NotFoundPage
