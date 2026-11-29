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

## Krok 4 – baza SQLite przez Prismę

Kod dzielimy według dziedziny: `src/items` to wszystko o liście zakupów, a `src/routes` zostaje na strony.
Rolę pliku widać po końcówce nazwy: `*.functions.ts` to funkcje serwerowe, `*.server.ts` to kod
wyłącznie dla serwera (np. dostęp do bazy).

```bash
npm install --save-dev prisma@7
npm install @prisma/client@7 @prisma/adapter-better-sqlite3@7
npx prisma init --datasource-provider sqlite --no-skills
```

Wersja `@7` jest przypięta, bo tag `latest` Prismy w npm wskazuje wersję testową 8.0. `--no-skills` pomija
instrukcje dla asystentów AI, których `prisma init` domyślnie dodaje kilka katalogów. `prisma init` utworzył:

- `prisma/schema.prisma` – schemat bazy: generator klienta (kod w `src/generated/prisma`) i źródło danych SQLite,
- `prisma7.config.ts` – konfiguracja narzędzi Prismy: gdzie jest schemat, gdzie zapisywać migracje, skąd wziąć
  adres bazy. Wygenerowany plik importuje bibliotekę `dotenv`; zamiast niej jest wbudowane w Node
  `process.loadEnvFile()`, które wczytuje plik `.env` do `process.env`,
- `.env` z `DATABASE_URL="file:./dev.db"` i wpis `/src/generated/prisma` w `.gitignore`.

`.env` zawiera ustawienia zależne od komputera i nie trafia do repozytorium. Do repozytorium trafia
`.env.example` z listą potrzebnych zmiennych. Do `.gitignore` doszedł też `*.db`, bo plik bazy także jest lokalny.

W schemacie jest model `Item` (`id` liczba z autoinkrementacją, `name`, `bought` z wartością domyślną `false`).
Polecenia Prismy są w `package.json` jako skrypty:

```bash
npm run db:migrate -- --name items   # prisma migrate dev: zapisuje migrację SQL i wykonuje ją na dev.db
npm run db:generate                  # prisma generate: generuje klienta z typami w src/generated/prisma
npm run db:seed                      # prisma db seed: uruchamia prisma/seed.ts
```

W Prismie 7 `migrate dev` nie generuje klienta samo, stąd osobne `db:generate`. Skrypt `postinstall`
generuje klienta po każdym `npm install`, więc po sklonowaniu repozytorium wystarczy skopiować `.env.example`
do `.env` i zainstalować zależności. Bez pliku `.env` `process.loadEnvFile()` kończy się błędem.

- `src/db.server.ts` – jeden obiekt `PrismaClient` z adapterem SQLite dla całej aplikacji; `process.loadEnvFile()`
  wczytuje tu `.env`, bo Vite nie umieszcza zmiennych z tego pliku w `process.env` kodu serwera,
- `src/items/items.functions.ts` – `getItems` czyta produkty z bazy: `prisma.item.findMany({ orderBy: { id: 'asc' } })`,
- `prisma/seed.ts` – dane startowe: usuwa produkty i dodaje trzy nowe; Node 24 uruchamia ten plik TypeScript
  bez kompilacji.

TanStack Start nie pozwala zaimportować pliku `*.server.ts` w kodzie, który trafia do przeglądarki.
W jego miejsce podstawia atrapę, dlatego do bazy sięga się wyłącznie przez funkcje serwerowe.

## Krok 5 – dodawanie, odhaczanie i usuwanie

```bash
npm install zod
```

- `src/items/items.schema.ts` – schematy Zod: `newItemSchema` (nazwa po obcięciu spacji, 1–50 znaków,
  komunikaty po polsku) i `itemIdSchema` (`{ id: number }`).
- `src/items/items.functions.ts` – trzy funkcje `POST`: `createItem`, `toggleBought` (zapisuje przeciwną
  wartość `bought`) i `deleteItem`. Każda ma `.validator(schemat)`: dane sprawdza serwer przed wykonaniem
  `handler`, a typ `data` wynika ze schematu.
- `src/routes/index.tsx` – formularz dodawania (atrybuty `required`, `maxLength`, `pattern` sprawdzają pole już
  w przeglądarce), pole wyboru i przycisk „Usuń” przy każdym produkcie, licznik produktów do kupienia.
  Po każdej zmianie `await router.invalidate()` uruchamia loader jeszcze raz, więc lista się odświeża.

Funkcja serwerowa to zwykłe żądanie HTTP. W DevTools, w zakładce *Network* z filtrem `_serverFn`, kliknięcie
pola wyboru daje `POST /_serverFn/...` dla `toggleBought`, a potem `GET` dla `getItems`, wysłany przez
`router.invalidate()`. Identyfikator w adresie to zakodowana w base64url nazwa pliku i funkcji.

## Krok 6 – własny hook

Logika listy przechodzi z komponentu strony do hooka `src/items/useShoppingList.ts`:

- `getRouteApi('/')` daje dostęp do danych trasy poza plikiem trasy, `route.useLoaderData()` zwraca produkty,
- hook zwraca `items`, liczbę produktów do kupienia `left` oraz funkcje `addItem`, `toggleItem`, `removeItem`;
  każda wywołuje funkcję serwerową i `router.invalidate()`.

W `src/routes/index.tsx` zostaje widok i stan formularza (wpisywana nazwa, komunikat błędu).
Aplikacja działa tak samo jak w kroku 5.

