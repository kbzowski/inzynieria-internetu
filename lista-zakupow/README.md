# Lista zakupów – kilka komponentów i wspólny stan

Drugi przykład po liczniku. Tu stan jest tablicą obiektów, dzieli go kilka komponentów,
a dane przechodzą w dół przez propsy i wracają w górę przez funkcje.

Na końcu można dodać produkt, odhaczyć go jako kupiony i usunąć. Pod listą widać, ile zostało do kupienia.
Do kroku 9 danych nigdzie nie zapisuję, więc po odświeżeniu strony lista wraca do stanu początkowego.
Od kroku 10 lista jest zapisywana w pamięci przeglądarki (localStorage). Od kroku 11 aplikacja ma
osobne strony pod własnymi ścieżkami. Od kroku 12 loguje użytkownika przez serwer `zakupy-api` z
tego repozytorium, a od kroku 13 przechowuje na nim listę.

Wersje: Node 24, npm 11, create-vite 9, Vite 8.3, React 19.2, TypeScript 6.0,
od kroku 9 także @tanstack/react-form 1.33 i Zod 4.6, od kroku 11 React Router 8.5, od kroku 12
ky 2.3.

## Uruchomienie

```bash
npm install        # instaluje zależności
npm run dev        # serwer deweloperski, http://localhost:5173
npm run build      # sprawdzenie typów (tsc -b) i budowa do katalogu dist
npm run preview    # podgląd zbudowanej wersji
npm run lint       # oxlint
npm run format     # oxfmt, formatowanie kodu
```

Błędy TypeScriptu widać już w czasie `npm run dev` – w terminalu i na nakładce w przeglądarce.
Pokazuje je wtyczka `vite-plugin-checker`, która uruchamia w tle `tsc`.

Od kroku 12 aplikacja potrzebuje serwera `zakupy-api` z tego repozytorium (gałąź `zakupy-api/12-refresh`
lub późniejsza) uruchomionego pod adresem `http://localhost:3000`. Sposób uruchomienia opisuje jego README.
Polecenie `npm run db:seed` zakłada w nim konto `ala@example.com` z hasłem `haslo1234` i trzema produktami.

## Krok 1 – szkielet projektu

Tak samo jak w liczniku:

```bash
npm create vite@latest lista-zakupow -- --template react-ts
cd lista-zakupow
npm install
rm -rf src/App.css src/assets public/icons.svg
npm install -D vite-plugin-checker oxfmt
```

Jak w liczniku, w `vite.config.ts` dopisuję `checker({ typescript: { buildMode: true } })` do listy
`plugins`, w `package.json` skrypt `"format": "oxfmt"`, a w `.oxfmtrc.json` te same ustawienia
formatowania.

`src/index.css` skracam do kilku reguł, w `index.html` ustawiam `lang="pl"` i tytuł „Lista zakupów”,
a `src/App.tsx` zostawiam z samym nagłówkiem.

## Krok 2 – najpierw dane

Zanim napiszę cokolwiek w JSX, zastanawiam się, jak wygląda jeden produkt. Typ trafia do osobnego
pliku `src/types.ts`, bo w kolejnych krokach użyje go kilka komponentów:

```ts
export type Item = {
  id: string
  name: string
  bought: boolean
}
```

`id` jest potrzebne, bo nazwy mogą się powtarzać, a React musi odróżniać wiersze listy.

W `App.tsx` wpisuję na sztywno tablicę `sampleItems` z dwoma produktami i wyświetlam ją przez `map`:

```tsx
const rows = sampleItems.map((item) => <li key={item.id}>{item.name}</li>)

return (
  <main>
    <h1>Lista zakupów</h1>
    <ul>{rows}</ul>
  </main>
)
```

`map` zamienia każdy produkt na element `<li>`. Każdy element listy dostaje `key` – stały,
niepowtarzalny klucz, po którym React rozpoznaje wiersze przy kolejnych rysowaniach.
Na tym etapie nic nie działa, ale widać, czy lista dobrze się rysuje.

Wynik `map` trafia do zmiennej `rows`, a JSX wstawia ją w `<ul>{rows}</ul>`. Nad każdą operacją
na tablicy (`map`, `filter`, `[...items, item]`) komentarz w kodzie pokazuje to samo zapisane
zwykłą pętlą `for`.

`import type` mówi wprost, że z pliku biorę tylko typ. Po zamianie na JavaScript ten import znika.

## Krok 3 – podział na komponenty

Patrzę na ekran i szukam kawałków, które mają jedną odpowiedzialność:

```
App              całość strony
├── ItemForm     pole tekstowe i przycisk „Dodaj”
└── ItemList     lista albo napis „Lista jest pusta”
    └── ItemRow  jeden produkt: checkbox, nazwa, „Usuń”
```

Każdy komponent dostaje swój plik i swój typ propsów, np.:

```tsx
type ItemRowProps = {
  item: Item
}
```

`ItemList` dostaje całą tablicę, a każdemu `ItemRow` przekazuje jeden produkt. `key` jest teraz
na `<ItemRow>`, bo to on jest elementem tablicy zwracanej przez `map`.

Wszystko jest jeszcze statyczne:

- checkbox ma `readOnly`, bo pokazuje wartość z danych, ale jeszcze nie umie jej zmienić,
- „Usuń” nic nie robi; `aria-label` z nazwą produktu mówi czytnikom ekranu, który produkt usuwa,
- „Dodaj” wysyła formularz w zwykły sposób przeglądarki, więc strona się przeładowuje. Zajmę się tym w kroku 6.

Kupione produkty mają klasę `bought` (przekreślenie), dobraną warunkiem `item.bought ? 'bought' : ''`.

## Krok 4 – stan w najbliższym wspólnym rodzicu

Odhaczenie produktu ma zmieniać dane, więc lista musi stać się stanem. Gdzie go trzymać?
Listy potrzebuje `ItemList` (żeby ją pokazać), a w kolejnych krokach także `App` (żeby policzyć,
ile zostało). Dlatego stan siedzi w najbliższym wspólnym rodzicu, czyli w `App`:

```tsx
const [items, setItems] = useState<Item[]>(initialItems)
```

Tutaj podaję typ jawnie (`<Item[]>`), żeby od razu było widać, co jest w stanie.

Listę startową `App` dostaje w propsie `initialItems`, a gdy go nie ma, bierze `sampleItems`.
`main.tsx` dalej renderuje samo `<App />`. Dzięki temu da się kiedyś łatwo napisać test:
`<App initialItems={[]} />` pokaże pustą listę bez zmieniania kodu aplikacji.

Zmianę stanu robi funkcja w `App`:

```tsx
function toggleItem(id: string) {
  setItems(
    items.map((item) =>
      item.id === id ? { ...item, bought: !item.bought } : item,
    ),
  )
}
```

Tworzy **nową** tablicę (`map`) z nowym obiektem dla zmienionego produktu (`{ ...item, bought: ... }`).
Nie zmieniam starego obiektu w miejscu (`item.bought = true`) – React porównuje referencje
i nie zauważyłby zmiany.

