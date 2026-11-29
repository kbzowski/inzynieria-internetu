#import "szablon.typ": *
#set document(title: "Lista zakupów w TanStack Start", author: "Inżynieria Internetu")
#show: cwiczenie.with(tytul: "Lista zakupów w TanStack Start", przedmiot: "Inżynieria Internetu")

#let galezie = (
  "01-szkielet", "02-narzedzia", "03-funkcja-serwerowa", "04-baza", "05-zmiany-listy",
  "06-hook", "07-better-auth", "08-logowanie", "09-wlasciciel",
)
#let repo = "https://github.com/kbzowski/inzynieria-internetu"
#let gh(n, sciezka) = repo + "/blob/zakupy-start/" + galezie.at(n - 1) + "/zakupy-start/" + sciezka
// nazwa pliku nad blokiem kodu, z linkiem do pliku na gałęzi n
#let plik(n, sciezka) = block(sticky: true, above: 1.2em, below: 0.45em,
  text(font: sans-head, size: 8.5pt, weight: "semibold")[#link(gh(n, sciezka))[#raw(sciezka)]])
// polecenia na poczatku rozdzialu: przejscie na galaz i porownanie z poprzednia
#let galaz(n) = krok[
  Przejście na gałąź kroku i porównanie z poprzednim krokiem (w katalogu `zakupy-start`):
  #raw(block: true, lang: "bat",
    "git switch zakupy-start/" + galezie.at(n - 1) + "\n" +
    if n > 1 { "git diff origin/zakupy-start/" + galezie.at(n - 2) }
    else { "git show --stat" })
]
#let dok(url, nazwa) = link(url)[#nazwa]

Przewodnik opisuje krok po kroku budowę aplikacji z listą zakupów. Aplikacja powstaje we frameworku
TanStack Start, przechowuje dane w bazie SQLite za pośrednictwem biblioteki Prisma i obsługuje konta
użytkowników biblioteką Better Auth. Każdy rozdział odpowiada jednej gałęzi repozytorium z przykładami,
więc wynik każdego kroku można uruchomić, przejrzeć i porównać z poprzednim.

Po przejściu przewodnika student potrafi:

- utworzyć projekt TanStack Start i wskazać, która część kodu wykonuje się na serwerze, a która
  w przeglądarce,
- pobrać dane z serwera funkcją serwerową i przekazać je do strony przez loader trasy,
- opisać tabele w schemacie Prismy, zmienić bazę migracją i wypełnić ją danymi startowymi,
- sprawdzić dane wejściowe na serwerze schematem Zod,
- obejrzeć wywołanie funkcji serwerowej jako żądanie HTTP w narzędziach deweloperskich przeglądarki,
- dodać logowanie e-mailem i hasłem z sesją w ciasteczku,
- ograniczyć dostęp do strony i do danych do zalogowanego użytkownika.

#outline(title: [Spis treści], depth: 1, indent: auto)

= Przygotowanie <roz-przygotowanie>

== Wymagania

- *Node.js 24* razem z menedżerem pakietów npm (w przykładzie npm 11), ze strony
  #link("https://nodejs.org/")[nodejs.org]. Wersję sprawdzają polecenia `node --version` i `npm --version`.
- *WebStorm*, główne środowisko programistyczne kursu. Polecenia z przewodnika wpisuje się
  we wbudowanym terminalu WebStorm. Są zapisane dla systemu Windows i działają zarówno w cmd, jak
  i w PowerShell. Polecenia `npm`, `npx` i `git` są takie same w systemach Linux i macOS; przy kilku
  pozostałych tekst podaje odpowiednik dla tych systemów.
- *git* do pobrania repozytorium i przechodzenia między gałęziami.
- *Przeglądarka* z narzędziami deweloperskimi (DevTools), np. Google Chrome albo Microsoft Edge.

Przykład korzysta z następujących wersji: TanStack Start 1.169, TanStack Router 1.170, React 19.2,
Vite 8, TypeScript 6.0, Prisma 7.10, Better Auth 1.7 i Zod 4.6. Plik `package-lock.json` na każdej
gałęzi zapisuje dokładne wersje wszystkich pakietów, a `npm install` instaluje właśnie je.

Przewodnik zakłada znajomość podstaw Reacta (komponenty, `useState`, obsługa zdarzeń), protokołu HTTP
(metody, nagłówki, kody odpowiedzi) i języka SQL.

== Repozytorium i gałęzie

Kod znajduje się w publicznym repozytorium #link(repo)[`kbzowski/inzynieria-internetu`], w katalogu
`zakupy-start`. Każdy krok to osobna gałąź o nazwie `zakupy-start/NN-nazwa`, a każda gałąź zawiera
jeden commit więcej niż poprzednia. Repozytorium pobiera się poleceniami:

```bat
git clone https://github.com/kbzowski/inzynieria-internetu.git
cd inzynieria-internetu
git switch zakupy-start/01-szkielet
cd zakupy-start
```

Gałąź (ang. _branch_) to nazwana linia historii w repozytorium git. Polecenie `git switch` z nazwą gałęzi,
która istnieje tylko w repozytorium zdalnym, tworzy jej lokalną kopię i przełącza na nią katalog roboczy.
Zdalne gałęzie są dostępne pod nazwami z przedrostkiem `origin/`, np. `origin/zakupy-start/03-funkcja-serwerowa`,
dlatego porównanie dwóch kroków działa także przed przełączeniem się na nie:

```bat
git diff --stat origin/zakupy-start/03-funkcja-serwerowa origin/zakupy-start/04-baza
```

Opcja `--stat` wypisuje tylko listę zmienionych plików z liczbą zmienionych wierszy. Ramki na początku
rozdziałów używają krótszej postaci, która porównuje bieżący stan z poprzednim krokiem i pokazuje
same zmiany w kodzie:

```bat
git diff origin/zakupy-start/03-funkcja-serwerowa
```

Zmiany w pliku `package-lock.json` są długie i można je pominąć przy czytaniu (w terminalu klawisz
_q_ kończy przeglądanie wyniku).
WebStorm pokazuje te same różnice w oknie _Git_, w zakładce _Log_, po wybraniu commita.

== Jak korzystać z przewodnika

Przewodnik można czytać na dwa sposoby. Polecenia w rozdziałach opisują budowę aplikacji od zera,
w nowym katalogu poza repozytorium; kto je wykona, otrzyma ten sam kod co na gałęzi. Gałąź zawiera
gotowy wynik kroku, z którym można porównać własny kod albo który można po prostu uruchomić.
Niektóre efekty widać tylko przy budowie od zera, np. pliki utworzone przez generator albo komunikat
o błędzie migracji. Rozdziały oznaczają je słowami „przy budowie od zera”.

Na początku każdego rozdziału jest ramka z poleceniem przejścia na gałąź kroku i porównania jej
z poprzednią. Po przejściu na gałąź należy zainstalować zależności, bo każda gałąź może mieć inne:

```bat
npm install
npm run dev
```

Polecenie `npm run dev` uruchamia serwer deweloperski pod adresem `http://localhost:3000`. Port 3000
musi być wolny. Serwer zatrzymuje się skrótem Ctrl+C w terminalu, w którym działa. Od kroku 4
gałęzie potrzebują jeszcze pliku `.env` i bazy danych; dodatkowe polecenia podaje ramka
„Uruchomienie gałęzi” w odpowiednim rozdziale.

Fragmenty kodu w przewodniku pochodzą dosłownie z gałęzi. Nazwa pliku nad fragmentem jest linkiem
do tego pliku w serwisie GitHub, w wersji z danego kroku.

== Jak sprawdzać wyniki

Każdy rozdział kończy się częścią „Sprawdzenie” z kilkoma krokami do wykonania. Korzystają one z trzech
miejsc:

- *Źródło strony*: skrót Ctrl+U albo prawy przycisk myszy na stronie i polecenie _Wyświetl źródło strony_.
  Pokazuje HTML w postaci, w jakiej przysłał go serwer, zanim w przeglądarce wykona się JavaScript.
- *Narzędzia deweloperskie* (DevTools): klawisz F12 albo prawy przycisk myszy i polecenie _Zbadaj_.
  Zakładka _Console_ pokazuje komunikaty z kodu wykonanego w przeglądarce, _Network_ listę żądań HTTP
  (pole filtra nad listą zawęża ją do pasujących adresów), a _Application_ między innymi ciasteczka
  (w lewym panelu część _Cookies_).
- *Terminal serwera*: karta terminala WebStorm (Alt+F12), w której działa `npm run dev`. Tam trafiają
  komunikaty z kodu wykonanego na serwerze i błędy TypeScriptu.

== Docelowa struktura projektu

Gotowa aplikacja wymaga zalogowania. Zalogowany użytkownik widzi własną listę zakupów, dodaje produkty,
oznacza je jako kupione i usuwa. Kod w katalogu `src` jest podzielony według dziedziny:

#table(
  columns: (auto, 1fr),
  table.header[Katalog lub plik][Zawartość],
  [`src/routes`], [strony aplikacji; ścieżka strony wynika z położenia pliku w tym katalogu],
  [`src/items`], [wszystko, co dotyczy listy zakupów: schematy danych, funkcje serwerowe, hook],
  [`src/auth`], [wszystko, co dotyczy kont: konfiguracja Better Auth, funkcje serwerowe, hook formularza],
  [`src/db.server.ts`], [jeden wspólny klient bazy danych],
)

Wewnątrz katalogu rolę pliku wskazuje końcówka nazwy:

- `*.schema.ts` opisuje poprawne dane (schematy Zod), wspólne dla serwera i przeglądarki,
- `*.functions.ts` zawiera funkcje serwerowe, czyli granicę między przeglądarką a serwerem,
- `*.server.ts` zawiera kod wyłącznie dla serwera, np. dostęp do bazy,
- pliki `use*.ts` to hooki z logiką interfejsu w React.

Do tej struktury aplikacja dochodzi stopniowo, od pustej strony z generatora.

= Szkielet projektu <roz-szkielet>

#galaz(1)

Pierwszy krok tworzy projekt oficjalnym generatorem TanStacka i omawia wygenerowane pliki.
TanStack Start to framework, czyli szkielet aplikacji z gotowym podziałem
odpowiedzialności, który pozwala w jednym projekcie pisać kod wykonywany częściowo w przeglądarce,
a częściowo na serwerze. Dokumentację zawiera strona
#dok("https://tanstack.com/start/latest/docs/framework/react/overview")[TanStack Start Overview].

