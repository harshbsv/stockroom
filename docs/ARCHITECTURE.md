# Architecture

## Decision 001 — SDK-native state management

Accepted: feature-first MVVM, Flutter ChangeNotifier and ListenableBuilder, ValueNotifier for simple independently reactive values, widget-local state for transient UI. Constructor injection is preferred; no GetX, Riverpod, BLoC or Provider in v0.1. Flutter's own documented architecture distinguishes UI and data layers and demonstrates this approach.

State separation:
- View: rendering, layout, user interactions, form controls.
- ViewModel: immutable view-state snapshots, commands, error/loading flags, pagination, presentation transformations. Does not own domain invariants. Use command-specific pending states; disable duplicate UI submissions.
- Repository: wraps typed generated endpoints, maps expected failures to typed app outcomes, handles scoped caching where justified. Server remains authoritative; read again after writes.
- Composition root: initializes client/auth, repositories and session-scoped dependencies, inject them into routes; dispose them and clear cached data when identity/workspace changes.
- Server endpoint: authenticate, authorize, validate typed input, delegate to focused service.
- Service: database transaction, locks, business rules, DTO mapping.
- PostgreSQL: constraints, relationships, persisted truth.

## Runtime shape

Flutter View → ViewModel → Repository → generated Serverpod Client → Endpoint → Domain Service → PostgreSQL.
Responses flow back through repository and view model to ListenableBuilder. Server is independent of the UI.

Serverpod is responsible for typed transport/protocol generation, authentication and database access. It does not own widget state.

## Directory proposal

Generate the actual package names with the installed stable CLI and respect its layout. Likely structure:

    stockroom/
      AGENTS.md
      docs/
      stockroom_flutter/
        lib/
          main.dart
          app/
            app.dart
            app_dependencies.dart
            router.dart
          core/
            config/
            error/
            theme/
            widgets/
          features/
            session/
              views/
              viewmodels/
              repositories/
            dashboard/
            inventory/
            stock/
            sales/
            reports/
        test/
      stockroom_client/         # generated client/protocol; no edits
      stockroom_server/
        config/
        lib/src/
          endpoints/
          services/
          models/               # version-appropriate protocol declarations
          generated/            # generated output; no edits
        migrations/
        test/integration/
        test/unit/

Do not create an empty directory tree just to match a diagram. Introduce folders as the implementation requires. Keep files readable and domain-specific. Keep generated files according to the scaffold's conventions.

## Navigation and UI state

Use SDK Navigator / Router as long as it remains practical, or a minimal go_router dependency if web URL/deep-link support justifies it. Do not add a router package without documenting the decision. Initial routes: sign-in, dashboard, products, product details, stock movement form/history, new sale, sales history/detail, reports. Route guards improve UX but are not authorization. On narrow widths, switch from sidebar/navigation rail to compact navigation; preserve screen state through explicit view models.

State model:
- Session: use Serverpod's version-appropriate auth state/session manager; wrap bootstrapping, membership and sign-out in a small session adapter and view model.
- Products: list query and selected filters + result rows + loading/error + pagination. Only accept newest async response, and dispose safely.
- Sale: cart items, quantities, quoted prices and request ID; no optimistic stock decrement. Stable request ID until outcome is definitive, replace only when cart changes or a new committed operation begins. On success refresh inventory and dashboard.
- Global: theme via ValueNotifier, repositories scoped to current session. No process-wide mutable singleton state beyond what the official client integration requires.
- Transient: TextEditingController, Form, FocusNode etc owned and disposed by widgets.

Prefer a small immutable state class per complex view model; if state starts to proliferate, reconsider an ADR before importing another state management framework.

## Authentication & authorization