Komponenty niżej nie dotykają stanu bezpośrednio. Dostają funkcję w propsach i tylko ją wołają.
Typ takiego propsa opisuje, czego funkcja oczekuje:

```ts
onToggle: (id: string) => void
```

W `ItemRow` checkbox traci `readOnly` i dostaje `onChange={() => onToggle(item.id)}`.
Dane płyną w dół (`items`), a informacja o kliknięciu wraca w górę (`onToggle`).

## Krok 5 – usuwanie

Drugą zmianę robię tym samym sposobem. W `App` dochodzi funkcja:

```tsx
function removeItem(id: string) {
  setItems(items.filter((item) => item.id !== id))
}
```

`filter` też zwraca **nową** tablicę – bez produktu o podanym `id`. Starej tablicy nie zmieniam
(np. przez `splice`), z tego samego powodu co w kroku 4.

`ItemList` i `ItemRow` dostają nowy props `onRemove: (id: string) => void`, a przycisk „Usuń”
woła go w `onClick`. Gdy usunę wszystkie produkty, `ItemList` pokazuje „Lista jest pusta.”

## Krok 6 – formularz dodawania

`ItemForm` dostaje własny stan `name`, bo tekst w polu nikogo poza formularzem nie obchodzi.
Pole jest kontrolowane (controlled input): jego wartość pochodzi ze stanu, a każda zmiana trafia
z powrotem do stanu:

```tsx
<input
  value={name}
  onChange={(event) => setName(event.target.value)}
  ...
/>
```

Wysłanie formularza obsługuje `handleSubmit`:

```tsx
function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
  event.preventDefault()
  const trimmed = name.trim()
  if (trimmed === '') {
    return
  }
  onAdd(trimmed)
  setName('')
}
```

`event.preventDefault()` zatrzymuje domyślne zachowanie przeglądarki, czyli przeładowanie strony
z kroku 3. Potem przycinam spacje, odrzucam pusty tekst i dopiero wtedy wołam `onAdd`.
Typ zdarzenia `SubmitEvent<HTMLFormElement>` pochodzi z Reacta (`import { useState, type SubmitEvent } from 'react'`).

W `App` dochodzi `addItem`:

```tsx
function addItem(name: string) {
  const item: Item = { id: crypto.randomUUID(), name, bought: false }
  setItems([...items, item])
}
```

`crypto.randomUUID()` to funkcja przeglądarki, która daje niepowtarzalny identyfikator.
`[...items, item]` to nowa tablica: stare produkty i nowy na końcu.

## Krok 7 – wartość wyliczana

Pod listą chcę pokazać, ile produktów zostało do kupienia. Kusi, żeby dodać drugi stan `left`
i zmieniać go w `addItem`, `toggleItem` i `removeItem`. To zły pomysł: wystarczy zapomnieć o nim
w jednej funkcji i liczba rozjedzie się z listą.

Zamiast tego liczę ją przy każdym rysowaniu z tego, co już jest w stanie:

```tsx
const left = items.filter((item) => !item.bought).length
```

i pokazuję pod listą: `<p>Do kupienia: {left}</p>`. Gdy `items` się zmieni, React narysuje `App`
od nowa, a `left` policzy się samo.

## Krok 8 – własny hook

Aplikacja działa, więc porządkuję. W `App` są teraz dwie różne rzeczy: logika listy
(stan, `left` i trzy funkcje zmieniające stan) oraz wygląd (JSX). Logikę przenoszę do osobnego
pliku `src/useShoppingList.ts`:

```ts
function useShoppingList(initialItems: Item[]) {
  const [items, setItems] = useState<Item[]>(initialItems)
  ...
  return { items, left, addItem, toggleItem, removeItem }
}
```

Własny hook to zwykła funkcja, której nazwa zaczyna się od `use` i która w środku woła inne hooki
(tu `useState`). Obowiązują go te same zasady co `useState`: wołamy go na najwyższym poziomie
komponentu, nie w `if` ani w pętli. Plik ma rozszerzenie `.ts`, bo nie ma w nim JSX.

Komentarze z odpowiednikami w pętli `for` zostają w kodzie kroku 7. Hook ich już nie powtarza.

`App` tylko bierze z hooka to, czego potrzebuje, i składa interfejs:

```tsx
const { items, left, addItem, toggleItem, removeItem } =
  useShoppingList(initialItems)
```

Zachowanie aplikacji się nie zmieniło. Zyski: `App` czyta się szybciej, a logikę listy da się kiedyś
przetestować bez rysowania formularza i przycisków (`renderHook` z Testing Library).

## Krok 9 – formularz w TanStack Form, walidacja z Zod

Formularz z kroku 6 obsługuje jedno pole i jedną regułę („nie może być puste”), a wynik sprawdzenia
po prostu przerywa dodawanie. Przy większych formularzach ręczne trzymanie stanu każdego pola,
reguł walidacji i komunikatów błędów szybko się rozrasta. Dlatego w tym kroku formularz przechodzi
na dwie biblioteki:

- **TanStack Form** – trzyma wartości pól, stan formularza (np. czy pole było już edytowane)
  i błędy walidacji,
- **Zod** – opisuje, jakie dane są poprawne.

```bash
npm install @tanstack/react-form zod
```

Pozostałe komponenty i hook `useShoppingList` się nie zmieniają.

### Schemat Zod

Zod opisuje kształt danych schematem (schema). Schemat umie sprawdzić wartość w czasie działania
programu, a TypeScript potrafi wyprowadzić z niego typ. W `src/types.ts` typ `Item` zastępuje schemat:

```ts
export const itemSchema = z.object({
  id: z.string(),
  name: z
    .string()
    .trim()
    .min(1, 'Wpisz nazwę produktu')
    .max(50, 'Nazwa może mieć najwyżej 50 znaków'),
  bought: z.boolean(),
})

export type Item = z.infer<typeof itemSchema>
```

- `z.infer` wyprowadza typ ze schematu. `Item` ma te same pola co wcześniej, ale opis jest tylko
  w jednym miejscu, więc typ i reguły walidacji nie mogą się rozjechać,
- `.trim()` przycina spacje przed sprawdzeniem długości, więc samo `"   "` nie przejdzie,
- teksty w `min` i `max` to komunikaty błędów dla użytkownika.

Formularz nie zna `id` ani `bought`, potrzebuje tylko nazwy. `pick` wybiera ze schematu wskazane pola:

```ts
export const newItemSchema = itemSchema.pick({ name: true })
```

### Formularz

`useForm` tworzy formularz. Dostaje wartości początkowe, walidator i funkcję wywoływaną po
poprawnej walidacji:

```tsx
const form = useForm({
  defaultValues: { name: '' },
  validators: { onChange: newItemSchema },
  onSubmit: ({ value }) => {
    onAdd(value.name.trim())
    form.reset()
  },
})
```