== Polecenia

```bat
npx @tanstack/cli@0.72.16 create zakupy-start --blank -y --no-git
cd zakupy-start
npm run dev
```

Polecenie `npx` pobiera pakiet z rejestru npm i uruchamia jego program, tutaj generator `@tanstack/cli`
w wersji 0.72.16 z poleceniem `create` i nazwą projektu. Opcja `--blank` tworzy aplikację z jedną stroną,
bez biblioteki Tailwind i przykładowych stron. Opcja `-y` przyjmuje odpowiedzi domyślne (React, npm).
Opcja `--no-git` pomija zakładanie repozytorium, bo w przykładzie projekt leży w istniejącym repozytorium.
Przy budowie od zera w osobnym katalogu opcję tę można pominąć; generator utworzy wtedy repozytorium
bez pierwszego commita. Generator sam wykonuje `npm install`.

== Pliki projektu

Plik `package.json` opisuje projekt dla npm: skrypty, zależności i ustawienia modułów.

#plik(1, "package.json")
```json
  "scripts": {
    "dev": "vite dev --port 3000",
    "generate-routes": "vite build",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "@tanstack/react-router": "1.170.46",
    "@tanstack/react-start": "1.169.7",
    "react": "^19.2.0",
    "react-dom": "^19.2.0"
  },
```

Skrypt `dev` uruchamia serwer deweloperski, `build` buduje wersję produkcyjną, a `preview` pozwala ją
obejrzeć. Pakiet `@tanstack/react-start` to sam framework, a `@tanstack/react-router` odpowiada za adresy
stron i przejścia między nimi. Pole `imports` (powyżej skryptów) definiuje alias `#/` na katalog `src/`;
przykład z niego nie korzysta i używa ścieżek względnych.

Projekt buduje narzędzie Vite. Vite w czasie pracy serwuje kod modułami i odświeża stronę po każdej
zmianie, a polecenie `vite build` tworzy z kodu pliki wersji produkcyjnej.

#plik(1, "vite.config.ts")
```ts
const config = defineConfig({
  resolve: { tsconfigPaths: true },
  plugins: [tanstackStart(), viteReact()],
})
```

Wtyczka `tanstackStart()` rozdziela kod na część dla serwera i część dla przeglądarki. Wtyczka
`viteReact()` obsługuje składnię JSX Reacta. Plik `tsconfig.json` ustawia TypeScript w trybie `strict`
z opcją `noEmit`: TypeScript tylko sprawdza typy, a pliki wynikowe tworzy Vite.

#plik(1, "src/router.tsx")
```tsx
export function getRouter() {
  const router = createTanStackRouter({
    routeTree,
    scrollRestoration: true,
    defaultPreload: 'intent',
    defaultPreloadStaleTime: 0,
  })

  return router
}

declare module '@tanstack/react-router' {
  interface Register {
    router: ReturnType<typeof getRouter>
  }
}
```

Funkcja `getRouter()` tworzy router na podstawie drzewa tras (ang. _route tree_), czyli spisu wszystkich
stron aplikacji. Start wywołuje ją sam, osobno dla każdego żądania na serwerze i raz w przeglądarce.
Opcja `scrollRestoration` przywraca pozycję przewinięcia przy powrocie na stronę, a
`defaultPreload: 'intent'` ładuje dane strony już po najechaniu myszą na link (efekt widać w
@roz-logowanie[rozdziale]). Blok `declare module` rejestruje router w systemie typów, dzięki czemu
TypeScript zna wszystkie ścieżki w aplikacji i zgłasza błąd przy pomyłce w nazwie strony.

#plik(1, "src/routes/__root.tsx")
```tsx
export const Route = createRootRoute({
  head: () => ({
    meta: [
      {
        charSet: 'utf-8',
      },
      {
        name: 'viewport',
        content: 'width=device-width, initial-scale=1',
      },
      {
        title: 'TanStack Start Starter',
      },
    ],
    links: [
      {
        rel: 'stylesheet',
        href: appCss,
      },
    ],
  }),
  shellComponent: RootDocument,
})

function RootDocument({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <head>
        <HeadContent />
      </head>
      <body>
        {children}

        <Scripts />
      </body>
    </html>
  )
}
```

Funkcja `createRootRoute` tworzy trasę główną (ang. _root route_), wspólną dla wszystkich stron.
Pole `head` opisuje znaczniki w sekcji `<head>`, m.in. tytuł karty i arkusz stylów. Komponent wskazany
w polu `shellComponent` rysuje szkielet całego dokumentu HTML, a w miejscu `children` pojawia się
treść bieżącej strony. `HeadContent` wstawia znaczniki z pola `head`, a `Scripts` dołącza skrypty
aplikacji.

#pojecie("Renderowanie po stronie serwera (ang. server-side rendering, SSR)")[
W zwykłej aplikacji React serwer wysyła prawie pusty dokument HTML, a treść powstaje dopiero wtedy,
gdy w przeglądarce wykona się JavaScript. Przy SSR serwer sam wykonuje komponenty React i odsyła ich
wynik jako gotowy HTML. Strona jest widoczna od razu, także przed pobraniem skryptów.
]

#pojecie("Hydratacja (ang. hydration)")[
Przejęcie przez React w przeglądarce strony wyrenderowanej na serwerze. React podłącza obsługę zdarzeń
do istniejącego HTML i zachowuje treść przysłaną przez serwer. Od tej chwili strona działa jak zwykła aplikacja
React. Skrypty potrzebne do hydratacji dołącza komponent `Scripts`.
]

#plik(1, "src/routes/index.tsx")
```tsx
import { createFileRoute } from '@tanstack/react-router'

export const Route = createFileRoute('/')({ component: Home })

function Home() {
  return (
    <main>
      <h1>Welcome to TanStack Start</h1>
      <p>
        Edit <code>src/routes/index.tsx</code> to get started.
      </p>
    </main>
  )
}
```

