# Orbit Investor — design diagrams

GitHub renders these Mermaid diagrams inline. They show five views of the
app: how the code is layered, how screens are routed, how a request travels
(including the offline path), how login and session expiry work, and how
transaction paging behaves.

- [1. Layered architecture](#1-layered-architecture)
- [2. Navigation and route tree](#2-navigation-and-route-tree)
- [3. Data flow and the offline cache](#3-data-flow-and-the-offline-cache)
- [4. Login and session lifecycle](#4-login-and-session-lifecycle)
- [5. Pagination state machine](#5-pagination-state-machine)

---

## 1. Layered architecture

Each feature has its own layers under `lib/features/<feature>/`. Arrows
point the way imports go: always inward. Shared code lives in `lib/core/`,
which never imports a feature. `lib/app/` and `main.dart` wire everything
together.

```mermaid
flowchart TB
  subgraph APP["lib/app + main.dart (composition root)"]
    MAIN["main.dart<br/>Hive, keystore, restore session, ProviderScope"]
    ROUTER["router.dart<br/>go_router, auth redirect, tab shell"]
  end

  subgraph FEATURE["lib/features/&lt;feature&gt;"]
    P["presentation<br/>screens and widgets<br/>(render state, forward intent)"]
    A["application<br/>Riverpod Notifier / AsyncNotifier<br/>(state, validation, orchestration)"]
    D["data<br/>repositories<br/>(API + encrypted cache)"]
    M["domain<br/>models, enums, pure rules<br/>(no Flutter imports)"]
    P --> A --> D --> M
    A --> M
    P --> M
  end

  subgraph CORE["lib/core (feature-agnostic)"]
    NET["network<br/>ApiClient, ApiException,<br/>error mapper, mock server"]
    STORE["storage<br/>SecureStore, CacheStore"]
    UI["widgets, theme, Fmt,<br/>constants, AppLogger"]
  end

  APP --> FEATURE
  D --> NET
  D --> STORE
  P --> UI
  A --> STORE
```

- **presentation**
  - Holds: Screens and small widgets that `ref.watch` state (often a `select` slice) and call controller methods
  - Never: Business logic, `setState`, formatting, hard-coded strings
- **application**
  - Holds: `Notifier` / `AsyncNotifier` controllers and derived providers
  - Never: Dio types, widgets
- **data**
  - Holds: Repositories behind interfaces; `networkFirst` + `CacheStore`
  - Never: Raw exceptions leaking upward
- **domain**
  - Holds: `json_serializable` models, enums with an "Other" fallback, calculator, validators
  - Never: Flutter imports

---

## 2. Navigation and route tree

`StatefulShellRoute.indexedStack` gives each bottom tab its own navigator,
kept alive in an `IndexedStack`. Each tab keeps its stack, scroll position
and state, and sub-screens show with the bottom bar. One `redirect` reads
the session, so a signed-out user can only reach `/login`. Because the
redirect *replaces* the location, Back can never return to Login after
signing in.

```mermaid
flowchart TB
  ROOT(("GoRouter<br/>redirect on AuthState"))
  ROOT --> LOGIN["/login<br/>LoginScreen"]
  ROOT --> SHELL["StatefulShellRoute.indexedStack<br/>AppShell + NavigationBar"]

  SHELL --> B0["Branch 0 · Home"]
  SHELL --> B1["Branch 1 · Portfolio"]
  SHELL --> B2["Branch 2 · Calculator"]

  B0 --> HOME["/home<br/>HomeScreen"]
  HOME --> HIST["/home/transactions<br/>TransactionHistoryScreen"]
  HIST --> DET["/home/transactions/:transactionId<br/>TransactionDetailsScreen<br/>(extra: tapped row, for the header)"]

  B1 --> PORT["/portfolio<br/>PortfolioScreen"]
  PORT --> SCH["/portfolio/schemes/:schemeCode<br/>SchemeDetailsScreen<br/>(extra: folio, never in the URL)"]

  B2 --> CALC["/calculator<br/>CalculatorScreen"]
```

**Android Back (NAV-04):** pop inside the current tab, then go to the Home
tab, then ask before exiting the app. Tapping the active tab again returns it
to its root.

---

## 3. Data flow and the offline cache

Every read goes through the same pipeline. The "server" is a mock backend
plugged in as the last Dio interceptor. Everything above it — auth header,
timeouts, status codes, error mapping, JSON parsing — is the code a real
backend would use.

```mermaid
flowchart LR
  W["Widget<br/>ref.watch"] --> N["Notifier /<br/>FutureProvider"]
  N --> R["Repository"]
  R --> NF{{"networkFirst()"}}
  NF --> AC["ApiClient<br/>get / post + parser"]
  AC --> DIO["Dio<br/>timeouts"]
  DIO --> AI["AuthInterceptor<br/>Bearer token,<br/>401 → expire session"]
  AI --> MI["MockApiInterceptor<br/>latency, connectivity,<br/>simulated failures"]
  MI --> MB[("MockBackend<br/>assets/mock/*.json")]

  MB -. "JSON / 4xx / 5xx" .-> AC
  AC -. "Model, or a typed ApiException" .-> NF
  NF -- "success: store raw JSON" --> C[("Encrypted Hive cache<br/>AES-256, key in keystore")]
  NF -- "offline / timeout / 5xx:<br/>read cached copy" --> C
  NF -. "Fetched(data, cachedAt?)" .-> N
  N -. "AsyncValue: loading /<br/>data / empty / error" .-> W
```

```mermaid
flowchart TB
  START(["Repository read"]) --> FETCH["Request + parse"]
  FETCH -->|ok| SAVE["Write raw JSON to cache"] --> FRESH(["Fetched(data)<br/>no banner"])
  FETCH -->|fails| MAP["mapError → ApiException"]
  MAP --> Q{"Offline, timeout<br/>or 5xx?"}
  Q -->|no: 401, 404,<br/>invalid response| ERR(["Throw: error view<br/>or not-found view"])
  Q -->|yes| HAS{"Cached copy<br/>readable?"}
  HAS -->|no| ERR2(["Throw: error + Retry"])
  HAS -->|yes| STALE(["Fetched(data, cachedAt)<br/>Offline · showing saved data from …"])
```

---

## 4. Login and session lifecycle

```mermaid
sequenceDiagram
  autonumber
  actor U as User
  participant LS as LoginScreen
  participant LC as LoginController
  participant AR as AuthRepository
  participant API as Dio + MockBackend
  participant SC as SessionController
  participant KS as Keystore (SecureStore)
  participant CS as Encrypted cache
  participant RT as GoRouter

  U->>LS: Enter username + password, tap Log in
  LS->>LC: submit(username, password)
  LC->>LC: Ignore if already submitting. Trim and validate again
  LC->>AR: login(clean username, password)
  AR->>API: POST /auth/login (credentials in the body only)
  alt Wrong credentials
    API-->>AR: 401 INVALID_CREDENTIALS
    AR-->>LC: InvalidCredentialsException
    LC-->>LS: "Invalid username or password" (password field cleared)
  else Success
    API-->>AR: 200 {token, expiresAt, investor}
    AR-->>LC: Session
    LC->>SC: signIn(session)
    SC->>CS: clear() (no data from an earlier session)
    SC->>KS: save token, expiry, investor (never the password)
    SC->>SC: start expiry timer
    SC-->>RT: Authenticated
    RT-->>U: replace /login with /home (Back cannot return)
  end

  Note over SC,RT: Later, the session ends
  alt Token expires (timer) or any API call returns 401
    SC->>KS: delete session
    SC->>CS: clear()
    SC-->>RT: Unauthenticated(sessionExpired)
    RT-->>U: /login with "Your session has expired"
  else User taps Logout
    SC->>KS: delete session
    SC->>CS: clear()
    RT-->>U: /login
  end

  Note over SC,KS: On launch, main.dart restores the session from the keystore.<br/>If it is still valid, the user goes straight to Home.<br/>If it has expired, the session and the cache are wiped.
```

---

## 5. Pagination state machine

`TransactionHistoryController` (`AsyncNotifier`). The list's last item is a
footer that asks for the next page when `ListView.builder` builds it, which
happens as it nears the screen. The controller guards make sure the same
page is never requested twice.

```mermaid
stateDiagram-v2
  [*] --> LoadingFirst: open History / filter change / pull-to-refresh

  LoadingFirst --> Empty: page 1 has no items
  LoadingFirst --> FirstPageError: page 1 fails
  LoadingFirst --> Idle: page 1 ok, hasMore
  LoadingFirst --> End: page 1 ok, no more pages

  FirstPageError --> LoadingFirst: Retry

  Idle --> LoadingMore: footer built → loadMore()
  LoadingMore --> LoadingMore: loadMore() again → ignored
  LoadingMore --> Idle: page n ok, hasMore (rows appended, duplicates dropped)
  LoadingMore --> End: page n ok, no more (or an empty page)
  LoadingMore --> PageError: page n fails (rows kept)

  PageError --> PageError: scrolling → ignored (no auto-retry)
  PageError --> LoadingMore: inline Retry → retryLoadMore()

  Idle --> LoadingFirst: pull-to-refresh (new generation)
  PageError --> LoadingFirst: pull-to-refresh
  End --> LoadingFirst: pull-to-refresh
  Empty --> LoadingFirst: pull-to-refresh

  End --> [*]
```

- **`loadMore` runs only if `hasMore && !isLoadingMore && pageError == null` and page 1 isn't reloading** — A page is never requested twice at once
- **Each rebuild increments a generation number; a page that arrives for an older generation is dropped** — A refresh mid-load can't append stale rows
- **Rows are de-duplicated by `transactionId`** — A new transaction can shift rows onto the next page
- **`hasMore == false` or an empty page ends the list** — "You've reached the end" shows even if the server is wrong
- **Filters are sent to the server and are part of the cache key** — `hasMore` and offline pages stay correct per filter