- `defaultValues` określa pola formularza i ich typy; TypeScript wie, że `value.name` to `string`,
- `validators: { onChange: newItemSchema }` sprawdza dane schematem przy każdej zmianie pola
  i przy wysłaniu formularza. Schemat Zod można podać wprost, bo obie biblioteki obsługują
  wspólny standard opisu walidatorów (Standard Schema),
- `onSubmit` uruchamia się tylko wtedy, gdy walidacja przeszła,
- walidator sprawdza dane, ale ich nie zmienia, dlatego `trim()` jest wywoływane jeszcze raz,
- `form.reset()` przywraca wartości początkowe i czyści błędy.

Wysłanie formularza nadal zaczyna się od `event.preventDefault()`, a potem przekazuje sterowanie
bibliotece przez `form.handleSubmit()`.

Pole formularza daje hook `useField`. Dostaje formularz i nazwę pola, a zwraca obiekt z jego
wartością, błędami i funkcją do zmiany wartości:

```tsx
const nameField = useField({ form, name: 'name' })
```

```tsx
<input
  value={nameField.state.value}
  onChange={(event) => nameField.handleChange(event.target.value)}
  ...
/>
<button type="submit">Dodaj</button>
{nameField.state.meta.errors.length > 0 && (
  <p role="alert">{nameField.state.meta.errors[0]?.message}</p>
)}
```

Pole nadal jest kontrolowane, jak w kroku 6. Różnica polega na tym, że wartość trzyma formularz
(`nameField.state.value`, `nameField.handleChange`), a nie `useState` w komponencie. `name: 'name'`
musi być jednym z kluczy `defaultValues`; literówka nie przejdzie przez TypeScript.

Dokumentacja TanStack Form pokazuje zwykle komponent `<form.Field name="name">`, któremu jako dziecko
przekazuje się funkcję zwracającą JSX. W środku korzysta on z tego samego `useField`. Przy jednym
polu hook jest prostszy do przeczytania.

Błędy walidacji są w `nameField.state.meta.errors`. Pokazuję pierwszy z nich w elemencie z `role="alert"`,
który czytniki ekranu odczytują od razu.

Jak sprawdzić:

- kliknij „Dodaj” przy pustym polu – pojawia się „Wpisz nazwę produktu”,
- wpisz 51 znaków – komunikat o długości pojawia się w trakcie pisania,
- wpisz nazwę ze spacjami na początku i końcu – produkt zostaje dodany bez spacji, a pole i komunikat
  się czyszczą.

## Krok 10 – zapis w localStorage

Po odświeżeniu strony React zaczyna od zera, więc lista wraca do `sampleItems`, a dodane produkty znikają. Przeglądarka ma
prosty magazyn danych localStorage: pary klucz i wartość przypisane do adresu strony (origin),
które zostają po zamknięciu karty i przeglądarki. Potrzebne są dwie funkcje:

```ts
localStorage.setItem('lista-zakupow', tekst) // zapis
localStorage.getItem('lista-zakupow') // odczyt, null gdy klucza nie ma
```

Wartości są tekstem, dlatego przy zapisie zamieniam tablicę na JSON (`JSON.stringify`), a przy
odczycie z powrotem na tablicę (`JSON.parse`).

TanStack Form nie zajmuje się zapisem danych. Formularz trzyma tylko tekst wpisywany w pole,
a listę trzyma hook `useShoppingList`, więc to w nim trzeba podłączyć zapis.

### Odczyt i zapis w osobnym pliku

Obsługa localStorage trafia do `src/storage.ts` jako dwie zwykłe funkcje, bez Reacta:

```ts
const STORAGE_KEY = 'lista-zakupow'
const savedItemsSchema = z.array(itemSchema)

export function loadItems(): Item[] {
  try {
    const saved = localStorage.getItem(STORAGE_KEY) ?? '[]'
    const data: unknown = JSON.parse(saved)
    return savedItemsSchema.parse(data)
  } catch {
    return []
  }
}

export function saveItems(items: Item[]) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(items))
}
```

Dane z localStorage pochodzą spoza programu, tak jak tekst wpisany przez użytkownika. Mogą to być dane
zapisane przez starszą wersję aplikacji albo tekst zmieniony ręcznie w narzędziach przeglądarki.
Dlatego `loadItems` obsługuje trzy przypadki:

- klucza nie ma (`null`) – nic jeszcze nie zapisano, więc operator `??` podstawia tekst `'[]'`,
  czyli pustą listę,
- tekst nie jest poprawnym JSON-em – `JSON.parse` rzuca wyjątek,
- JSON ma inny kształt niż tablica produktów – sprawdza to schemat Zod zbudowany z `itemSchema`
  z kroku 9. `parse` w takim przypadku rzuca wyjątek.

Oba wyjątki łapie `try`/`catch` i funkcja zwraca pustą listę. Aplikacja nie przestaje działać
z powodu zepsutych danych, ale te dane przepadają przy pierwszym zapisie.

`JSON.parse` zwraca typ `any`, więc TypeScript przyjąłby jego wynik jako `Item[]` bez żadnego
sprawdzenia, a błąd wyszedłby dopiero przy rysowaniu listy. Zmienna `data` ma typ `unknown`, który
nie pozwala użyć wartości, dopóki jej nie sprawdzę. Typ `Item[]` daje dopiero wynik `parse`.

### Podłączenie do hooka

Lista startowa pochodzi teraz z localStorage, więc `sampleItems` i props `initialItems` znikają z `App`,
a `useShoppingList` nie przyjmuje już parametru. W samym hooku zmieniają się dwie rzeczy:

```ts
const [items, setItems] = useState<Item[]>(() => loadItems())

useEffect(() => {
  saveItems(items)
}, [items])
```

`useState` dostaje funkcję startową (lazy initializer). React wywołuje ją tylko przy pierwszym
rysowaniu. Zapis `useState(loadItems())` też by działał, ale wtedy localStorage
byłby czytany i parsowany przy każdym rysowaniu, a wynik i tak zostałby pominięty.

`useEffect` służy do synchronizacji komponentu z czymś poza Reactem, tutaj z localStorage.
React uruchamia efekt po narysowaniu komponentu i ponownie po każdym rysowaniu, w którym zmieniła się
któraś wartość z tablicy zależności `[items]`. Zapis jest w jednym miejscu, a nie w `addItem`,
`toggleItem` i `removeItem` z osobna, więc nowa funkcja zmieniająca listę nie może go pominąć.
To ten sam argument co przy `left` w kroku 7.

Efekt uruchamia się także po pierwszym rysowaniu i zapisuje z powrotem wczytaną listę.
W trybie deweloperskim `StrictMode` uruchamia go dwa razy. Oba zapisy są nieszkodliwe,
bo zapisują tę samą listę.

Przy pierwszym uruchomieniu lista jest pusta. Przyszłe testy powinny czyścić localStorage
(`localStorage.clear()`) przed każdym przypadkiem, żeby nie zależały od siebie nawzajem.

Ograniczenia localStorage:

- mieści kilka megabajtów na adres strony i działa synchronicznie, więc nadaje się do małych danych,
- każdy skrypt uruchomiony na stronie może go odczytać, dlatego nie zapisuje się tam haseł ani tokenów,
- dwie otwarte karty z aplikacją mają osobny stan i każda nadpisuje zapis drugiej.

Jak sprawdzić:

- dodaj produkt, odhacz inny i odśwież stronę – lista się nie zmienia,
- otwórz narzędzia deweloperskie (F12), zakładkę _Application_, sekcję _Local Storage_ – pod kluczem
  `lista-zakupow` widać listę w formacie JSON,
- zmień tam wartość na `{zepsuty` i odśwież stronę – aplikacja pokazuje pustą listę zamiast błędu,
- usuń wszystkie produkty i odśwież stronę – lista zostaje pusta.

## Krok 11 – routing

Dotąd aplikacja ma jeden widok. Kolejny krok dodaje logowanie, więc formularz logowania potrzebuje
osobnej strony z własną ścieżką, np. `/login`, którą można otworzyć z paska adresu, dodać do
zakładek i do której prowadzi przycisk Wstecz.

Routing po stronie klienta (client-side routing) polega na tym, że biblioteka w przeglądarce wybiera
komponent na podstawie ścieżki z paska adresu. Przejście na inną stronę nie pobiera nowego dokumentu
HTML z serwera, więc aplikacja nadal jest aplikacją jednostronicową (SPA). W tym kroku routing
obsługuje biblioteka React Router:

```bash
npm install react-router
```

Do wersji 7 część przeglądarkowa była w osobnym pakiecie `react-router-dom`. Wersja 8 ma jeden pakiet
`react-router` i z niego pochodzą wszystkie importy.

### Router i trasy

W `src/main.tsx` aplikacja jest objęta komponentem `BrowserRouter`:

```tsx
<StrictMode>
  <BrowserRouter>
    <App />
  </BrowserRouter>
</StrictMode>
```

`BrowserRouter` odczytuje ścieżkę z paska adresu i zmienia ją przez History API przeglądarki. Zmiana
ścieżki dodaje wpis do historii, ale nie przeładowuje strony, a przyciski Wstecz i Dalej przełączają
strony aplikacji.

`App` zawiera już tylko spis tras (route):

```tsx
<Routes>
  <Route element={<Layout />}>
    <Route index element={<ShoppingList />} />
    <Route path="login" element={<LoginPage />} />
    <Route path="*" element={<NotFoundPage />} />
  </Route>
</Routes>
```

- `Routes` wybiera trasę pasującą do bieżącej ścieżki i wyświetla jej `element`,
- zewnętrzna trasa nie ma atrybutu `path`. Taka trasa bez ścieżki (pathless route) nie zmienia adresu,
  a jedynie obejmuje trasy potomne wspólnym układem. `Layout` (`src/Layout.tsx`) wyświetla nagłówek i
  menu, a w miejscu komponentu `<Outlet />` umieszcza stronę pasującą do ścieżki,
- `index` oznacza trasę indeksową (index route), wyświetlaną pod ścieżką rodzica, tu `/`,
- `path="login"` daje ścieżkę `/login`. Ścieżki tras potomnych są względne, więc nie zaczynają się od
  `/`,
- `path="*"` pasuje do każdej ścieżki, do której nie pasuje żadna inna trasa. `NotFoundPage`
  informuje wtedy, że strona nie istnieje.

Menu w `Layout` składa się z komponentów `NavLink`:

```tsx
<NavLink to="/" end>
  Lista
</NavLink>
<NavLink to="/login">Logowanie</NavLink>
```

`NavLink` tworzy zwykły element `<a>`. React Router przechwytuje kliknięcie i zmienia ścieżkę bez
przeładowania strony, a link nadal działa jak link, np. otwiera się w nowej karcie po kliknięciu
środkowym przyciskiem myszy. Link do bieżącej strony dostaje klasę `active`, którą `src/index.css`
pogrubia. Bez atrybutu `end` link do `/` byłby aktywny na każdej stronie, bo każda ścieżka zaczyna
się od `/`. `NotFoundPage` korzysta z komponentu `Link`, który działa tak samo, ale nie oznacza
aktywnej strony.

### Strona logowania

`src/auth/LoginPage.tsx` zawiera formularz z polami e-mail i hasło. Na razie pola nie mają stanu ani
walidacji, a wysłanie formularza przechodzi na listę bez sprawdzania danych. Logowanie przez serwer
dochodzi w kroku 12. Przejście obsługuje hook `src/auth/useLoginForm.ts`:

```ts
const navigate = useNavigate()

function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
  event.preventDefault()
  navigate('/')
}
```

`useNavigate` zwraca funkcję, która zmienia ścieżkę z poziomu kodu. Służy do przejść będących skutkiem
działania programu, np. wysłania formularza. Przejścia wybierane przez użytkownika obsługują linki.

### Logika w hookach, komponenty tylko wyświetlają

Dotychczasowa zawartość `App` przechodzi do komponentu `src/items/ShoppingList.tsx`, wyświetlanego pod
ścieżką `/`. Logika formularza dodawania (`useForm`) przechodzi bez zmian w działaniu z `ItemForm`
do hooka `src/items/useItemForm.ts`, a `ItemForm` bierze z niego pole i funkcję wysyłania:

```tsx
const { nameField, handleSubmit } = useItemForm(onAdd)
```

Od tego kroku logika jest w hookach, a komponenty tylko wyświetlają dane. Znikają też komentarze,
które objaśniały destrukturyzację, skrócony zapis pól obiektu i operator `?.`.

### Podział na katalogi

Plików przybywa, dlatego od tego kroku `src` dzieli się na katalogi według funkcji aplikacji, tak
samo jak moduły w `zakupy-api`:

- `src/auth/` zawiera logowanie (`LoginPage`, `useLoginForm`),
- `src/items/` zawiera listę zakupów (`ShoppingList`, `ItemForm`, `ItemList`, `ItemRow`, ich hooki
  oraz `storage.ts` i `types.ts`),
- bezpośrednio w `src` zostają pliki wspólne dla całej aplikacji: `main.tsx`, `App.tsx`, układ
  strony `Layout`, strona `NotFoundPage` i `index.css`.

Komponent i jego hook leżą w tym samym katalogu, np. `items/ItemForm.tsx` i `items/useItemForm.ts`.
Ścieżka w imporcie jest względna wobec pliku, który importuje, np. `App` importuje stronę listy z
`./items/ShoppingList.tsx`, a `ItemRow` typ `Item` z `./types.ts` w tym samym katalogu.

### Ścieżki a serwer

Po odświeżeniu strony pod `/login` przeglądarka pobiera z serwera adres `/login`, a nie `/`. Serwer
deweloperski Vite (`npm run dev`) i podgląd (`npm run preview`) odpowiadają na każdą nieznaną ścieżkę
plikiem `index.html`, a React Router wybiera stronę już w przeglądarce. Serwer, na którym zostanie
opublikowana zbudowana aplikacja (katalog `dist`), wymaga takiej samej konfiguracji. Bez niej
odświeżenie strony innej niż `/` kończy się błędem 404 serwera.