Funkcja `createFileRoute('/')` przypina komponent do ścieżki `/`. Ścieżka wynika z położenia pliku
w katalogu `src/routes` (routing oparty na plikach, ang. _file-based routing_, opisany na stronie
#dok("https://tanstack.com/router/latest/docs/framework/react/routing/file-based-routing")[File-Based Routing]).
Plik `src/routeTree.gen.ts` zawiera drzewo tras, które serwer deweloperski generuje sam na podstawie
plików w `src/routes`. Tego pliku nie edytuje się ręcznie. Pliki `.cta.json` (zapis odpowiedzi
generatora), `tsr.config.json` (ustawienia generatora tras) i katalog `.vscode` (ustawienia edytora
VS Code) pozostają bez zmian.

== Jak Start generuje trasy i typy <jak-trasy>

Generator tras jest częścią wtyczki `tanstackStart()` z `vite.config.ts`. W czasie `npm run dev` obserwuje
katalog `src/routes` i po każdej zmianie w nim zapisuje plik `src/routeTree.gen.ts` od nowa. Plik importuje
eksport `Route` z każdego pliku trasy i uzupełnia go o identyfikator, ścieżkę i trasę nadrzędną:

#plik(1, "src/routeTree.gen.ts")
```ts
const IndexRoute = IndexRouteImport.update({
  id: '/',
  path: '/',
  getParentRoute: () => rootRouteImport,
} as any)
```

Identyfikator trasy (ang. _route id_) wynika z położenia pliku w katalogu `src/routes`, a ścieżka
(ang. _path_) to część adresu URL po nazwie hosta, pod którą strona jest widoczna. Zwykle oba są takie same; różnią się
przy trasie bez własnej ścieżki, opisanej w @roz-wlasciciel[rozdziale].

Dalej w tym samym pliku generator rozszerza typy biblioteki o mapę `FileRoutesByPath`. Blok
`declare module` dopisuje pola do interfejsu z innego modułu (ang. _module augmentation_):

#plik(1, "src/routeTree.gen.ts")
```ts
declare module '@tanstack/react-router' {
  interface FileRoutesByPath {
    '/': {
      id: '/'
      path: '/'
      fullPath: '/'
      preLoaderRoute: typeof IndexRouteImport
      parentRoute: typeof rootRouteImport
    }
  }
}
```

Argument funkcji `createFileRoute('/')` musi być kluczem tej mapy, dlatego TypeScript zgłasza błąd, gdy
tekst nie pasuje do położenia pliku. Tekst ten wpisuje i poprawia sam generator: w nowym, pustym pliku
tworzy szkielet trasy, a po przeniesieniu pliku zmienia identyfikator (@roz-logowanie[rozdział]
i @roz-wlasciciel[rozdział]). Pole `preLoaderRoute` wskazuje typ trasy z pliku, razem z typem jej loadera.

Blok `declare module` w `router.tsx` rejestruje router zbudowany z `routeTree`, więc typy wszystkich tras
są dostępne w całej aplikacji. Korzystają z nich:

- `Route.useLoaderData()`, który zwraca dane o typie wyniku loadera (@roz-funkcja-serwerowa[rozdział]),
- `getRouteApi(...)`, który przyjmuje tylko istniejące identyfikatory tras (@roz-hook[rozdział]),
- `<Link to="...">` i `router.navigate({ to: ... })`, które przyjmują tylko istniejące ścieżki
  (@roz-logowanie[rozdział]).

Żadnego z tych typów nie trzeba pisać ręcznie. Gdy edytor pokazuje błąd przy nazwie trasy, choć
`routeTree.gen.ts` jest już aktualny, zwykle wystarczy chwilę poczekać albo zrestartować usługę TypeScript
w WebStorm (widżet TypeScript na pasku stanu, polecenie _Restart TypeScript Service_).

== Sprawdzenie

+ Uruchom `npm run dev` i otwórz w przeglądarce `http://localhost:3000`. Widać nagłówek „Welcome to TanStack Start”.
+ Otwórz źródło strony (Ctrl+U). W HTML jest już `<h1>Welcome to TanStack Start</h1>`, więc stronę
  wyrenderował serwer.

= Prettier i sprawdzanie typów <roz-narzedzia>

#galaz(2)

Drugi krok dodaje dwa narzędzia, które działają w czasie pracy nad projektem: Prettier formatuje
kod według jednego zestawu reguł, a `vite-plugin-checker` pokazuje błędy TypeScriptu w terminalu
i w przeglądarce.

== Polecenia

Serwer deweloperski może działać dalej w pierwszej karcie terminala. Drugą kartę otwiera przycisk
plus na pasku terminala WebStorm; nowa karta zaczyna w katalogu otwartego projektu.

```bat
npm install --save-dev prettier vite-plugin-checker
```

Opcja `--save-dev` zapisuje pakiety jako zależności deweloperskie (`devDependencies`), czyli potrzebne
tylko w czasie pracy nad projektem. Działająca aplikacja z nich nie korzysta.

== Prettier

Gdy cały zespół formatuje kod tak samo, historia zmian w repozytorium pokazuje wyłącznie zmiany w logice
programu, bez zmian samych odstępów i cudzysłowów. Reguły Prettiera zapisuje plik `prettier.config.js`
(opcje opisuje strona #dok("https://prettier.io/docs/options")[Prettier Options]).

#plik(2, "prettier.config.js")
```js
//  @ts-check

/** @type {import('prettier').Config} */
const config = {
  semi: false,
  singleQuote: true,
  trailingComma: 'all',
}

export default config
```

Kod ma być bez średników, z pojedynczymi cudzysłowami i z przecinkiem po ostatnim elemencie listy.
Plik `.prettierignore` wymienia pliki, których Prettier nie zmienia:

#plik(2, ".prettierignore")
```
package-lock.json
*.md
```

W `package.json` doszły dwa skrypty, a skrypt `build` zmienił postać:

#plik(2, "package.json")
```json
    "build": "vite build && tsc --noEmit",
    "preview": "vite preview",
    "format": "prettier --write .",
    "check": "prettier --check ."
```

- `npm run check` wypisuje pliki, których formatowanie różni się od reguł,
- `npm run format` poprawia formatowanie wszystkich plików.

== Sprawdzanie typów w czasie pracy

Vite w czasie pracy tylko usuwa typy z kodu i nie sprawdza, czy są poprawne. Błąd typu może więc
długo pozostać niezauważony. Wtyczka #dok("https://vite-plugin-checker.netlify.app/")[`vite-plugin-checker`]
uruchamia TypeScript w tle i wypisuje błędy w terminalu oraz na nakładce w przeglądarce. Nakładkę
dołącza do strony sama, tylko w trybie deweloperskim. Nie trzeba jej dodawać ręcznie w `__root.tsx`; dodatkowy skrypt
nakładki w polu `scripts` trasy głównej powoduje błąd 404 w konsoli przeglądarki.

#plik(2, "vite.config.ts")
```ts
import checker from 'vite-plugin-checker'

const config = defineConfig({
  resolve: { tsconfigPaths: true },
  plugins: [tanstackStart(), viteReact(), checker({ typescript: true })],
})
```

Z tego samego powodu skrypt `build` ma postać `vite build && tsc --noEmit`. Sam `vite build` nie
sprawdza typów, więc po budowie TypeScript z opcją `--noEmit` sprawdza je bez tworzenia plików.
Operator `&&` uruchamia drugie polecenie tylko wtedy, gdy pierwsze zakończyło się powodzeniem.

Po zmianie `vite.config.ts` serwer deweloperski musi wczytać konfigurację od nowa. Vite zwykle
wykrywa zmianę i sam uruchamia serwer ponownie; jeśli tak się nie stanie, serwer należy zatrzymać
(Ctrl+C) i uruchomić ponownie poleceniem `npm run dev`.

== Sprawdzenie

+ Uruchom `npm run check`, potem `npm run format` i jeszcze raz `npm run check`. Ostatnie polecenie
  nie wypisuje żadnego pliku.
+ W `src/routes/index.tsx` dopisz wiersz `const x: number = 'a'` i zapisz plik. Terminal serwera wypisuje
  `[TypeScript] Found 2 errors` (drugi błąd to nieużyta zmienna `x`), a po odświeżeniu strony na jej dole
  pojawia się panel z błędami.
+ Usuń ten wiersz i zapisz plik. Panel znika, a terminal wypisuje `Found 0 errors`.

= Funkcja serwerowa i loader <roz-funkcja-serwerowa>

#galaz(3)

Trzeci krok wyświetla pierwsze dane pobrane z serwera. Dane są na razie stałą tablicą w kodzie,
a w @roz-baza[rozdziale] zastąpi je baza danych.

== Trasa główna i style

W trasie głównej zmieniły się tytuł karty, język dokumentu i znacznik otaczający treść strony:

#plik(3, "src/routes/__root.tsx")
```tsx
function RootDocument({ children }: { children: React.ReactNode }) {
  return (
    <html lang="pl">
      <head>
        <HeadContent />
      </head>
      <body>
        <main>{children}</main>

        <Scripts />
      </body>
    </html>
  )
}
```

W polu `head` tytuł ma teraz wartość `'Lista zakupów'`. Plik #link(gh(3, "src/styles.css"))[`src/styles.css`]
zawiera gotowe style listy; przy budowie od zera jego treść należy skopiować z gałęzi w całości.

== Funkcja serwerowa

#plik(3, "src/routes/index.tsx")
```tsx
import { createFileRoute } from '@tanstack/react-router'
import { createServerFn } from '@tanstack/react-start'

const getItems = createServerFn({ method: 'GET' }).handler(async () => {
  console.log('getItems wywolane na serwerze')
  return [
    { id: 1, name: 'Mleko', bought: false },
    { id: 2, name: 'Chleb', bought: true },
  ]
})

export const Route = createFileRoute('/')({
  loader: () => getItems(),
  component: ShoppingList,
})

function ShoppingList() {
  const items = Route.useLoaderData()

  return (
    <>
      <h1>Do kupienia</h1>
      <ul>
        {items.map((item) => (
          <li key={item.id}>{item.name}</li>
        ))}
      </ul>
    </>
  )
}
```

#pojecie("Funkcja serwerowa (ang. server function)")[
Funkcja, którą komponent wywołuje jak zwykłą funkcję, a której ciało wykonuje się wyłącznie na serwerze.
`createServerFn({ method: 'GET' })` określa metodę HTTP wywołania, a `.handler(...)` podaje ciało funkcji,
nazywane funkcją obsługi (ang. _handler_). W kodzie dla przeglądarki wtyczka TanStack Start zastępuje ciało
krótkim kodem, który wysyła do serwera żądanie HTTP i zwraca jego wynik. Opis zawiera strona
#dok("https://tanstack.com/start/latest/docs/framework/react/guide/server-functions")[Server Functions].
]

Każdy produkt ma identyfikator `id`, nazwę `name` i pole `bought`, które mówi, czy produkt jest już
kupiony. Wywołanie `console.log` pozwala sprawdzić, gdzie wykonuje się kod funkcji obsługi.

#pojecie("Loader")[
Funkcja w opisie trasy, którą router wywołuje przed wyświetleniem strony, żeby przygotować jej dane.
Przy pierwszym wejściu na stronę loader wykonuje się na serwerze, a przy przejściach między stronami
w działającej aplikacji wykonuje go przeglądarka, która wtedy wywołuje funkcję serwerową przez sieć.
Komponent odczytuje wynik loadera przez `Route.useLoaderData()`. Opis zawiera strona
#dok("https://tanstack.com/router/latest/docs/framework/react/guide/data-loading")[Data Loading].
]

Typ zmiennej `items` nie jest nigdzie zapisany. TypeScript wywnioskował go z wyniku funkcji serwerowej,
przez loader, aż do komponentu. Typ loadera trafia do komponentu przez wygenerowane drzewo tras
(@jak-trasy[podrozdział]).

== Sprawdzenie

+ Odśwież stronę. Widać nagłówek „Do kupienia” i produkty Mleko oraz Chleb.
+ W terminalu serwera jest komunikat `getItems wywolane na serwerze`. Otwórz DevTools (F12), zakładkę
  _Console_: tego komunikatu tam nie ma.
+ Otwórz źródło strony (Ctrl+U). Elementy `<li>Mleko</li>` i `<li>Chleb</li>` są już w HTML.
+ W WebStorm ustaw kursor na zmiennej `items` w komponencie i naciśnij Ctrl+Q. Edytor pokazuje typ
  `{ id: number; name: string; bought: boolean }[]`.

= Baza SQLite przez Prismę <roz-baza>

#galaz(4)

Czwarty krok zastępuje stałą tablicę bazą danych i ustala podział kodu na katalogi opisany
w @roz-przygotowanie[rozdziale]. Wszystko, co dotyczy listy zakupów, trafia do katalogu `src/items`,
a katalog `src/routes` zostaje na strony.

Aplikacja korzysta z SQLite, czyli bazy danych zapisanej w jednym pliku, oraz z biblioteki Prisma.

#pojecie("ORM (ang. object-relational mapping)")[
Biblioteka, która odwzorowuje tabele bazy danych na obiekty w kodzie. W Prismie tabele opisuje się
w pliku schematu, a Prisma tworzy je w bazie i generuje klienta, czyli typowany kod do zapytań.
Zapytanie `prisma.item.findMany()` zwraca tablicę obiektów, których typ wynika z modelu w schemacie.
]

#krok[
Uruchomienie gałęzi (od tego kroku): plik `.env` nie jest w repozytorium, więc trzeba go utworzyć
z `.env.example`. Potem `npm install` generuje klienta Prismy, a dwa skrypty tworzą bazę
i wypełniają ją danymi startowymi.
```bat
copy .env.example .env
npm install
npm run db:migrate
npm run db:seed
npm run dev
```
W systemach Linux i macOS pierwsze polecenie ma postać `cp .env.example .env`.
]

== Instalacja i inicjalizacja

```bat
npm install --save-dev prisma@7
npm install @prisma/client@7 @prisma/adapter-better-sqlite3@7
npx prisma init --datasource-provider sqlite --no-skills
```

Wersja `@7` jest podana jawnie, bo znacznik `latest` Prismy w rejestrze npm wskazuje testową wersję 8.0.
Pakiet `prisma` zawiera narzędzia wiersza poleceń, więc jest zależnością deweloperską. Klient
`@prisma/client` i adapter `@prisma/adapter-better-sqlite3` (sterownik bazy SQLite dla klienta)
są potrzebne w działającej aplikacji. npm może przy tym wypisać ostrzeżenie o skryptach
instalacyjnych pakietów (`install-scripts`), które nie przerywa instalacji.

Polecenie `prisma init` z opcją `--datasource-provider sqlite` przygotowuje projekt do pracy z SQLite.
Opcja `--no-skills` ogranicza wynik polecenia do plików potrzebnych aplikacji. Przy budowie od zera polecenie tworzy:

- `prisma/schema.prisma`, czyli schemat bazy,
- `prisma7.config.ts` z konfiguracją narzędzi Prismy,
- plik `.env` ze zmienną `DATABASE_URL="file:./dev.db"`,
- wpis `/src/generated/prisma` w pliku `.gitignore`.

#plik(4, "prisma/schema.prisma")
```prisma
generator client {
  provider = "prisma-client"
  output   = "../src/generated/prisma"
}

datasource db {
  provider = "sqlite"
}

model Item {
  id     Int     @id @default(autoincrement())
  name   String
  bought Boolean @default(false)
}
```

Blok `generator` mówi, że kod klienta trafi do katalogu `src/generated/prisma`. Blok `datasource` wskazuje
rodzaj bazy. Model `Item` dopisuje się ręcznie. Pole `id` jest liczbą całkowitą i kluczem głównym
(`@id`), a kolejne numery nadaje baza (`@default(autoincrement())`); pole `name` to tekst, a `bought`
to wartość logiczna z wartością domyślną `false`. Składnię schematu opisuje strona
#dok("https://www.prisma.io/docs/orm/prisma-schema/overview")[Prisma Schema].

#plik(4, "prisma7.config.ts")
```ts
import { defineConfig } from 'prisma/config'

// Node wczytuje zmienne z pliku .env do process.env
process.loadEnvFile()

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: {
    path: 'prisma/migrations',
    seed: 'node prisma/seed.ts',
  },
  datasource: {
    url: process.env['DATABASE_URL'],
  },
})
```

Konfiguracja mówi, gdzie jest schemat, gdzie zapisywać migracje i skąd wziąć adres bazy. Plik wygenerowany
przez `prisma init` zaczyna się od komentarza i instrukcji `import 'dotenv/config'`, która wymaga biblioteki
`dotenv`. Node wczytuje plik `.env` bez tej biblioteki. Funkcja `process.loadEnvFile()` umieszcza zmienne
z tego pliku w `process.env`, dlatego w projekcie zastępuje komentarz i import. Gdy pliku `.env` nie ma, funkcja kończy się
błędem, więc po sklonowaniu repozytorium `.env` trzeba utworzyć przed `npm install`. Pole `seed` dopisuje się
ręcznie przy danych startowych (podrozdział o danych startowych poniżej).

== Pliki `.env` i `.env.example`

Plik `.env` przechowuje ustawienia zależne od komputera, na którym działa aplikacja, np. adres bazy,
a później sekrety. Nie trafia do repozytorium; generator TanStacka umieścił go w `.gitignore`.
Do repozytorium trafia jego wzór `.env.example` z listą potrzebnych zmiennych. Kto pobierze projekt,
kopiuje go do `.env` i uzupełnia wartości. Przy budowie od zera wzór powstaje poleceniem
`copy .env .env.example` (Linux i macOS: `cp .env .env.example`), po którym w kopii zostaje tylko wiersz z adresem bazy:

#plik(4, ".env.example")
```
DATABASE_URL="file:./dev.db"
```

Plik bazy także jest lokalny, dlatego na końcu `.gitignore` dopisano wzorzec `*.db`:

#plik(4, ".gitignore")
```
/src/generated/prisma

# baza SQLite do pracy lokalnej
*.db
```

== Migracja i klient

#pojecie("Migracja (ang. migration)")[
Zapisana w pliku zmiana struktury bazy danych. Polecenie `prisma migrate dev` porównuje schemat
z bazą, zapisuje różnicę jako plik SQL w katalogu `prisma/migrations` i wykonuje go. Migracje trafiają
do repozytorium, więc na każdym komputerze powstaje ta sama struktura bazy. Prisma zapisuje w bazie,
które migracje już wykonała, i przy kolejnym uruchomieniu wykonuje tylko nowe. Opis zawiera strona
#dok("https://www.prisma.io/docs/orm/prisma-migrate/getting-started")[Prisma Migrate].
]

Polecenia Prismy są zapisane w `package.json` jako skrypty:

#plik(4, "package.json")
```json
    "postinstall": "prisma generate",
    "db:migrate": "prisma migrate dev",
    "db:generate": "prisma generate",
    "db:seed": "prisma db seed",
```

```bat
npm run db:migrate -- --name items
npm run db:generate
```

Dwa myślniki `--` oddzielają opcje npm od opcji przekazywanych do skryptu, więc `--name items` trafia
do `prisma migrate dev` jako nazwa migracji. Pierwsze polecenie tworzy plik `dev.db` i migrację:

#plik(4, "prisma/migrations/20261127130238_items/migration.sql")
```sql
-- CreateTable
CREATE TABLE "Item" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "name" TEXT NOT NULL,
    "bought" BOOLEAN NOT NULL DEFAULT false
);
```

Polecenie `prisma generate` tworzy kod klienta w `src/generated/prisma`. W Prismie 7 `migrate dev`
nie generuje klienta samo, stąd osobny skrypt `db:generate`. Wygenerowany klient powstaje na każdym
komputerze osobno i nie trafia do repozytorium. Skrypt `postinstall` npm uruchamia sam po każdej
instalacji zależności, więc po sklonowaniu repozytorium klient powstaje już przy `npm install`.

== Klient bazy i funkcja serwerowa

#plik(4, "src/db.server.ts")
```ts
import { PrismaBetterSqlite3 } from '@prisma/adapter-better-sqlite3'
import { PrismaClient } from './generated/prisma/client.ts'

// Node wczytuje zmienne z pliku .env do process.env
process.loadEnvFile()

export const prisma = new PrismaClient({
  adapter: new PrismaBetterSqlite3({ url: process.env.DATABASE_URL }),
})
```

Plik tworzy jeden obiekt `PrismaClient` dla całej aplikacji. Adapter dostaje adres bazy ze zmiennej
`DATABASE_URL`. Wywołanie `process.loadEnvFile()` jest tu potrzebne, bo Vite nie umieszcza zmiennych z `.env`
w `process.env` kodu serwera. Importy w projekcie mają końcówkę `.ts`, na co pozwala opcja
`allowImportingTsExtensions` w `tsconfig.json`.

Funkcja `getItems` przeszła do nowego pliku i zamiast stałej tablicy zwraca wynik zapytania,
posortowany według identyfikatora:

#plik(4, "src/items/items.functions.ts")
```ts
import { createServerFn } from '@tanstack/react-start'
import { prisma } from '../db.server.ts'

export const getItems = createServerFn({ method: 'GET' }).handler(async () => {
  return prisma.item.findMany({ orderBy: { id: 'asc' } })
})
```

W pliku strony zostaje sam import; reszta pliku się nie zmienia:

#plik(4, "src/routes/index.tsx")
```tsx
import { createFileRoute } from '@tanstack/react-router'
import { getItems } from '../items/items.functions.ts'
```

#pojecie("Kod tylko dla serwera")[
Plik z końcówką `.server.ts` ma w TanStack Start konkretne znaczenie. Framework nie wysyła jego kodu
do przeglądarki i w kodzie przeglądarki podstawia w jego miejsce atrapę (ang. _mock_). Dostęp do bazy
zostaje na serwerze, dlatego zapytania umieszcza się w funkcjach serwerowych. Opis zawiera strona
#dok("https://tanstack.com/start/latest/docs/framework/react/guide/import-protection")[Import Protection].
]

== Dane startowe

#pojecie("Dane startowe (ang. seed)")[
Skrypt, który wypełnia pustą bazę danymi potrzebnymi do pracy i testów. Polecenie `prisma db seed`
uruchamia polecenie z pola `seed` konfiguracji Prismy. Opis zawiera strona
#dok("https://www.prisma.io/docs/orm/prisma-migrate/workflows/seeding")[Seeding].
]

#plik(4, "prisma/seed.ts")
```ts
import { prisma } from '../src/db.server.ts'

await prisma.item.deleteMany()
await prisma.item.createMany({
  data: [{ name: 'Mleko' }, { name: 'Chleb', bought: true }, { name: 'Jajka' }],
})
console.log('Dodano 3 produkty')
```

Skrypt usuwa istniejące produkty i dodaje trzy nowe, więc można go uruchamiać wielokrotnie. W konfiguracji
Prismy pole `seed: 'node prisma/seed.ts'` uruchamia go przez Node; Node 24 wykonuje plik TypeScript
bez osobnej kompilacji.

```bat
npm run db:seed
```

== Sprawdzenie

+ Uruchom `npm run db:seed` (wypisuje `Dodano 3 produkty`) i odśwież stronę. Lista zawiera Mleko, Chleb
  i Jajka z bazy.
+ Otwórz w WebStorm okno _Commit_ (Alt+0). Na liście zmian nie ma `.env`, `dev.db` ani `src/generated`,
  jest `.env.example`.
+ Na próbę dopisz w `src/routes/index.tsx` import `import { prisma } from '../db.server.ts'` i w komponencie
  wiersz `console.log(typeof prisma)`, po czym odśwież stronę. Terminal serwera wypisuje `object`,
  a zakładka _Console_ w DevTools `function`, czyli atrapę. Usuń oba wiersze.

= Dodawanie, odhaczanie i usuwanie <roz-zmiany>

#galaz(5)

Piąty krok dodaje zmiany na liście. Dane wpisane przez użytkownika trzeba sprawdzić na serwerze,
dlatego projekt dostaje bibliotekę Zod.

```bat
npm install zod
```

== Schematy Zod

#pojecie("Schemat Zod")[
Opis oczekiwanego kształtu danych zapisany w kodzie. Schemat sprawdza dowolną wartość i zwraca ją
po przekształceniach albo zgłasza błąd z listą niezgodności. TypeScript wyprowadza ze schematu typ
poprawnych danych. Metody schematów opisuje strona #dok("https://zod.dev/api")[Zod, Defining schemas].
]

#plik(5, "src/items/items.schema.ts")
```ts
import { z } from 'zod'

export const newItemSchema = z.object({
  name: z
    .string()
    .trim()
    .min(1, 'Wpisz nazwę produktu')
    .max(50, 'Nazwa może mieć najwyżej 50 znaków'),
})

export const itemIdSchema = z.object({ id: z.number() })
```

Nazwa nowego produktu to tekst, z którego `.trim()` usuwa spacje na początku i końcu; po tej zmianie
ma mieć od 1 do 50 znaków, a każde ograniczenie ma polski komunikat. Drugi schemat opisuje obiekt
z identyfikatorem produktu.