Use official Serverpod auth module for the selected version. In 4.x docs this uses FlutterAuthSessionManager and auth initialization on startup; on Flutter Web review same-origin cookie authentication with httpOnly cookies and HTTPS. Never hand-roll tokens or store raw passwords. Check package-specific instructions for supported providers and verification. Local demo provisioning is dev-only, not publicly open registration. A membership record maps authenticated user identity to workspace and role. The server resolves it on each protected call, not from client input. Distinguish unauthenticated, denied and not found errors without exposing object existence across tenants.

Every query/mutation includes authorized workspace scope. Validate product ownership and sale ownership. Use safe response DTOs to hide costs from staff, not just hidden columns. Sign-out clears state and in-flight result application; invalidate session correctly.

## Database and transaction rules

See DATA_MODEL and API_SPEC. Stock writes lock the relevant product row FOR UPDATE in a transaction. For sales, aggregate duplicate product lines first, acquire locks in stable product-ID order, verify price/active/quantity, insert the sale and lines, update stock, insert movements, and commit. All reads and writes inside the transaction must use its transaction object. PostgreSQL unique constraints and non-negative checks are defense in depth; review generated migrations and add checks safely if the generator lacks support.

Idempotency: unique workspace + requestId for sale and manual movements. Use a normalized request fingerprint or normalized command record; same ID + equivalent content returns original result, different content returns conflict. Protect concurrency with the unique index and transaction; if conflict occurs, abort/roll back, then query the committed record in a fresh transaction. No double decrement. Tests must demonstrate the behavior.

## Error handling and observability

Return safe typed domain errors from endpoints using the selected Serverpod serialization conventions. Map validation, stale price, insufficient stock, duplicate SKU, forbidden, not found, token loss and unexpected failure distinctly. Log server details with correlation ID, but do not expose stack traces, SQL, credentials or user identifiers in public responses. Bound paginated queries; avoid loading full datasets into Flutter. Do not fabricate real-time synchronization or performance claims.

## Deployment topology

Development: generated Serverpod 4.x local database and Flutter web app, no Docker required initially. Test on isolated disposable database. Self-hosted deployment: separate Postgres 16+ instance (container or host service), private interface, persistent volume, scoped credentials and backups. Serve built web app and API on a planned compatible origin through a reverse proxy; verify CORS, cookie/auth behavior and HTTPS before exposure. Use a private VPN or LAN for first demo. No port-forwarding of DB/Redis, no public demo credentials, no public management endpoints. No public deployment until user approves scope and verifies security.

## Implemented architecture diagrams (v0.1)

These diagrams reflect the current endpoint, service, and ViewModel structure. They describe the implemented Web application; native builds are optional and were not release-verified.

### Full stack

```mermaid
flowchart LR
  subgraph Flutter[Flutter Web]
    View[Feature views]
    VM[Feature ViewModels]
    Repo[Repositories]
    Gen[Generated Serverpod client]
    View <--> VM
    VM <--> Repo
    Repo <--> Gen
  end
  subgraph Server[Serverpod server]
    Endpoints[Authenticated endpoints]
    Auth[Authorization resolver]
    Services[Catalog · stock · sales · dashboard · reports]
    Endpoints --> Services
    Services --> Auth
  end
  Gen <-->|typed RPC + cookie session| Endpoints
  Services <--> DB[(PostgreSQL)]
```

### Flutter MVVM request and state flow

```mermaid
sequenceDiagram
  actor User
  participant View as Feature view
  participant VM as ChangeNotifier ViewModel
  participant Repo as Repository
  participant Client as Generated client
  participant Server as Endpoint + service
  participant DB as PostgreSQL
  User->>View: interaction
  View->>VM: command / query
  VM->>VM: set loading or pending state
  VM-->>View: notifyListeners()
  View->>View: ListenableBuilder renders state
  VM->>Repo: typed operation
  Repo->>Client: generated endpoint call
  Client->>Server: authenticated RPC
  Server->>DB: scoped query / transaction
  DB-->>Server: result
  Server-->>Client: typed result or domain error
  Client-->>Repo: response
  Repo-->>VM: app outcome
  VM->>VM: replace state snapshot
  VM-->>View: notifyListeners()
```