Jak sprawdzić:

- otwórz `http://localhost:5173/` – widać listę, a link „Lista” w menu jest pogrubiony,
- kliknij „Logowanie” – ścieżka zmienia się na `/login`, a w narzędziach deweloperskich (F12), w
  zakładce _Network_, nie pojawia się nowe żądanie dokumentu HTML,
- kliknij „Zaloguj” bez wpisywania danych – aplikacja przechodzi na listę,
- kliknij przycisk Wstecz w przeglądarce – wraca formularz logowania,
- odśwież stronę pod `/login` – nadal widać formularz logowania,
- otwórz `http://localhost:5173/nie-ma` – pojawia się komunikat „Nie ma takiej strony”.

## Krok 12 – logowanie i zabezpieczenie tras

Lista w localStorage jest wspólna dla wszystkich osób korzystających z danej przeglądarki. Serwer
`zakupy-api` z tego repozytorium przechowuje osobną listę dla każdego konta i wymaga zalogowania. W
tym kroku aplikacja dostaje logowanie, zakładanie konta i wylogowanie, a lista staje się stroną
dostępną tylko po zalogowaniu. Lista nadal jest zapisywana w localStorage, a na serwer przechodzi w
kroku 13.

Aplikacja działa pod `http://localhost:5173`, a API pod `http://localhost:3000`. Inny port oznacza
inne pochodzenie (origin), ale tę samą witrynę (site), bo witryna nie uwzględnia portu. Ma to dwa
skutki:

- przeglądarka pozwoli odczytać odpowiedź API tylko wtedy, gdy serwer zezwoli na to w CORS
  (cross-origin resource sharing), czyli mechanizmie, w którym serwer wskazuje pochodzenia mogące
  odczytać jego odpowiedzi. `zakupy-api` zezwala adresowi podanemu w `FRONTEND_URL` w swoim pliku
  `.env`, domyślnie `http://localhost:5173`,
- ciasteczka z tokenami mają atrybut `SameSite=Strict`, a mimo to przeglądarka je wysyła, bo żądanie
  nie pochodzi z innej witryny.

### Żądania do API w jednym pliku

Żądania do API wysyła biblioteka ky. Jest to niewielka nakładka na wbudowaną funkcję `fetch`, która
zamienia dane na JSON, odczytuje odpowiedź i zgłasza błąd przy statusie spoza zakresu 200–299. Plik
`src/api.ts` tworzy instancję ky z ustawieniami wspólnymi dla wszystkich żądań:

```ts
export const api = ky.create({
  baseUrl: 'http://localhost:3000',
  credentials: 'include',
})
```

- `baseUrl` to adres API, więc w wywołaniach wystarczy sama ścieżka, np. `api.get('/auth/me')`,
- `credentials: 'include'` jest potrzebne, bo API ma inne pochodzenie. Bez tej opcji przeglądarka
  nie dołączy ciasteczka z tokenem do żądania i nie zapisze ciasteczek z odpowiedzi na logowanie,
- opcja `json`, np. w `api.post('/auth/login', { json: credentials })`, zamienia obiekt na tekst
  JSON i ustawia nagłówek `Content-Type: application/json`. Nagłówek informuje serwer, że ciało
  (body) żądania jest w formacie JSON. Innych formatów `zakupy-api` nie przyjmuje. Przy tym
  nagłówku przeglądarka przed właściwym żądaniem wysyła żądanie wstępne (preflight request)
  `OPTIONS` i sprawdza w odpowiedzi, czy serwer zezwala na żądanie z tego pochodzenia, z tą metodą i
  z tymi nagłówkami,
- metoda `.json(userSchema)` odczytuje ciało odpowiedzi i sprawdza je schematem Zod. Odpowiedź
  serwera pochodzi spoza programu, więc bez sprawdzenia miałaby typ `unknown`, tak jak wynik
  `JSON.parse` w kroku 10. Gdy dane nie pasują do schematu, ky zgłasza błąd `SchemaValidationError`,
- przy statusie spoza zakresu 200–299 ky zgłasza błąd `HTTPError`, a ciało odpowiedzi zapisuje w
  polu `error.data`. Gdy serwer nie działa (połączenie zostaje odrzucone) albo przeglądarka
  zablokuje odpowiedź przez CORS, ky zgłasza błąd `NetworkError`. Sama funkcja `fetch` przy statusie 400 albo 401 nie zgłasza błędu,
  więc każdą odpowiedź trzeba by sprawdzać ręcznie,
- gdy serwer nie działa albo zwraca np. status 503, ky ponawia żądania `GET`, `PUT` i `DELETE` do
  dwóch razy, z rosnącym odstępem. Dlatego przy wyłączonym serwerze aplikacja pokazuje stronę
  logowania dopiero po około sekundzie. Żądań `POST` i `PATCH` ky nie ponawia, bo powtórzone
  mogłyby np. dwa razy dodać ten sam produkt.

Nest zwraca błąd jako obiekt z polami `message`, `error` i `statusCode`, a przy błędzie walidacji
`message` jest tablicą komunikatów. Funkcja `errorText` zamienia dowolny błąd na tekst dla
użytkownika. Dla `NetworkError` zwraca „Brak połączenia z serwerem”, a dla `HTTPError` sprawdza
`error.data` schematem Zod i skleja komunikaty serwera w jeden tekst. Komunikat o braku połączenia
pojawia się także wtedy, gdy CORS zablokuje odpowiedź, np. po uruchomieniu Vite na porcie 5174
zamiast 5173.

Nowy plik `src/auth/types.ts` zawiera schematy `userSchema` (odpowiedź z danymi użytkownika) i
`credentialsSchema` (e-mail i hasło, te same reguły co w `zakupy-api`).

### Kto jest zalogowany

Token jest w ciasteczku `httpOnly`, którego JavaScript strony nie odczyta. Po odświeżeniu strony
aplikacja nie wie więc, czy ktoś jest zalogowany, i pyta o to serwer. Robi to hook
`src/auth/useAuthState.ts`:

```ts
useEffect(() => {
  async function loadUser() {
    try {
      setUser(await api.get('/auth/me').json(userSchema))
    } catch {
      setUser(null)
    } finally {
      setChecking(false)
    }
  }
  loadUser()
}, [])
```

- `loadUser` zapisuje użytkownika w stanie. Blok `catch` obsługuje odpowiedź 401 i brak połączenia
  z serwerem, bo w obu przypadkach nikt nie jest zalogowany. `finally` kończy sprawdzanie
  niezależnie od wyniku,
- funkcja przekazana do `useEffect` nie może być `async`, bo zwracałaby obietnicę zamiast funkcji
  sprzątającej (cleanup function). Żądanie jest więc w osobnej funkcji `loadUser`, zdefiniowanej
  wewnątrz efektu i od razu wywołanej. Efekt nie czeka na jej wynik,