== Funkcje zmieniające dane

#plik(5, "src/items/items.functions.ts")
```ts
export const createItem = createServerFn({ method: 'POST' })
  .validator(newItemSchema)
  .handler(async ({ data }) => {
    await prisma.item.create({ data: { name: data.name } })
  })

export const toggleBought = createServerFn({ method: 'POST' })
  .validator(itemIdSchema)
  .handler(async ({ data }) => {
    const item = await prisma.item.findUnique({ where: { id: data.id } })
    if (item) {
      await prisma.item.update({
        where: { id: item.id },
        data: { bought: !item.bought },
      })
    }
  })

export const deleteItem = createServerFn({ method: 'POST' })
  .validator(itemIdSchema)
  .handler(async ({ data }) => {
    await prisma.item.delete({ where: { id: data.id } })
  })
```

Funkcje zmieniające dane mają metodę `POST`. Metoda `.validator(schemat)` dodaje walidator,
który na serwerze sprawdza dane przed wykonaniem funkcji obsługi. Funkcja obsługi dostaje je w polu `data`, a ich typ
wynika ze schematu. Funkcja `createItem` dodaje produkt, `toggleBought` odczytuje produkt i zapisuje
przeciwną wartość pola `bought`, a `deleteItem` usuwa produkt.

== Formularz i lista

#plik(5, "src/routes/index.tsx")
```tsx
import { createFileRoute, useRouter } from '@tanstack/react-router'
import { useState, type SubmitEvent } from 'react'
import {
  createItem,
  deleteItem,
  getItems,
  toggleBought,
} from '../items/items.functions.ts'

export const Route = createFileRoute('/')({
  loader: () => getItems(),
  component: ShoppingList,
})

function ShoppingList() {
  const items = Route.useLoaderData()
  const router = useRouter()
  const [name, setName] = useState('')
  const [error, setError] = useState('')

  const left = items.filter((item) => !item.bought).length

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    try {
      await createItem({ data: { name } })
      setName('')
      setError('')
      // po zmianie w bazie loader pobiera liste od nowa
      await router.invalidate()
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Nie udało się dodać')
    }
  }

  async function handleToggle(id: number) {
    await toggleBought({ data: { id } })
    await router.invalidate()
  }

  async function handleDelete(id: number) {
    await deleteItem({ data: { id } })
    await router.invalidate()
  }
```

Funkcję serwerową wywołuje się z obiektem, w którym pole `data` zawiera dane wejściowe. Zmienna `left`
liczy produkty, które zostały do kupienia. Funkcja `handleSubmit` dostaje zdarzenie wysłania formularza
typu `SubmitEvent<HTMLFormElement>` z Reacta; `event.preventDefault()` zatrzymuje domyślne wysłanie
formularza przez przeglądarkę. Błąd zgłoszony przez funkcję serwerową trafia do bloku `catch`
i jego komunikat pojawia się pod formularzem.

#pojecie("Unieważnienie danych routera, router.invalidate()")[
Wywołanie `router.invalidate()` oznacza dane załadowane przez router jako nieaktualne. Router wykonuje
wtedy ponownie loadery bieżących tras, więc lista pokazuje aktualny stan bazy. Obiekt routera zwraca
hook `useRouter()`.
]

Widok zawiera formularz, listę z polem wyboru i przyciskiem przy każdym produkcie oraz licznik:

#plik(5, "src/routes/index.tsx")
```tsx
      <form onSubmit={handleSubmit}>
        <input
          aria-label="Nazwa produktu"
          required
          maxLength={50}
          pattern=".*\S.*"
          title="Wpisz nazwę produktu"
          value={name}
          onChange={(e) => setName(e.target.value)}
        />
        <button type="submit">Dodaj</button>
      </form>
      {error && <p role="alert">{error}</p>}
      {items.length === 0 && <p>Lista jest pusta.</p>}
      <ul>
        {items.map((item) => (
          <li key={item.id}>
            <label className={item.bought ? 'bought' : ''}>
              <input
                type="checkbox"
                checked={item.bought}
                onChange={() => handleToggle(item.id)}
              />
              {item.name}
            </label>
            <button
              aria-label={`Usuń ${item.name}`}
              onClick={() => handleDelete(item.id)}
            >
              Usuń
            </button>
          </li>
        ))}
      </ul>
      <p>Zostało do kupienia: {left}</p>
```

Atrybuty pola nazwy sprawdzają dane już w przeglądarce: `required` wymaga wypełnienia, `maxLength`
ogranicza długość do 50 znaków, a `pattern=".*\S.*"` wymaga co najmniej jednego znaku innego niż
odstęp, więc odrzuca same spacje. Treść atrybutu `title` przeglądarka dołącza do komunikatu o błędnym
formacie. Te sprawdzenia są wygodne dla użytkownika, ale pomija je każdy, kto wyśle żądanie z pominięciem
formularza. Dlatego Zod sprawdza dane jeszcze raz na serwerze.

== Funkcja serwerowa jako żądanie HTTP

Wywołanie funkcji serwerowej w komponencie wygląda jak wywołanie zwykłej funkcji, a w rzeczywistości
jest żądaniem HTTP. Widać to w DevTools, w zakładce _Network_. Pole filtru z tekstem `_serverFn`
pozostawia na liście tylko wywołania funkcji serwerowych. Po kliknięciu pola wyboru przy produkcie
pojawiają się dwa żądania:

- `POST` na adres zaczynający się od `/_serverFn/`, ze statusem 200. Dalsza część adresu to identyfikator
  funkcji zakodowany w odmianie base64 dla adresów URL (base64url). Po zdekodowaniu zawiera ścieżkę pliku
  i nazwę funkcji:
  ```json
  {"file":"/src/items/items.functions.ts?tss-serverfn-split",
   "export":"toggleBought_createServerFn_handler"}
  ```
- W nagłówkach żądania są `content-type: application/json` oraz `x-tsr-serverfn: true`, który informuje
  serwer, że to wywołanie funkcji serwerowej. Zakładka _Payload_ pokazuje identyfikator produktu
  w treści żądania, a zakładka _Response_ odpowiedź serwera w formacie JSON z polem `result`. Dane są
  zapisane w formacie biblioteki seroval (pola `t`, `i`, `p`), która przenosi także typy spoza JSON,
  np. daty.
- `GET` do funkcji `getItems`, wysłany przez `router.invalidate()`. Zakładka _Initiator_ pokazuje,
  że wywołanie zaczęło się w funkcji `handleToggle` w komponencie strony. Odpowiedź zawiera aktualną
  listę produktów.

== Sprawdzenie

+ Dodaj „Masło”, odhacz „Mleko” i usuń „Jajka”. Lista i licznik „Zostało do kupienia” zmieniają się od razu.
+ Kliknij „Dodaj” przy pustym polu. Przeglądarka pokazuje dymek „Wypełnij to pole.” i niczego nie wysyła.
+ Otwórz DevTools, zakładkę _Network_, wpisz w polu filtra `_serverFn` i kliknij pole wyboru przy produkcie.
  Na liście pojawiają się dwa żądania: `POST` (`toggleBought`) i `GET` (`getItems`).

= Własny hook <roz-hook>

#galaz(6)

Komponent strony zawiera dużo logiki: odczyt danych, trzy funkcje obsługi zmian i licznik. Szósty
krok przenosi ją do własnego hooka (ang. _custom hook_), czyli funkcji o nazwie zaczynającej się od `use`,
która korzysta z innych hooków Reacta i zwraca dane oraz funkcje dla komponentu. Aplikacja działa
potem tak samo jak w kroku 5.

#plik(6, "src/items/useShoppingList.ts")
```ts
import { getRouteApi, useRouter } from '@tanstack/react-router'
import { createItem, deleteItem, toggleBought } from './items.functions.ts'

// dostep do danych trasy z pliku innego niz plik trasy
const route = getRouteApi('/')

function useShoppingList() {
  const items = route.useLoaderData()
  const router = useRouter()

  const left = items.filter((item) => !item.bought).length

  // po kazdej zmianie w bazie loader pobiera liste od nowa
  async function addItem(name: string) {
    await createItem({ data: { name } })
    await router.invalidate()
  }

  async function toggleItem(id: number) {
    await toggleBought({ data: { id } })
    await router.invalidate()
  }

  async function removeItem(id: number) {
    await deleteItem({ data: { id } })
    await router.invalidate()
  }

  return { items, left, addItem, toggleItem, removeItem }
}

export default useShoppingList
```

Hook potrzebuje danych z loadera, a jego plik nie jest plikiem trasy. Funkcja `getRouteApi` przyjmuje
identyfikator trasy, tutaj `'/'` dla strony głównej, i zwraca obiekt z tymi samymi hookami, które ma
obiekt `Route`, np. `useLoaderData`. Hook nie importuje pliku trasy, więc nie powstaje import cykliczny
(plik trasy importuje hook, a hook plik trasy). TypeScript sprawdza, czy trasa o podanym identyfikatorze istnieje.

W komponencie zostają widok i stan formularza, czyli wpisywana nazwa i komunikat błędu:

#plik(6, "src/routes/index.tsx")
```tsx
import { createFileRoute } from '@tanstack/react-router'
import { useState, type SubmitEvent } from 'react'
import { getItems } from '../items/items.functions.ts'
import useShoppingList from '../items/useShoppingList.ts'

export const Route = createFileRoute('/')({
  loader: () => getItems(),
  component: ShoppingList,
})

function ShoppingList() {
  const { items, left, addItem, toggleItem, removeItem } = useShoppingList()
  const [name, setName] = useState('')
  const [error, setError] = useState('')

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    try {
      await addItem(name)
      setName('')
      setError('')
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Nie udało się dodać')
    }
  }
```

W widoku wywołania `handleToggle` i `handleDelete` zastąpiły funkcje `toggleItem` i `removeItem` z hooka.

== Sprawdzenie

+ Dodaj, odhacz i usuń produkt. Lista działa tak jak w kroku 5, a terminal serwera nie zgłasza błędów.

= Better Auth <roz-better-auth>

#galaz(7)

