# Library API architecture

## Current implementation

The application is a Java 21 / Spring Boot REST API built with Maven. It has no database or external runtime service. `LibraryService` stores `Book` records in a process-local `ConcurrentHashMap<Long, Book>` and generates identifiers with an `AtomicLong`; all catalog data is lost when the process restarts. A book is an immutable record containing `id`, `title`, `author`, and `available`.

`BookController` exposes `/api/books` endpoints. It delegates catalog and state-transition operations to `LibraryService`. `CreateBookRequest` applies Jakarta Bean Validation's `@NotBlank` constraints to title and author. `ApiExceptionHandler` maps validation failures to HTTP 400, missing-book exceptions to HTTP 404, and state-conflict exceptions to HTTP 409, each with an `ApiError` message.

## Components

```mermaid
flowchart LR
    Client[HTTP client]
    Controller[BookController]
    Request[CreateBookRequest validation]
    Service[LibraryService]
    Model[Book record]
    Store[(ConcurrentHashMap in process)]
    Errors[ApiExceptionHandler]
    ErrorBody[ApiError]

    Client -->|REST request| Controller
    Controller -->|create request| Request
    Controller -->|catalog and state operations| Service
    Service -->|read or update| Store
    Store -->|Book values| Service
    Service -->|Book response| Controller
    Service -.->|not found or conflict| Errors
    Request -.->|validation failure| Errors
    Errors --> ErrorBody
    Controller -->|successful HTTP response| Client
    Errors -->|error status and ApiError response| Client
```

## Request/data flow

```mermaid
sequenceDiagram
    participant C as HTTP client
    participant W as BookController
    participant S as LibraryService
    participant M as ConcurrentHashMap
    participant H as ApiExceptionHandler

    C->>W: POST /api/books/{id}/checkout
    W->>S: checkout(id)
    S->>M: compute(id, transition)
    alt book exists and is available
        M-->>S: updated Book (available=false)
        S-->>W: Book
        W-->>C: 200 JSON
    else book is absent
        S-->>H: BookNotFoundException
        H-->>C: 404 ApiError
    else book is already checked out
        S-->>H: BookConflictException
        H-->>C: 409 ApiError
    end
```

The return endpoint uses the same service transition mechanism with the expected and updated availability reversed. Create requests are validated at the controller boundary before the service creates a trimmed, available `Book`. This description records the current implementation; it does not propose a new architecture or persistent storage.

## Runtime and verification boundary

The API is local and listens on port 8080 by default. Unit/web-layer verification uses Maven and Spring's test support. Playwright API tests use the request fixture against a running local API; they do not require a browser or external application service.