- pusta tablica zależności `[]` oznacza, że efekt uruchamia się tylko po pierwszym narysowaniu. W
  trybie deweloperskim `StrictMode` React uruchamia efekt dwa razy, więc w narzędziach
  deweloperskich widać dwa żądania `GET /auth/me`. Obie odpowiedzi zapisują w stanie to samo,
- dopóki `checking` ma wartość `true`, `App` nic nie rysuje. Przed odpowiedzią serwera `user` ma
  wartość `null`, więc trasy opisane niżej przekierowałyby zalogowanego użytkownika na stronę
  logowania.

Gdy nikt nie jest zalogowany, konsola przeglądarki pokazuje na czerwono odpowiedź 401 na `GET
/auth/me`. Przeglądarka oznacza tak każdą odpowiedź z kodem błędu, a aplikacja obsługuje ją w
`catch`.

Pozostałe funkcje hooka:

- `login` wysyła `POST /auth/login` i zapisuje w stanie użytkownika z odpowiedzi. Ciasteczka z
  odpowiedzi zapisuje przeglądarka,
- `register` zakłada konto (`POST /auth/register`) i od razu loguje, bo rejestracja w `zakupy-api`
  nie ustawia ciasteczek,
- `logout` wysyła `POST /auth/logout`. Ciasteczka `httpOnly` usuwa serwer w odpowiedzi.

### Dane użytkownika w kontekście

Użytkownika oraz funkcje `login`, `register` i `logout` potrzebuje kilka komponentów: menu w
`Layout`, oba komponenty pilnujące dostępu oraz strony logowania i zakładania konta. `App` nie
przekazuje ich każdemu z tych komponentów przez propsy, tylko udostępnia je przez kontekst
(context). Kontekst to mechanizm Reacta, w którym komponent nadrzędny ustawia wartość, a dowolny komponent leżący niżej
odczytuje ją bez pośrednictwa propsów. Plik `src/auth/AuthContext.ts`:

```ts
type Auth = ReturnType<typeof useAuthState>

export const AuthContext = createContext<Auth | null>(null)

export function useAuth() {
  const auth = use(AuthContext)
  if (auth === null) {
    throw new Error('useAuth dziala tylko wewnatrz AuthContext')
  }
  return auth
}
```

`App` wywołuje hook `useAuthState` i przekazuje jego wynik do elementu
`<AuthContext value={auth}>`, który obejmuje wszystkie trasy. Komponent, który potrzebuje
użytkownika, wywołuje `useAuth()`, np. menu w `src/Layout.tsx`:

```tsx
const { user, logout } = useAuth()
```

- typ `Auth` to typ wyniku hooka `useAuthState` odczytany przez `ReturnType`, więc nie trzeba go
  wypisywać drugi raz,
- funkcja `use` z Reacta odczytuje wartość kontekstu,
- `null` w `createContext` to wartość, którą dostanie komponent spoza `<AuthContext>`. Taki
  komponent oznacza błąd w programie, dlatego `useAuth` zgłasza wtedy wyjątek. Po tym sprawdzeniu
  TypeScript wie, że `useAuth` zwraca obiekt typu `Auth`, a nie `null`,
- gdy `App` zapisze w stanie nowego użytkownika, React ponownie wyświetla wszystkie komponenty
  odczytujące `AuthContext`, więc menu i trasy od razu widzą zmianę.

### Formularz logowania i zakładania konta

Strony `/login` i `/register` różnią się tylko nagłówkiem, napisem na przycisku i funkcją wywołaną
po wysłaniu, dlatego korzystają z jednego komponentu `src/auth/CredentialsForm.tsx`:

```tsx
<CredentialsForm
  submitLabel="Zaloguj"
  passwordAutoComplete="current-password"
  onSubmit={login}
/>
```

Funkcję `login` strona `LoginPage` pobiera z kontekstu przez `useAuth()`.

Atrybut `autoComplete` pola hasła informuje menedżer haseł przeglądarki, czy ma podpowiedzieć
zapisane hasło (`current-password`), czy zaproponować nowe (`new-password`).

Hook `useLoginForm` z kroku 11 znika, a jego miejsce zajmuje hook `src/auth/useCredentialsForm.ts` z
formularzem TanStack Form. Każde pole ma w nim własny walidator:

```ts
const emailField = useField({
  form,
  name: 'email',
  validators: { onChange: credentialsSchema.shape.email },
})
```

`credentialsSchema.shape.email` to schemat samego pola `email`. Walidator całego formularza, taki
jak w `useItemForm`, sprawdzałby przy każdej zmianie oba pola, więc w czasie wpisywania e-maila
pokazywałby błąd hasła, którego użytkownik jeszcze nie wpisał.

Błędy zwrócone przez serwer, czyli zły e-mail lub hasło albo zajęty e-mail, nie dotyczą żadnego
pola, dlatego hook trzyma je w osobnym stanie `serverError`. Atrybut `noValidate` formularza wyłącza
komunikaty przeglądarki dla pola `type="email"`, więc wszystkie komunikaty pochodzą ze schematu Zod.

### Trasy publiczne i zabezpieczone

Strony dostępne tylko dla zalogowanego użytkownika albo tylko przed zalogowaniem są w `App` objęte
komponentem, który pilnuje dostępu:

```tsx
<Route
  index
  element={
    <ProtectedRoute>
      <ShoppingList />
    </ProtectedRoute>
  }
/>
```

- lista jest dostępna tylko po zalogowaniu (`ProtectedRoute`),
- logowanie i zakładanie konta są dostępne tylko przed zalogowaniem (`GuestRoute`),
- strona „Nie ma takiej strony” nie jest niczym objęta i jest dostępna zawsze.

Element zapisany między `<ProtectedRoute>` a `</ProtectedRoute>` trafia do komponentu w propsie
`children`. Typ `ReactNode` oznacza dowolną zawartość, którą React potrafi wyświetlić.
`ProtectedRoute` odczytuje użytkownika z kontekstu i albo wyświetla `children`, albo przekierowuje na stronę logowania.
`src/auth/ProtectedRoute.tsx`:

```tsx
function ProtectedRoute({ children }: ProtectedRouteProps) {
  const { user } = useAuth()
  if (user === null) {
    return <Navigate to="/login" replace />
  }
  return children
}
```

Komponent `Navigate` zmienia ścieżkę zaraz po wyświetleniu. Atrybut `replace` podmienia bieżący wpis
w historii przeglądarki zamiast dodawać nowy. Bez niego przycisk Wstecz na stronie logowania
prowadziłby z powrotem do `/`, skąd aplikacja od razu przekierowałaby na `/login`. `GuestRoute`
działa odwrotnie i przekierowuje zalogowanego użytkownika na `/`.