Lista jest na razie wspólna dla wszystkich. Żeby każdy użytkownik miał własną, aplikacja potrzebuje kont.
Biblioteka Better Auth obsługuje rejestrację, logowanie i sesje, a dane zapisuje w tej samej bazie przez
Prismę. Bibliotekę można podłączyć na kilka sposobów, np. tak, żeby wystawiła własne adresy HTTP
dla swojej biblioteki działającej w przeglądarce. W tym projekcie aplikacja wywołuje jej interfejs
programistyczny, obiekt `auth.api`, z własnych funkcji serwerowych, więc komunikacja z serwerem
przebiega tak samo jak przy liście. Siódmy krok dodaje konfigurację i tabele kont; logowanie
pojawia się w @roz-logowanie[rozdziale].

#krok[
Uruchomienie gałęzi (od tego kroku): w `.env` musi być sekret Better Auth. Polecenie `npx auth secret`
wypisuje wiersz `BETTER_AUTH_SECRET=...`, który należy wpisać do `.env` w miejsce pustego sekretu
skopiowanego z `.env.example`. Jeśli `.env` pochodzi z wcześniejszej gałęzi, trzeba w nim dopisać
obie nowe zmienne z `.env.example`. Potem:
```bat
npm install
npm run db:migrate
npm run db:seed
```
]

== Instalacja i sekret

```bat
npm install better-auth argon2
npx auth secret
```

#pojecie("Skrót hasła (ang. password hash)")[
Hasła nie zapisuje się w bazie wprost. Zapisuje się jego skrót, czyli wynik funkcji, z którego nie da się
odtworzyć hasła. Przy logowaniu liczy się skrót wpisanego hasła i porównuje go z zapisanym. Argon2 to
algorytm liczący takie skróty, celowo kosztowny obliczeniowo, a pakiet `argon2` udostępnia go w Node.
]

Better Auth potrzebuje sekretu, czyli długiego losowego ciągu znaków, którym podpisuje swoje dane.
Polecenie `npx auth secret` wypisuje go w postaci wiersza `BETTER_AUTH_SECRET=...`. Wiersz trafia do `.env`,
obok zmiennej `BETTER_AUTH_URL` z adresem aplikacji. Wzór pliku dostaje obie zmienne, z pustym sekretem:

#plik(7, ".env.example")
```
DATABASE_URL="file:./dev.db"
# wygeneruj wlasny poleceniem: npx auth secret
BETTER_AUTH_SECRET=""
BETTER_AUTH_URL="http://localhost:3000"
```

== Konfiguracja

#plik(7, "src/auth/auth.server.ts")
```ts
import argon2 from 'argon2'
import { betterAuth } from 'better-auth'
import { prismaAdapter } from 'better-auth/adapters/prisma'
import { tanstackStartCookies } from 'better-auth/tanstack-start'
import { prisma } from '../db.server.ts'

export const auth = betterAuth({
  database: prismaAdapter(prisma, { provider: 'sqlite' }),
  emailAndPassword: {
    enabled: true,
    password: {
      hash: (password) => argon2.hash(password),
      verify: ({ hash, password }) => argon2.verify(hash, password),
    },
  },
  // ustawia ciasteczko sesji w odpowiedzi funkcji serwerowej
  plugins: [tanstackStartCookies()],
})
```

- `database` wskazuje adapter Prismy z klientem aplikacji i rodzajem bazy, więc konta trafiają do tej samej
  bazy co produkty,
- `emailAndPassword` włącza logowanie adresem e-mail i hasłem; funkcje `hash` i `verify` liczą
  i sprawdzają skrót algorytmem argon2
  (#dok("https://www.better-auth.com/docs/authentication/email-password")[Email & Password]),
- wtyczka `tanstackStartCookies()` sprawia, że ciasteczko sesji ustawione przez Better Auth trafia
  do odpowiedzi funkcji serwerowej
  (#dok("https://www.better-auth.com/docs/integrations/tanstack")[TanStack Start Integration]).

Plik ma końcówkę `.server.ts`, bo konfiguracja i biblioteka argon2 mają działać wyłącznie na serwerze.

== Tabele kont

Tabele potrzebne bibliotece opisuje jej własne narzędzie wiersza poleceń:

```bat
npx auth generate --config src/auth/auth.server.ts -y
npm run db:migrate -- --name auth
npm run db:generate
```

Polecenie `npx auth generate` czyta konfigurację z pliku wskazanego opcją `--config` i dopisuje do
`prisma/schema.prisma` cztery modele. `User` przechowuje użytkownika z adresem e-mail i nazwą,
`Session` sesje (opisane w @roz-logowanie[rozdziale]), `Account` sposób logowania, a przy logowaniu
hasłem także skrót hasła. `Verification` służy do jednorazowych kodów, np. do potwierdzania adresu
e-mail. Model `User` wygląda następująco:

#plik(7, "prisma/schema.prisma")
```prisma
model User {
  id            String    @id
  name          String
  email         String
  emailVerified Boolean   @default(false)
  image         String?
  createdAt     DateTime  @default(now())
  updatedAt     DateTime  @updatedAt
  sessions      Session[]
  accounts      Account[]

  @@unique([email])
  @@map("user")
}
```

Znak `?` po typie oznacza pole opcjonalne, `Session[]` to lista powiązanych sesji (druga strona relacji),
`@@unique([email])` zabrania dwóch kont z tym samym adresem, a `@@map("user")` nadaje tabeli nazwę
`user` pisaną małymi literami. Migracja `auth` tworzy cztery tabele z indeksami
(#link(gh(7, "prisma/migrations/20261127130939_auth/migration.sql"))[`migration.sql`]).

== Konto w danych startowych

#plik(7, "prisma/seed.ts")
```ts
import { auth } from '../src/auth/auth.server.ts'
import { prisma } from '../src/db.server.ts'

// usuniecie uzytkownikow usuwa tez ich konta i sesje (onDelete: Cascade)
await prisma.user.deleteMany()
await prisma.item.deleteMany()
await auth.api.signUpEmail({
  body: {
    email: 'ala@example.com',
    password: 'haslo1234',
    name: 'ala@example.com',
  },
})
// signUpEmail od razu loguje, a seed nie potrzebuje sesji
await prisma.session.deleteMany()
await prisma.item.createMany({
  data: [{ name: 'Mleko' }, { name: 'Chleb', bought: true }, { name: 'Jajka' }],
})
console.log('Dane startowe: ala@example.com / haslo1234, 3 produkty')
```

Po zmianie skryptu dane startowe ładuje polecenie `npm run db:seed`. Konto zakłada funkcja `auth.api.signUpEmail`, ta sama, której użyje aplikacja, więc hasło zostaje zapisane
jak przy zwykłej rejestracji. Opcja `onDelete: Cascade` w modelach `Session` i `Account` sprawia, że
usunięcie użytkownika usuwa też jego sesje i konta.

== Sprawdzenie

+ Uruchom `npm run db:seed`. Polecenie wypisuje `Dane startowe: ala@example.com / haslo1234, 3 produkty`.
+ Dwukrotnie kliknij plik `dev.db` w drzewie projektu i zatwierdź okno _Data Sources and Drivers_
  przyciskiem _OK_. W konsoli SQL, która się otworzy, wpisz poniższe zapytanie i uruchom je skrótem Ctrl+Enter:
  ```sql
  select "providerId", password from account
  ```
  W oknie _Services_ wartość kolumny `password` zaczyna się od `$argon2id$`. W bazie jest tylko skrót hasła.

= Logowanie, rejestracja i wylogowanie <roz-logowanie>

#galaz(8)

Ósmy krok dodaje stronę logowania, funkcje serwerowe kont i informację o zalogowanym użytkowniku
dostępną w całej aplikacji.

#pojecie("Sesja i ciasteczko (ang. session, cookie)")[
Po zalogowaniu serwer zapisuje w tabeli sesji losowy token i odsyła go przeglądarce w ciasteczku.
Ciasteczko to mała porcja danych, którą przeglądarka przechowuje i sama dołącza do każdego kolejnego
żądania do tej samej aplikacji. Serwer odnajduje token w bazie i wie, kto wysłał żądanie.
Opis zawiera strona #dok("https://www.better-auth.com/docs/concepts/session-management")[Session Management].
]

== Schemat i odczyt sesji

#plik(8, "src/auth/auth.schema.ts")
```ts
import { z } from 'zod'

export const credentialsSchema = z.object({
  email: z.email('Niepoprawny e-mail'),
  password: z.string().min(8, 'Hasło musi mieć co najmniej 8 znaków'),
})
```

#plik(8, "src/auth/auth.server.ts")
```ts
export async function findCurrentUser() {
  const session = await auth.api.getSession({ headers: getRequestHeaders() })
  return session?.user ?? null
}
```

Funkcja `getRequestHeaders()` z `@tanstack/react-start/server` zwraca nagłówki bieżącego żądania HTTP.
Better Auth znajduje w nich ciasteczko sesji, sprawdza sesję w bazie i zwraca ją razem z użytkownikiem.
Operator `?.` zwraca `undefined`, gdy sesji nie ma, a `??` zamienia tę wartość na `null`.

== Funkcje serwerowe kont

#plik(8, "src/auth/auth.functions.ts")
```ts
import { createServerFn } from '@tanstack/react-start'
import { getRequestHeaders } from '@tanstack/react-start/server'
import { credentialsSchema } from './auth.schema.ts'
import { auth, findCurrentUser } from './auth.server.ts'

export const getUser = createServerFn({ method: 'GET' }).handler(async () => {
  return findCurrentUser()
})

export const signUp = createServerFn({ method: 'POST' })
  .validator(credentialsSchema)
  .handler(async ({ data }) => {
    try {
      // Better Auth wymaga nazwy uzytkownika, wiec zapisujemy tam e-mail
      await auth.api.signUpEmail({ body: { ...data, name: data.email } })
    } catch {
      throw new Error('Nie udało się założyć konta, e-mail może być zajęty')
    }
  })

export const signIn = createServerFn({ method: 'POST' })
  .validator(credentialsSchema)
  .handler(async ({ data }) => {
    try {
      await auth.api.signInEmail({ body: data })
    } catch {
      throw new Error('Zły e-mail lub hasło')
    }
  })

export const signOut = createServerFn({ method: 'POST' }).handler(async () => {
  await auth.api.signOut({ headers: getRequestHeaders() })
})
```

Funkcja `getUser` zwraca zalogowanego użytkownika albo `null`. Funkcje `signUp` i `signIn` przyjmują dane
sprawdzone schematem i wywołują rejestrację albo logowanie w Better Auth. Komunikaty błędów biblioteki
są po angielsku, dlatego blok `catch` zgłasza własny błąd z polskim komunikatem. Better Auth wymaga
nazwy użytkownika, więc przy rejestracji trafia do niej adres e-mail. Funkcja `signOut` kończy sesję
wskazaną przez ciasteczko z nagłówków żądania.

== Formularz logowania

#plik(8, "src/auth/useLoginForm.ts")
```ts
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
```

Formularz ma dwa przyciski wysyłające. Zdarzenie przeglądarki `event.nativeEvent` ma pole `submitter`,
które wskazuje przycisk użyty do wysłania; jego atrybut `value` decyduje, czy hook wywoła `signUp`,
czy `signIn`. Po sukcesie `router.invalidate()` odświeża dane routera, bo zmieniła się sesja,
a `router.navigate({ to: '/' })` przechodzi na listę z poziomu kodu.

#plik(8, "src/routes/login.tsx")
```tsx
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
```

Plik `login.tsx` w katalogu `src/routes` tworzy stronę pod ścieżką `/login`. Przy budowie od zera warto
utworzyć go jako pusty plik przy działającym `npm run dev`. Serwer deweloperski od razu wpisuje do niego
szkielet trasy z `createFileRoute('/login')` i tekstem `Hello "/login"!` oraz dopisuje nową trasę do
`routeTree.gen.ts`, więc TypeScript zna już tę ścieżkę. Szkielet zastępuje się potem stroną logowania.

== Użytkownik w całej aplikacji

#plik(8, "src/routes/__root.tsx")
```tsx
export const Route = createRootRoute({
  // wynik trafia do kontekstu wszystkich tras potomnych
  beforeLoad: async () => ({ user: await getUser() }),
```

#pojecie("beforeLoad i kontekst trasy (ang. route context)")[
Funkcja `beforeLoad` w opisie trasy wykonuje się przed loaderem, przy każdym wejściu na stronę i przy
każdym przejściu między stronami. Obiekt, który zwraca, trafia do kontekstu trasy. Kontekst to obiekt,
który router przekazuje w dół drzewa tras, więc kontekst trasy głównej widzą wszystkie pozostałe trasy.
Przy pierwszym wejściu `beforeLoad` wykonuje się na serwerze, który ma ciasteczko z żądania; przy
przejściach w przeglądarce oznacza to jedno dodatkowe żądanie `getUser`. Opis zawiera strona
#dok("https://tanstack.com/router/latest/docs/framework/react/guide/router-context")[Router Context].
]

#plik(8, "src/routes/__root.tsx")
```tsx
function RootDocument({ children }: { children: React.ReactNode }) {
  const { user } = Route.useRouteContext()
  const router = useRouter()

  async function handleLogout() {
    await signOut()
    await router.navigate({ to: '/login' })
    await router.invalidate()
  }

  return (
    <html lang="pl">
      <head>
        <HeadContent />
      </head>
      <body>
        <nav>
          <Link to="/">Lista zakupów</Link>
          {user && (
            <>
              <span>{user.email}</span>
              <button onClick={handleLogout}>Wyloguj</button>
            </>
          )}
        </nav>
        <main>{children}</main>
```

Komponent odczytuje kontekst przez `Route.useRouteContext()`. Funkcja `handleLogout` kończy sesję,
przechodzi na stronę logowania i unieważnia dane routera. Komponent `Link` to nawigacja zapisana
w widoku. Generuje zwykły odnośnik `<a>`, ale po kliknięciu zmienia stronę bez przeładowania dokumentu.
Drugi sposób nawigacji, z poziomu kodu, to `router.navigate` w hooku `useLoginForm`. Oba przyjmują
w polu `to` tylko ścieżki z wygenerowanego drzewa tras (@jak-trasy[podrozdział]), więc literówka
w ścieżce jest błędem TypeScriptu. Nazwy `Link`
i `useRouter` doszły do importu z `@tanstack/react-router`, a `getUser` i `signOut` są importowane
z `../auth/auth.functions.ts`.

== Sprawdzenie

+ Otwórz `http://localhost:3000/login`, wpisz `ala@example.com` i błędne hasło. Pod formularzem pojawia się
  „Zły e-mail lub hasło”. Z hasłem `haslo1234` strona przechodzi na listę, a w nawigacji jest adres e-mail
  i przycisk „Wyloguj”.
+ Otwórz DevTools, zakładkę _Application_, w lewym panelu _Cookies_ i `http://localhost:3000`. Jest tam
  ciasteczko `better-auth.session_token` z zaznaczonym polem _HttpOnly_.
+ Na stronie `/login`, przy otwartej zakładce _Network_, najedź myszą na link „Lista zakupów”. Żądania
  `getUser` i `getItems` pojawiają się jeszcze przed kliknięciem.
+ Kliknij „Wyloguj”. Adres e-mail znika z nawigacji, ale lista pod `/` jest nadal dostępna; ochronę dodaje
  krok 9.

= Każdy widzi tylko swoją listę <roz-wlasciciel>

#galaz(9)

Ostatni krok przypisuje każdy produkt do właściciela, ogranicza zapytania do produktów zalogowanego
użytkownika i przekierowuje niezalogowanych na stronę logowania.

#krok[
Uruchomienie gałęzi: plik `dev.db` nie jest śledzony przez git, więc zostaje po przejściu z gałęzi 8
i zawiera produkty bez właściciela, na których nowa migracja się nie wykona. Bazę należy utworzyć
od nowa przy zatrzymanym serwerze (w systemie Windows działający serwer blokuje plik bazy):
```bat
del dev.db
npm install
npm run db:migrate
npm run db:seed
npm run dev
```
W systemach Linux i macOS plik bazy usuwa polecenie `rm dev.db`.
]