## Krok 7 – Better Auth

Better Auth może wystawić własne adresy HTTP i bibliotekę dla przeglądarki. W tym projekcie aplikacja
woła jego API (`auth.api`) z własnych funkcji serwerowych.

```bash
npm install better-auth argon2
npx auth secret
```

`npx auth secret` wypisuje losowy sekret, którym Better Auth podpisuje swoje dane. Trafia on do `.env`
jako `BETTER_AUTH_SECRET`, obok `BETTER_AUTH_URL="http://localhost:3000"`. W `.env.example` jest pusty sekret
i komentarz, jak wygenerować własny.

`src/auth/auth.server.ts` zawiera konfigurację:

- `database: prismaAdapter(prisma, { provider: 'sqlite' })` – konta w tej samej bazie, przez Prismę,
- `emailAndPassword` – logowanie e-mailem i hasłem; skrót hasła liczy biblioteka argon2,
- `plugins: [tanstackStartCookies()]` – ciasteczko sesji ustawiane w odpowiedzi funkcji serwerowej.

Tabele kont dopisuje do schematu CLI Better Auth, potem migracja:

```bash
npx auth generate --config src/auth/auth.server.ts -y
npm run db:migrate -- --name auth
npm run db:generate
npm run db:seed
```

W `schema.prisma` pojawiły się modele `User`, `Session`, `Account` i `Verification`. Seed zakłada konto
`ala@example.com` przez `auth.api.signUpEmail` i usuwa sesję, którą rejestracja od razu tworzy.
W tabeli `account` hasło jest zapisane jako skrót zaczynający się od `$argon2id$`.

## Krok 8 – logowanie, rejestracja i wylogowanie

- `src/auth/auth.schema.ts` – `credentialsSchema`: poprawny e-mail i hasło co najmniej 8 znaków,
- `src/auth/auth.server.ts` – `findCurrentUser()` odczytuje sesję z nagłówków żądania (`auth.api.getSession`),
- `src/auth/auth.functions.ts` – funkcje serwerowe `getUser`, `signUp`, `signIn` i `signOut`; przy błędzie
  logowania zwracają własny komunikat zamiast angielskiego z biblioteki,
- `src/auth/useLoginForm.ts` – stan formularza; `event.nativeEvent.submitter` mówi, który przycisk wysłał
  formularz („Zaloguj” albo „Załóż konto”), po sukcesie `router.navigate({ to: '/' })`,
- `src/routes/login.tsx` – strona `/login`. Pusty plik w katalogu `routes` serwer deweloperski od razu wypełnia
  szkieletem trasy i dopisuje do `routeTree.gen.ts`.

W `src/routes/__root.tsx` `beforeLoad: async () => ({ user: await getUser() })` wykonuje się przed loaderem
przy każdym wejściu i przejściu. Wynik trafia do kontekstu tej trasy i wszystkich tras potomnych, a komponent
odczytuje go przez `Route.useRouteContext()`. Nawigacja ma link `<Link to="/">`, e-mail użytkownika i przycisk
„Wyloguj”.

Po zalogowaniu w DevTools, w zakładce *Application*, w *Cookies*, jest ciasteczko `better-auth.session_token`
z zaznaczonym *HttpOnly*, więc JavaScript na stronie go nie odczyta. Lista pod `/` jest na razie dostępna
bez logowania i pokazuje produkty wszystkich użytkowników.

## Krok 9 – każdy widzi tylko swoją listę

W `prisma/schema.prisma` model `Item` dostał pole `userId` i relację `user` do `User` (`onDelete: Cascade`),
a `User` pole `items`. Migracja na bazie z produktami bez właściciela kończy się błędem, bo nowa kolumna
jest wymagana i nie ma wartości domyślnej. Baza ma tylko dane startowe, więc można ją utworzyć od nowa
(przy działającym serwerze Windows blokuje plik bazy, dlatego najpierw trzeba go zatrzymać):

```bash
rm dev.db                                 # w PowerShell: Remove-Item dev.db
npm run db:migrate -- --name item_owner   # nowa baza, wszystkie trzy migracje po kolei
npm run db:generate
npm run db:seed                           # produkty należą do konta Ali
```

- `src/auth/auth.server.ts` – `requireUser()` zwraca zalogowanego użytkownika albo rzuca błąd „Zaloguj się”,
- `src/items/items.functions.ts` – każda funkcja zaczyna od `requireUser()`, a każde zapytanie ma warunek
  `userId: user.id`,
- `src/routes/_authed.tsx` – trasa bez własnego adresu (podkreślnik na początku nazwy). Jej `beforeLoad`
  przekierowuje na `/login`, gdy w kontekście nie ma użytkownika,
- `src/routes/_authed/index.tsx` – strona listy przeniesiona do katalogu `_authed`. Adres zostaje `/`,
  identyfikator trasy to `/_authed/`, dlatego hook używa `getRouteApi('/_authed/')`.

Plik najlepiej przenieść w WebStorm przez *Refactor*, *Move* (F6), które poprawia względne importy.
Bez logowania wejście na `/` kończy się przekierowaniem na `/login`. Nowe konto widzi pustą listę,
a produkty dodane na nim nie pojawiają się na koncie Ali.

Po `npm run build` katalog `dist/client` (pliki dla przeglądarki) nie zawiera Prismy, argon2 ani
konfiguracji Better Auth. Ten kod jest tylko w `dist/server`.