Po zalogowaniu żaden kod nie wywołuje `navigate`. Funkcja `login` zapisuje użytkownika w stanie,
komponenty korzystające z kontekstu wyświetlają się ponownie, a `GuestRoute` przekierowuje z
`/login` na listę. Po wylogowaniu `ProtectedRoute` w ten sam sposób przekierowuje z listy na stronę
logowania. Menu w `Layout` także zależy od `user` i po zalogowaniu pokazuje adres e-mail oraz
przycisk „Wyloguj”.

Trasy zabezpieczone w przeglądarce jedynie ukrywają strony przed niezalogowanym użytkownikiem. Kod
aplikacji i dane w localStorage są dostępne dla każdego, kto otworzy narzędzia deweloperskie.
Dane chroni dopiero serwer, który bez ważnego tokenu odpowiada statusem 401. Od kroku 13 lista jest
na serwerze i ta ochrona obejmuje także ją.

Jak sprawdzić (przy uruchomionym `zakupy-api` z danymi startowymi):

- otwórz `http://localhost:5173/` – aplikacja przekierowuje na `/login`, a przycisk Wstecz nie wraca
  na `/`,
- zaloguj się jako `ala@example.com` z hasłem `zlehaslo1` – pojawia się komunikat „Zły e-mail lub
  hasło”,
- wpisz hasło krótsze niż 8 znaków – komunikat pod polem pojawia się w trakcie pisania,
- zaloguj się jako `ala@example.com` z hasłem `haslo1234` – aplikacja przechodzi na listę, a menu
  pokazuje adres e-mail,
- odśwież stronę – aplikacja nadal pokazuje listę i zalogowanego użytkownika,
- otwórz `http://localhost:5173/login` – aplikacja przekierowuje na listę,
- w narzędziach deweloperskich, w zakładce _Network_, odpowiedź na `login` ma dwa nagłówki
  `Set-Cookie` z atrybutem `HttpOnly`, a polecenie `document.cookie` w konsoli zwraca pusty tekst,
- wyloguj się – aplikacja przechodzi na stronę logowania,
- w menu wybierz „Nowe konto”, wpisz nowy e-mail i kliknij „Załóż konto” – aplikacja loguje na nowe
  konto. Po ponownym wylogowaniu próba założenia konta z tym samym e-mailem kończy się komunikatem
  „Ten e-mail jest już zajęty”.

## Krok 13 – lista na serwerze

`useShoppingList` przestaje korzystać z localStorage (plik `storage.ts` znika) i wysyła żądania do
API:

| Czynność | Żądanie |
| --- | --- |
| wczytanie listy | `GET /items` |
| dodanie produktu | `POST /items` z ciałem `{ name }` |
| odhaczenie | `PATCH /items/:id` z ciałem `{ bought }` |
| usunięcie | `DELETE /items/:id` |

Identyfikatory nadaje teraz serwer, więc `crypto.randomUUID()` znika z hooka. `itemSchema` ma w obu
projektach te same reguły dla nazwy i pola `bought`, dlatego hook sprawdza nim każdy produkt z
odpowiedzi serwera.

### Wczytanie listy

Hook ma dwa nowe stany: `loading` (lista jeszcze nie przyszła) i `error` (komunikat ostatniego
błędu). Listę wczytuje efekt zbudowany tak samo jak w `useAuthState`:

```ts
useEffect(() => {
  async function loadItems() {
    try {
      setItems(await api.get('/items').json(itemsSchema))
    } catch (e) {
      setError(errorText(e))
    } finally {
      setLoading(false)
    }
  }
  loadItems()
}, [])
```

`itemsSchema` to `z.array(itemSchema)`, tak jak `savedItemsSchema` z kroku 10. `ShoppingList` w
czasie wczytywania pokazuje napis „Wczytywanie listy...”, a pod formularzem komunikat błędu, jeśli
jakiś jest.

### Zmiany po odpowiedzi serwera

```ts
async function addItem(name: string) {
  setError('')
  try {
    const item = await api.post('/items', { json: { name } }).json(itemSchema)
    setItems((current) => [...current, item])
    return true
  } catch (e) {
    setError(errorText(e))
    return false
  }
}
```

- widok zmienia się dopiero po odpowiedzi serwera. Gdy serwer odrzuci zmianę, np. produkt o tej
  nazwie już jest na liście (409), lista zostaje bez zmian, a pod formularzem pojawia się komunikat.
  Checkbox również zmienia stan dopiero po odpowiedzi, co przy serwerze na tym samym komputerze trwa
  kilka milisekund,
- `setItems` dostaje funkcję zamiast nowej tablicy. Zanim przyjdzie odpowiedź, inne żądanie mogło
  już zmienić listę. Zmienna `items` w funkcji to stan z chwili kliknięcia, a parametr `current` to
  stan aktualny w chwili zmiany. W krokach 4–12 lista zmieniała się od razu po kliknięciu, więc obie
  wartości były takie same,
- `toggleItem` wysyła nową wartość `bought` i podmienia produkt na ten z odpowiedzi serwera, a
  `removeItem` usuwa produkt z listy po odpowiedzi 204. Odpowiedź 204 (No Content) nie ma ciała,
  więc `removeItem` nie wywołuje `.json()`,
- dopóki nie przyjdzie odpowiedź, interfejs nie blokuje kolejnych kliknięć. Dwa szybkie kliknięcia
  checkboxa wysyłają dwa razy tę samą wartość `bought`, a dwukrotne wysłanie formularza kończy się
  komunikatem o produkcie, który już jest na liście,
- `addItem` zwraca `true`, gdy serwer przyjął produkt. `useItemForm` czyści pole tylko wtedy, więc
  po błędzie nazwa zostaje w polu do poprawienia. Typ propsa `onAdd` zmienia się na `(name: string)
  => Promise<boolean>`. Formularz logowania z kroku 12 obsługuje błąd inaczej, bo komunikat
  wyświetla sam formularz. Błąd listy dotyczy też odhaczania i usuwania, więc hook listy trzyma go
  we własnym stanie `error`, a formularzowi przekazuje tylko informację o powodzeniu.

`ItemList` i `ItemRow` się nie zmieniają. Props `onToggle` ma typ `(id: string) => void`, a
przekazywana funkcja jest `async` i zwraca obietnicę. TypeScript na to pozwala, bo typ `void` w
propsie oznacza, że wynik funkcji nie jest używany.

Token dostępu (access token) z `zakupy-api` jest ważny 15 minut. Po tym czasie przeglądarka usuwa
ciasteczko `access_token`, każda zmiana listy kończy się komunikatem „Brak tokenu”, a przekierowanie
na stronę logowania następuje dopiero po odświeżeniu strony. Poprawia to krok 14.

Jak sprawdzić:

- zaloguj się jako `ala@example.com` – lista pochodzi z bazy (Mleko, Chleb, Jajka),
- dodaj „Mleko” – pojawia się komunikat „Produkt Mleko jest już na liście”, a nazwa zostaje w polu,
- dodaj, odhacz i usuń produkt, a potem odśwież stronę – zmiany zostają,
- w zakładce _Network_ przy dodawaniu produktu widać dwa żądania do `/items`: żądanie wstępne
  `OPTIONS` i właściwe `POST`. Żądanie wstępne poprzedza także każde `PATCH` i `DELETE`, bo
  bez żądania wstępnego przeglądarka wysyła do innego pochodzenia tylko metody `GET`, `HEAD` i
  `POST` z prostymi nagłówkami,