== Właściciel produktu

#plik(9, "prisma/schema.prisma")
```prisma
model Item {
  id     Int     @id @default(autoincrement())
  name   String
  bought Boolean @default(false)
  userId String
  user   User    @relation(fields: [userId], references: [id], onDelete: Cascade)
}
```

Pole `userId` przechowuje identyfikator właściciela, a pole `user` opisuje relację. Argument `fields` wskazuje
kolumnę w tabeli `Item`, a `references` kolumnę `id` w tabeli `user`. Opcja `onDelete: Cascade` oznacza,
że usunięcie użytkownika usuwa też jego produkty. Model `User` dostał drugą stronę relacji, pole
`items Item[]`. Po zapisaniu pliku WebStorm może dopisać to pole sam; w przeciwnym razie należy je dopisać ręcznie.

Przy budowie od zera migracja na bazie z kroku 8 kończy się błędem:

```bat
npm run db:migrate -- --name item_owner
```

#konsola(```
Added the required column `userId` to the `Item` table without a default value.
There are 3 rows in this table, it is not possible to execute this step.
```)

Nowa kolumna jest wymagana i nie ma wartości domyślnej, a istniejące produkty nie mają właściciela,
więc nie wiadomo, jaką wartość wpisać w nowej kolumnie. Baza deweloperska zawiera tylko dane testowe, dlatego najprościej
utworzyć ją od nowa. W tym celu należy zatrzymać serwer, usunąć `dev.db` i uruchomić migrację ponownie. Prisma tworzy nową
bazę i wykonuje po kolei wszystkie trzy migracje (w systemach Linux i macOS zamiast `del` służy `rm`):

```bat
del dev.db
npm run db:migrate -- --name item_owner
npm run db:generate
npm run db:seed
```

Polecenie `npm run db:seed` należy wykonać po zmianie skryptu danych startowych opisanej poniżej.

Plik #link(gh(9, "prisma/migrations/20261127131144_item_owner/migration.sql"))[`migration.sql`]
tej migracji zaczyna się komentarzem `Warnings`, który mówi, że dodanie wymaganej kolumny
bez wartości domyślnej nie jest możliwe, jeśli tabela nie jest pusta. SQLite nie pozwala dodać takiej kolumny
do istniejącej tabeli, dlatego dalsza część migracji tworzy tabelę `new_Item`, kopiuje do niej dane
i zastępuje nią starą tabelę.

#plik(9, "prisma/seed.ts")
```ts
// usuniecie uzytkownikow usuwa tez ich produkty, konta i sesje (onDelete: Cascade)
await prisma.user.deleteMany()
const { user } = await auth.api.signUpEmail({
  body: {
    email: 'ala@example.com',
    password: 'haslo1234',
    name: 'ala@example.com',
  },
})
await prisma.item.createMany({
  data: [
    { name: 'Mleko', userId: user.id },
    { name: 'Chleb', bought: true, userId: user.id },
    { name: 'Jajka', userId: user.id },
  ],
})
```

Wynik `signUpEmail` zawiera utworzonego użytkownika, więc produkty startowe należą do konta Ali.

== Kontrola na serwerze

#plik(9, "src/auth/auth.server.ts")
```ts
export async function requireUser() {
  const user = await findCurrentUser()
  if (!user) {
    throw new Error('Zaloguj się')
  }
  return user
}
```

#plik(9, "src/items/items.functions.ts")
```ts
// kazde zapytanie dotyczy tylko produktow zalogowanego uzytkownika
export const getItems = createServerFn({ method: 'GET' }).handler(async () => {
  const user = await requireUser()
  return prisma.item.findMany({
    where: { userId: user.id },
    orderBy: { id: 'asc' },
    select: { id: true, name: true, bought: true },
  })
})

export const createItem = createServerFn({ method: 'POST' })
  .validator(newItemSchema)
  .handler(async ({ data }) => {
    const user = await requireUser()
    await prisma.item.create({ data: { name: data.name, userId: user.id } })
  })

export const toggleBought = createServerFn({ method: 'POST' })
  .validator(itemIdSchema)
  .handler(async ({ data }) => {
    const user = await requireUser()
    const item = await prisma.item.findFirst({
      where: { id: data.id, userId: user.id },
    })
    if (item) {
      await prisma.item.update({
        where: { id: item.id },
        data: { bought: !item.bought },
      })
    }
  })

export const deleteItem = createServerFn({ method: 'POST' })
  .validator(itemIdSchema)
  .handler(async ({ data }) => {
    const user = await requireUser()
    await prisma.item.deleteMany({ where: { id: data.id, userId: user.id } })
  })
