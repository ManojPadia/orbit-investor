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

Clean Architecture, one set of layers per feature under
`lib/features/<feature>/`. Arrows point the way imports go: always inward,
toward the domain. The domain declares what it needs (repository contracts);
the data layer implements it; each feature's `di.dart` wires the two
together. Shared code lives in `lib/core/`, split the same way, and never
imports a feature. `test/architecture/layer_rules_test.dart` fails the build
if any import points the wrong way.

```mermaid
flowchart TB
  subgraph APP["lib/app + main.dart (app composition root)"]
    MAIN["main.dart<br/>Hive, keystore, RestoreSession, ProviderScope"]
    ROUTER["router.dart · app_interceptors.dart<br/>go_router, auth redirect, auth interceptor wiring"]
  end

  subgraph FEATURE["lib/features/&lt;feature&gt;"]
    P["presentation<br/>providers/ (Notifiers) · screens/ · widgets/<br/>render state, call use cases"]
    DI["di.dart<br/>composition root<br/>data source → repository → use case"]
    subgraph DOMAIN["domain (plain Dart)"]
      UC["usecases/<br/>Login, GetHoldings, GetTransactionPage…"]
      RC["repositories/<br/>abstract contracts"]
      E["entities/<br/>immutable classes + rules"]
    end
    subgraph DATA["data"]
      RI["repositories/<br/>…RepositoryImpl"]
      DS["datasources/<br/>remote (ApiClient) · local (keystore)"]
      MD["models/<br/>json_serializable + toEntity()"]
    end
    P --> UC
    P --> E
    P --> DI
    DI --> RI
    DI --> UC
    UC --> RC
    UC --> E
    RI -. implements .-> RC
    RI --> DS
    RI --> MD
    MD --> E
  end

  subgraph CORE["lib/core (feature-agnostic)"]
    CD["core/domain<br/>Failure, Fetched, UseCase, enums"]
    CDATA["core/data<br/>ApiClient, error mapper, networkFirst,<br/>enum codec, SecureStore, CacheStore, mock server"]
    CP["core/presentation<br/>widgets, theme, Fmt,<br/>failure messages, enum labels"]
  end

  APP --> FEATURE
  DOMAIN --> CD
  DATA --> CDATA
  P --> CP
```

- **domain**
  - Holds: Entities and their rules, repository contracts, use cases (`UseCase<T, P>`), validators that return error enums
  - Never: Flutter, Riverpod, Dio, `json_annotation`, user-facing text, anything from data or presentation
- **data**
  - Holds: `json_serializable` models with `toEntity()`, remote and local data sources, repository implementations (`networkFirst` + `CacheStore`)
  - Never: Raw exceptions leaking upward (every failure is a typed `Failure`), widgets, Riverpod
- **presentation**
  - Holds: `Notifier` / `AsyncNotifier` controllers that call use cases, screens and small widgets that `ref.watch` state (often a `select` slice), the wording of failures, enums and validation errors
  - Never: Imports from `data/`, business rules, `setState`, hard-coded strings
- **di.dart**
  - Holds: Riverpod providers that build each data source, repository and use case
  - Never: Logic: it only wires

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
  N --> U["Use case"]
  U --> R["RepositoryImpl"]
  R --> NF{{"networkFirst()"}}
  NF --> RDS["Remote data source"]
  RDS --> AC["ApiClient"]
  AC --> DIO["Dio<br/>timeouts"]
  DIO --> AI["AuthInterceptor<br/>Bearer token,<br/>401 → expire session"]
  AI --> MI["MockApiInterceptor<br/>latency, connectivity,<br/>simulated failures"]
  MI --> MB[("MockBackend<br/>assets/mock/*.json")]

  MB -. "JSON / 4xx / 5xx" .-> AC
  AC -. "JSON body, or a typed Failure" .-> NF
  NF -- "success: store raw JSON" --> C[("Encrypted Hive cache<br/>AES-256, key in keystore")]
  NF -- "offline / timeout / 5xx:<br/>read cached copy" --> C
  NF -. "JSON → Model → entity:<br/>Fetched(entity, cachedAt?)" .-> U
  U -.-> N
  N -. "AsyncValue: loading /<br/>data / empty / error" .-> W
```

```mermaid
flowchart TB
  START(["Repository read"]) --> FETCH["Request + parse"]
  FETCH -->|ok| SAVE["Write raw JSON to cache"] --> FRESH(["Fetched(data)<br/>no banner"])
  FETCH -->|fails| MAP["mapError → Failure"]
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
  participant UC as Login (use case)
  participant AR as AuthRepository
  participant API as Dio + MockBackend
  participant SC as SessionController
  participant KS as Keystore (SecureStore)
  participant CS as Encrypted cache
  participant RT as GoRouter

  U->>LS: Enter username + password, tap Log in
  LS->>LC: submit(username, password)
  LC->>LC: Ignore if already submitting or input breaks the rules
  LC->>UC: Login(LoginParams)
  UC->>UC: Trim and validate again (domain rules)
  UC->>AR: login(clean username, password)
  AR->>API: POST /auth/login (credentials in the body only)
  alt Wrong credentials
    API-->>AR: 401 INVALID_CREDENTIALS
    AR-->>LC: InvalidCredentialsFailure
    LC-->>LS: "Invalid username or password" (password field cleared)
  else Success
    API-->>AR: 200 {token, expiresAt, investor}
    AR-->>LC: Session (entity)
    LC->>SC: signIn(session)
    SC->>CS: StartSession: clear() (no data from an earlier session)
    SC->>KS: StartSession: save token, expiry, investor (never the password)
    SC->>SC: start expiry timer
    SC-->>RT: Authenticated
    RT-->>U: replace /login with /home (Back cannot return)
  end

  Note over SC,RT: Later, the session ends
  alt Token expires (timer) or any API call returns 401
    SC->>KS: EndSession: delete session
    SC->>CS: clear()
    SC-->>RT: Unauthenticated(sessionExpired)
    RT-->>U: /login with "Your session has expired"
  else User taps Logout
    SC->>KS: EndSession: delete session
    SC->>CS: clear()
    RT-->>U: /login
  end

  Note over SC,KS: On launch, main.dart runs RestoreSession against the keystore.<br/>If it is still valid, the user goes straight to Home.<br/>If it has expired, the session and the cache are wiped.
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