- zatrzymaj serwer i odhacz produkt – pojawia się komunikat „Brak połączenia z serwerem”,
- wyloguj się i załóż drugie konto – jego lista jest pusta.

## Krok 14 – odświeżanie tokenu

Token dostępu z ciasteczka `access_token` jest ważny 15 minut, a token odświeżający (refresh token)
z ciasteczka `refresh_token` 7 dni (`ACCESS_TOKEN_TTL` i `REFRESH_TOKEN_TTL` w pliku `.env` projektu
`zakupy-api`). Po wygaśnięciu tokenu dostępu API odpowiada 401, a `POST /auth/refresh` wymienia
token odświeżający na nową parę ciasteczek. Instancja `api` w `src/api.ts` dostaje więc hook
`afterResponse`, czyli funkcję, którą ky wywołuje po każdej odpowiedzi. Hooki ky nie mają związku z
hookami Reacta. Po odpowiedzi 401 hook odświeża tokeny i ponawia żądanie:

```ts
hooks: {
  afterResponse: [
    async ({ request, response, retryCount }) => {
      const isLogin = request.url.endsWith('/auth/login')
      if (response.status !== 401 || isLogin || retryCount > 0) {
        return
      }
      if (await refreshSession()) {
        return ky.retry()
      }
    },
  ],
},
```

- hook bez wyniku (`return`) zostawia odpowiedź bez zmian, a `ky.retry()` każe ky wysłać to samo
  żądanie jeszcze raz,
- `ky.retry()` ponawia żądanie niezależnie od metody, także `POST` i `PATCH`. Jest to bezpieczne, bo
  przy odpowiedzi 401 serwer nie wykonał operacji. Ponowienie następuje po domyślnym odstępie 0,3 s,
- odpowiedź 401 na `/auth/login` oznacza złe hasło, a nie wygasły token, więc nie ma czego
  odświeżać,
- `retryCount` to numer ponowienia. Gdy ponowione żądanie znów dostanie 401, hook nie odświeża
  drugi raz, a ky zgłasza błąd `HTTPError`,
- ciasteczko `refresh_token` ma ścieżkę `/auth`, więc przeglądarka dołącza je tylko do żądań
  `/auth/...`. JavaScript strony nadal nie widzi żadnego tokenu.

### Jedno odświeżenie dla kilku żądań

`zakupy-api` przy każdym odświeżeniu wydaje nowy token odświeżający, a stary przestaje działać
(rotacja tokenów, token rotation). Gdy dwa żądania dostaną 401 w tym samym czasie, drugie
odświeżenie wysłałoby zużyty już token i zakończyło sesję. Tak dzieje się przy starcie aplikacji, bo
`StrictMode` uruchamia efekt z `GET /auth/me` dwa razy. Dlatego trwające odświeżenie jest
zapamiętane w zmiennej `refreshing`, a każde kolejne żądanie czeka na tę samą obietnicę:

```ts
let refreshing: Promise<boolean> | null = null

function refreshSession() {
  if (refreshing === null) {
    refreshing = ky
      .post(`${API_URL}/auth/refresh`, { credentials: 'include' })
      .then(() => true)
      .catch(() => false)
      .finally(() => {
        refreshing = null
      })
  }
  return refreshing
}
```

Odświeżenie korzysta ze zwykłego `ky`, a nie z instancji `api`. Przez instancję `api` odpowiedź 401
na `/auth/refresh` trafiłaby do hooka, który czekałby na obietnicę `refreshing`, czyli na koniec tego
samego żądania. Żądanie nie zakończyłoby się nigdy.
`finally` zeruje zmienną po zakończeniu odświeżenia, więc po kolejnym wygaśnięciu tokenu rozpocznie
się nowe odświeżenie.

Zmienna `refreshing` istnieje osobno w każdej karcie. Gdy dwie karty z aplikacją dostaną 401 w tym
samym czasie, każda wyśle własne odświeżenie i jedna z nich przejdzie na stronę logowania.

### Koniec sesji

Gdy odświeżenie się nie uda, bo token odświeżający wygasł albo użytkownik wylogował się w innej
karcie, hook kończy działanie bez wyniku. Żądanie kończy się wtedy błędem `HTTPError` ze statusem
401, który trafia do `catch` w miejscu wywołania. Hook `useShoppingList` obsługuje go we wspólnej
funkcji `handleError`:

```ts
const { endSession } = useAuth()

function handleError(e: unknown) {
  if (isHTTPError(e) && e.response.status === 401) {
    endSession()
    return
  }
  setError(errorText(e))
}
```

Odpowiedź 401 dociera do `handleError` dopiero po nieudanym odświeżeniu tokenu, więc oznacza koniec
sesji. Funkcja `endSession` z `useAuthState` ustawia `user` na `null`, a `ProtectedRoute` z kroku 12
przekierowuje z listy na stronę logowania. `useShoppingList` pobiera `endSession` z kontekstu przez
`useAuth()`, tak jak komponenty z kroku 12. Każdy inny błąd trafia jak dotąd do stanu `error`.
Efekt wczytujący listę zostaje bez zmian, bo lista wczytuje się zaraz po sprawdzeniu sesji przez
`GET /auth/me`.

Gdy nikt nie jest zalogowany, aplikacja po starcie także próbuje odświeżyć tokeny. Po odpowiedzi 401
na `GET /auth/me` wysyła `POST /auth/refresh`, który również kończy się odpowiedzią 401. `catch` w
`useAuthState` ustawia wtedy `user` na `null`, tak jak w kroku 12, a w konsoli widać dodatkowo
czerwoną odpowiedź 401 na `POST /auth/refresh`.

Jak sprawdzić:

- w pliku `.env` projektu `zakupy-api` ustaw `ACCESS_TOKEN_TTL=10` i uruchom serwer ponownie,
- zaloguj się, odczekaj 10 sekund i odhacz produkt – w zakładce _Network_ widać kolejno `PATCH` z
  odpowiedzią 401, `POST /auth/refresh` z odpowiedzią 200 i ponowiony `PATCH` z odpowiedzią 200
  (żądania wstępne `OPTIONS` pominięto),
- odczekaj 10 sekund i odśwież stronę – widać dwa `GET /auth/me` z odpowiedzią 401, tylko jedno
  `POST /auth/refresh`, a po nim dwa ponowione `GET /auth/me` z odpowiedzią 200,
- otwórz aplikację w drugiej karcie i wyloguj się w niej, a potem odhacz produkt w pierwszej karcie
  – pierwsza karta przechodzi na stronę logowania,
- przywróć `ACCESS_TOKEN_TTL=900` i uruchom serwer ponownie.