```

Każda funkcja zaczyna od `requireUser()`, a każde zapytanie ma warunek `userId: user.id`. Identyfikator
pochodzi z sesji odczytanej na serwerze, więc przeglądarka nie może go podmienić. Ta kontrola jest
potrzebna niezależnie od przekierowania opisanego dalej, bo każdą funkcję serwerową da się wywołać
zwykłym żądaniem HTTP, co widać w zakładce _Network_ w @roz-zmiany[rozdziale].

Kilka zapytań zmieniło postać. Dla identyfikatora produktu innego użytkownika `findFirst` w `toggleBought`
nie znajduje żadnego wiersza, więc funkcja niczego nie zmienia. W `deleteItem` zapytanie `deleteMany`
usuwa w takiej sytuacji zero wierszy i nie zgłasza błędu, a `delete` z poprzedniej wersji zgłasza błąd,
gdy nie znajdzie wiersza. Pole `select` w `getItems` wybiera
kolumny wysyłane do przeglądarki, więc odpowiedź nie zawiera `userId`.

== Trasa chroniona

#plik(9, "src/routes/_authed.tsx")
```tsx
import { createFileRoute, redirect } from '@tanstack/react-router'

// trasa bez wlasnego adresu: chroni wszystkie trasy w katalogu _authed
export const Route = createFileRoute('/_authed')({
  beforeLoad: ({ context }) => {
    if (!context.user) {
      throw redirect({ to: '/login' })
    }
  },
})
```

#pojecie("Trasa bez ścieżki (ang. pathless route)")[
Plik trasy, którego nazwa zaczyna się od podkreślnika, nie dodaje fragmentu do ścieżki. Taka trasa tylko
otacza inne trasy. Wszystkie pliki w katalogu o tej samej nazwie (`src/routes/_authed/`) stają się jej
trasami potomnymi. Router wykonuje najpierw `beforeLoad` trasy głównej, potem trasy `_authed`, a na końcu
loader strony, więc niezalogowany użytkownik nie dochodzi do pobierania listy. Zgłoszenie
`throw redirect({ to: '/login' })` przerywa ładowanie i przekierowuje (ang. _redirect_) na stronę logowania.
Wzorzec opisuje strona
#dok("https://tanstack.com/router/latest/docs/framework/react/guide/authenticated-routes")[Authenticated Routes].
]

Przy budowie od zera serwer deweloperski musi działać (`npm run dev`) w chwili tworzenia pliku
`_authed.tsx` i przenoszenia strony, bo to on wpisuje szkielet trasy i zmienia identyfikatory tras.
Strona z listą przeszła z `src/routes/index.tsx` do `src/routes/_authed/index.tsx`. Strona logowania
zostaje poza katalogiem `_authed` i jest dostępna dla wszystkich.

#plik(9, "src/routes/_authed/index.tsx")
```tsx
import { createFileRoute } from '@tanstack/react-router'
import { useState, type SubmitEvent } from 'react'
import { getItems } from '../../items/items.functions.ts'
import useShoppingList from '../../items/useShoppingList.ts'

export const Route = createFileRoute('/_authed/')({
  loader: () => getItems(),
  component: ShoppingList,
})
```

Plik najlepiej przenieść w WebStorm poleceniem _Refactor_, _Move_ (F6). Serwer deweloperski w tym samym
czasie zmienia w pliku identyfikator trasy na `'/_authed/'`, więc edytor może zgłosić konflikt między
swoją wersją pliku a wersją na dysku; należy wtedy wczytać wersję z dysku (_Load File System Changes_).
Po przeniesieniu oba importy muszą zaczynać się od `../../`, bo plik leży o jeden katalog głębiej;
w razie potrzeby należy je poprawić ręcznie. Ścieżka strony pozostaje `/`, a identyfikator trasy to
`/_authed/`. W `routeTree.gen.ts` trasa `_authed` ma tylko pole `id`, bez `path`, więc dokłada swoją nazwę
do identyfikatorów tras w swoim katalogu, ale nie do ich ścieżek. Dlatego hook wskazuje nową trasę:

#plik(9, "src/items/useShoppingList.ts")
```ts
// dostep do danych trasy z pliku innego niz plik trasy
const route = getRouteApi('/_authed/')
```

== Sprawdzenie

+ Bez logowania otwórz `http://localhost:3000`. Przeglądarka przechodzi na `/login`.
+ Zaloguj się jako `ala@example.com`. Widać trzy produkty Ali.
+ Wyloguj się i przyciskiem „Załóż konto” utwórz konto `bolek@example.com` (hasło co najmniej 8 znaków).
  Lista jest pusta. Dodaj „Kawa”, wyloguj się i zaloguj jako Ala: „Kawy” na jej liście nie ma.
+ Po zalogowaniu otwórz źródło strony (Ctrl+U). Produkty zalogowanej osoby są już w HTML.

= Podsumowanie <roz-podsumowanie>

== Wersja produkcyjna

Serwer deweloperski służy do pracy nad kodem: przeładowuje zmiany, pokazuje błędy TypeScriptu i nie
zmniejsza plików. Użytkownicy dostają wersję produkcyjną, zbudowaną raz i uruchamianą bez tych dodatków.
Przed jej uruchomieniem należy zatrzymać serwer deweloperski (Ctrl+C), bo obie wersje używają portu 3000.

```bat
npm run build
npm run preview -- --port 3000
```

Skrypt `build` zapisuje wersję produkcyjną w katalogu `dist`: w `dist/client` pliki wysyłane do
przeglądarki, w `dist/server` kod serwera. Na końcu `tsc --noEmit` sprawdza typy. Skrypt `preview`
uruchamia zbudowaną aplikację. Domyślnie nasłuchuje na porcie 4173; opcja `--port 3000` (przekazana
do Vite po `--`) zostawia port 3000, bo pod tym adresem Better Auth oczekuje aplikacji
(`BETTER_AUTH_URL` w `.env`). Wersja produkcyjna korzysta z tego samego pliku `.env` i tej samej bazy `dev.db`.

Aplikacja działa tak samo jak w trybie deweloperskim. Różnice widać w narzędziach deweloperskich: w zakładce
_Network_ jest kilka zmniejszonych plików JavaScript w miejsce wielu plików źródłowych, a po wprowadzeniu
błędu w kodzie nie pojawia się nakładka z błędami.

== Jak Start rozdziela kod serwera i przeglądarki

Funkcje serwerowe leżą w tych samych plikach co kod używany w przeglądarce, a mimo to dostęp do bazy
i liczenie skrótów haseł nie trafiają do przeglądarki. Rozdział wykonuje sam TanStack Start w czasie budowania.
Vite buduje aplikację dwa razy, osobno dla serwera (`dist/server`) i dla przeglądarki (`dist/client`),
a wtyczka `tanstackStart()` przetwarza każde wywołanie `createServerFn` inaczej w każdej z tych wersji:

- w wersji dla serwera zostaje cała funkcja, z walidatorem i funkcją obsługi,
- w wersji dla przeglądarki walidator i ciało funkcji obsługi znikają, a w ich miejscu jest krótka funkcja,
  która wysyła żądanie na adres `/_serverFn/` z identyfikatorem funkcji (to samo żądanie, które widać
  w zakładce _Network_ w @roz-zmiany[rozdziale]).

Po tej zamianie importy używane tylko w funkcjach obsługi, np. `prisma` z `db.server.ts`, nie są już
w kodzie dla przeglądarki nigdzie używane, więc Vite je pomija (usuwanie nieużywanego kodu,
ang. _tree shaking_). Pliki `*.server.ts` mają dodatkową
ochronę: ich import w kodzie dla przeglądarki Start zastępuje atrapą (@roz-baza[rozdział]).

Efekt widać w zbudowanym pliku z katalogu `dist/client/assets` (nazwy są skrócone przy zmniejszaniu kodu:
`tu` to `createServerFn`, a `tc` funkcja wysyłająca żądanie; poniżej po dodaniu odstępów i podziale wierszy):

```js
var su = tu({ method: `GET` }).handler(
  tc(`5c50a6803db1eb91ce00c1cc7affa5a617b6978d1fab580ee2a1e37a523157f2`),
)
```

Z funkcji serwerowej zostały tylko metoda HTTP i identyfikator. W wersji produkcyjnej identyfikator jest
skrótem nazwy pliku i funkcji, a w trybie deweloperskim zakodowaną nazwą pliku i funkcji, jak
w @roz-zmiany[rozdziale].

== Sprawdzenie

+ Zatrzymaj serwer deweloperski, uruchom `npm run build` i `npm run preview -- --port 3000`, otwórz
  `http://localhost:3000`. Przeglądarka przechodzi na `/login`; po zalogowaniu jako `ala@example.com`
  widać listę Ali.
+ Otwórz DevTools, zakładkę _Sources_, i naciśnij Ctrl+Shift+F (wyszukiwanie we wszystkich plikach strony).
  Wyszukaj `findMany`, a potem `argon2`. Żadne z wyszukiwań nie daje wyników, bo zapytania do bazy
  i liczenie skrótów haseł zostały na serwerze. Wyszukanie `_serverFn` znajduje funkcję, która wysyła
  żądania do funkcji serwerowych.

== Architektura aplikacji

#table(
  columns: (auto, 1fr),
  table.header[Część][Rola],
  [`src/routes`], [strony i ścieżki: `__root.tsx` (szkielet dokumentu, nawigacja, użytkownik w kontekście),
    `login.tsx` (strona logowania), `_authed.tsx` (ochrona tras), `_authed/index.tsx` (lista)],
  [`src/items`], [lista zakupów: schematy Zod (`items.schema.ts`), funkcje serwerowe
    (`items.functions.ts`), hook `useShoppingList.ts`],
  [`src/auth`], [konta: konfiguracja Better Auth i odczyt sesji (`auth.server.ts`), schemat danych
    logowania, funkcje serwerowe, hook `useLoginForm.ts`],
  [`src/db.server.ts`], [jeden klient Prismy dla całej aplikacji],
  [`prisma`], [schemat bazy, migracje i dane startowe],
)

TanStack Start dostarczył routing oparty na plikach, renderowanie po stronie serwera i funkcje serwerowe,
które wywołuje się jak zwykłe funkcje, a które są żądaniami HTTP. Prisma opisuje tabele w schemacie,
zmienia bazę migracjami i dostarcza typowany kod zapytań. Better Auth obsługuje konta i sesje w tej
samej bazie. Pliki z końcówką `.server.ts` zostają na serwerze, a jedyną drogą z przeglądarki do bazy
są funkcje serwerowe, które same sprawdzają dane wejściowe i zalogowanego użytkownika.