### PostgreSQL business entities

```mermaid
erDiagram
  WORKSPACE ||--o{ MEMBERSHIP : has
  WORKSPACE ||--o{ PRODUCT : owns
  WORKSPACE ||--o{ SALE : records
  WORKSPACE ||--o{ SALE_LINE : scopes
  WORKSPACE ||--o{ STOCK_MOVEMENT : scopes
  MEMBERSHIP ||--o{ SALE : creates
  MEMBERSHIP ||--o{ STOCK_MOVEMENT : performs
  SALE ||--|{ SALE_LINE : contains
  SALE o|--o{ STOCK_MOVEMENT : causes
  PRODUCT ||--o{ SALE_LINE : snapshots
  PRODUCT ||--o{ STOCK_MOVEMENT : tracks
  WORKSPACE {
    int id PK
  }
  MEMBERSHIP {
    int id PK
    int workspaceId FK
    uuid authUserId
    string role
    boolean active
  }
  PRODUCT {
    int id PK
    int workspaceId FK
    string sku
    int sellingPriceMinor
    int unitCostMinor
    int onHand
  }
  SALE {
    int id PK
    int workspaceId FK
    int createdByMembershipId FK
    uuid requestId
    string requestFingerprint
    int totalMinor
  }
  SALE_LINE {
    int id PK
    int workspaceId FK
    int saleId FK
    int productId FK
    int quantity
    int unitPriceMinor
    int lineTotalMinor
  }
  STOCK_MOVEMENT {
    int id PK
    int workspaceId FK
    int productId FK
    int actorMembershipId FK
    int saleId FK
    int quantityDelta
    int quantityBefore
    int quantityAfter
  }
```

Composite workspace foreign keys and supplemental checks further constrain cross-workspace relationships and ledger consistency. Serverpod's AuthUser is referenced by membership UUID; it is outside the business ER diagram.

### Atomic sale transaction

```mermaid
flowchart TD
  A[Authenticated command] --> D[Begin transaction] --> B[Resolve active membership and role]
  B --> C[Validate request ID lines ranges and normalized intent]
  C --> E[Find exact prior request under workspace key]
  E -->|same fingerprint| R[Return original sale]
  E -->|different fingerprint| X[Conflict]
  E -->|new request| F[Lock products in stable ID order]
  F --> T{Repeat replay check}
  T -->|match| R
  T -->|changed| X
  T -->|new| G[Check workspace active state expected prices and stock]
  G -->|any failure| Y[Rollback and return typed error]
  G -->|all valid| H[Insert sale header and snapshot lines]
  H --> I[Update each product balance]
  I --> J[Insert matching sale movement per product]
  J --> K[Deferred database completeness and scope checks]
  K --> L[Commit all writes]
  L --> M[Return receipt details]
```

Any validation or write failure aborts the transaction, so sale totals, lines, balances, and movements cannot be partially committed.

### Idempotent request recovery

```mermaid
sequenceDiagram
  actor Staff
  participant UI as Cart ViewModel
  participant API as Sale service
  participant DB as PostgreSQL
  Staff->>UI: Confirm reviewed cart
  UI->>UI: Freeze intent + request UUID
  UI->>API: Submit UUID and normalized lines
  API->>DB: Transaction with unique workspace + UUID
  DB-->>API: Commit sale, lines, balances, movements
  API--xUI: Success response lost
  UI->>UI: Keep original pending intent and UUID
  Staff->>UI: Retry unchanged
  UI->>API: Same UUID and intent
  API->>DB: Compare fingerprint / load committed result
  DB-->>API: Existing matching sale
  API-->>UI: Original receipt result
  UI->>Staff: Show one completed sale
```

For a duplicate-key race where transactions lock disjoint products, the losing transaction rolls back before a fresh transaction reads the winner. Reusing a request ID with changed intent returns a conflict. Web pending intent is same-tab `sessionStorage`; native pending intent exists only in process memory.
