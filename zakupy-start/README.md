# Zakupy Start – lista zakupów w TanStack Start

Lista zakupów jako aplikacja fullstack: strony renderowane na serwerze (SSR), dane w bazie SQLite przez Prismę,
konta użytkowników przez Better Auth. W kolejnych krokach rośnie od pustej strony z generatora do listy,
w której każdy zalogowany użytkownik widzi tylko swoje produkty.

Wersje: Node 24, npm 11, TanStack Start 1.169, TanStack Router 1.170, React 19.2, Vite 8, TypeScript 6.0,
Prisma 7.10, Better Auth 1.7, Zod 4.6.

## Uruchomienie

```bash
npm install          # instaluje zależności (od kroku 4 także generuje klienta Prismy, najpierw .env, niżej)
npm run dev          # serwer deweloperski, http://localhost:3000
npm run build        # wersja produkcyjna w katalogu dist i sprawdzenie typów
npm run preview -- --port 3000   # uruchomienie zbudowanej wersji produkcyjnej
npm run format       # Prettier, formatowanie kodu (od kroku 2)
```

Od kroku 4 plik `.env` musi powstać przed `npm install`, bo instalacja generuje klienta Prismy, a konfiguracja
Prismy wczytuje ten plik. Potem trzeba przygotować bazę:

```bash
cp .env.example .env     # w PowerShell: Copy-Item .env.example .env
npm install
npm run db:migrate       # tworzy plik dev.db i wykonuje migracje
npm run db:seed          # dane startowe
```

Od kroku 7 w `.env` trzeba wpisać własny sekret Better Auth, wygenerowany poleceniem `npx auth secret`.
Konto z danych startowych: `ala@example.com`, hasło `haslo1234`.

## Przewodnik

Opis wszystkich kroków z poleceniami, fragmentami kodu i objaśnieniami pojęć jest w pliku
`przewodnik/przewodnik.pdf` (źródło w Typst: `przewodnik/przewodnik.typ` i `przewodnik/szablon.typ`).

## Krok 1 – szkielet projektu

Projekt tworzy oficjalne CLI TanStacka. Opcja `--blank` daje aplikację z jedną stroną, bez Tailwinda
i przykładowych stron, a `-y` przyjmuje odpowiedzi domyślne (React, npm). CLI samo wykonuje `npm install`.

```bash
npx @tanstack/cli@0.72.16 create zakupy-start --blank -y --no-git
cd zakupy-start
npm run dev
```

`--no-git` pomija zakładanie repozytorium, bo projekt jest już w repozytorium z przykładami.
Pod adresem `http://localhost:3000` jest strona „Welcome to TanStack Start”. W źródle strony
(*Wyświetl źródło strony*) nagłówek jest już w HTML, bo stronę wyrenderował serwer.

Najważniejsze pliki:

- `package.json` – skrypty `dev` (`vite dev --port 3000`) i `build`; zależności `@tanstack/react-start`
  (framework) i `@tanstack/react-router` (routing). Pole `imports` definiuje alias `#/` na katalog `src/`.
- `vite.config.ts` – Vite z wtyczką `tanstackStart()`, która dzieli kod na część serwerową i przeglądarkową.
- `src/router.tsx` – funkcja `getRouter()` tworzy router z drzewa tras. Opcja `defaultPreload: 'intent'`
  pobiera dane strony już po najechaniu myszą na link.
- `src/routes/__root.tsx` – trasa główna, wspólna dla wszystkich stron. `shellComponent` to szkielet
  dokumentu HTML, `HeadContent` wstawia znaczniki z `head`, a `Scripts` dołącza skrypty, które w przeglądarce
  przejmują gotową stronę (hydratacja).
- `src/routes/index.tsx` – strona pod adresem `/`. Adres wynika z położenia pliku w katalogu `routes`.
- `src/routeTree.gen.ts` – drzewo tras generowane przez serwer deweloperski. Tego pliku nie edytuje się ręcznie.

## Krok 2 – Prettier i błędy TypeScriptu w przeglądarce

```bash
npm install --save-dev prettier vite-plugin-checker
```

Prettier formatuje kod według jednego zestawu reguł. Reguły są w `prettier.config.js` (bez średników,
pojedyncze cudzysłowy, przecinek po ostatnim elemencie), a `.prettierignore` wyklucza `package-lock.json`
i pliki Markdown. W `package.json` doszły skrypty:

- `npm run check` – wypisuje pliki, które mają inne formatowanie,
- `npm run format` – poprawia formatowanie wszystkich plików.

Vite nie sprawdza typów, tylko usuwa je z kodu. Wtyczka `vite-plugin-checker` (w `vite.config.ts`
`checker({ typescript: true })`) uruchamia w tle TypeScript i pokazuje błędy w terminalu oraz w nakładce
w przeglądarce. Z tego samego powodu skrypt `build` ma postać `vite build && tsc --noEmit`.
Po zmianie `vite.config.ts` serwer deweloperski trzeba uruchomić ponownie.

## Krok 3 – funkcja serwerowa i loader

`src/routes/index.tsx` pokazuje listę produktów pobraną z serwera:

- `createServerFn({ method: 'GET' }).handler(...)` tworzy funkcję serwerową `getItems`. Jej kod wykonuje się
  tylko na serwerze, a przeglądarka wywołuje ją żądaniem HTTP. Na razie zwraca stałą tablicę.
- `loader: () => getItems()` w opisie trasy pobiera dane przed wyświetleniem strony.
- `Route.useLoaderData()` w komponencie zwraca wynik loadera. Typ danych TypeScript wywnioskował z wyniku
  funkcji serwerowej.

Komunikat z `console.log` w `getItems` pojawia się w terminalu serwera, a nie w konsoli przeglądarki.
W źródle strony produkty są już w HTML, więc lista jest widoczna nawet z wyłączonym JavaScriptem.
W `__root.tsx` zmieniły się tytuł, `lang="pl"` i znacznik `<main>`, a `src/styles.css` zawiera style listy.
