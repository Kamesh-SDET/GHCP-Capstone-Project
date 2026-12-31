# Library Management API business requirements

## Goal

Provide a small local API for maintaining a library catalog and tracking whether books are available or checked out. This demo is the product context for the capstone's AI-assisted SDLC workflow.

## Functional requirements

1. A client can list all books and retrieve a book by identifier.
2. A client can add a book with a non-blank title and author.
3. A newly added book receives a unique identifier and starts as available.
4. A client can check out an available book and return a checked-out book.
5. Unknown identifiers return HTTP 404.
6. Invalid book submissions return HTTP 400; invalid checkout/return state transitions return HTTP 409.
7. A client can filter the book list by availability with the optional `available` query parameter.

## Constraints

- Storage is in memory and resets when the application restarts.
- No authentication, persistence, fines, due dates, or external integrations are in the initial scope.
- The implementation uses Java 21, Maven, and Spring Boot.

## Acceptance criteria for the initial API

- `GET /api/books` returns HTTP 200 and a JSON array.
- `GET /api/books/{id}` returns HTTP 200 for an existing book and HTTP 404 for an unknown ID.
- `POST /api/books` accepts non-blank `title` and `author`, returns HTTP 201, a unique `id`, `available: true`, and a `Location` header.
- A missing or blank title/author returns HTTP 400 with a useful error body.
- `POST /api/books/{id}/checkout` changes an available book to unavailable and returns HTTP 200.
- Checking out an unavailable book returns HTTP 409 without changing its state.
- `POST /api/books/{id}/return` changes a checked-out book to available and returns HTTP 200.
- Returning a book that is already available returns HTTP 409.
- Checkout or return for an unknown ID returns HTTP 404.

## Acceptance criteria for filtering by availability

- `GET /api/books?available=true` returns HTTP 200 and only available books; `?available=false` returns only checked-out books.
- Without the parameter, all books are returned. Results are in ascending `id` order in every case.
- When no book matches, the response is HTTP 200 and an empty array.
- Any value other than `true` or `false`, including an empty value, returns HTTP 400 with an error body whose `message` names `available`.
