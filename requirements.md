# Book borrowing and return requirements

## Purpose and source

This document records the product requirements for the book-borrowing and return work from the existing KAN-5 story. The KAN-5 story is the approved requirements source for this scope; `docs/business-requirements.md` supplies the existing API context and acceptance criteria. This is a product-requirements document, not a statement of the later SDLC automation work.

Project clarifications: the user selected `book_borrowing` (the existing KAN-5 story) as the requirements basis and approved Playwright tests in CI. The Playwright decision is a delivery/verification choice, not a new product behavior. No unanswered product question is resolved or inferred here.

## KAN-5 story

As a library API client, I want checkout and return requests to enforce valid book state transitions and report unknown books consistently, so that book availability remains accurate.

## Assumptions

- The catalog is in-memory only; data is not persisted across application restarts.
- No authentication, persistence, fines, or due dates are assumed.
- The existing API behavior and tests are the baseline for this scope.
- No borrower identity, reservations, lending periods, or external integrations are assumed.

## Scope

### In scope

- Maintain a book catalog through the existing REST API so a book can be identified before a borrowing transition.
- Represent whether each book is available or checked out.
- Check out an available book and return a checked-out book.
- Reject unknown book identifiers and invalid availability transitions using the established API error behavior.
- Validate the borrowing and return behavior with automated tests.

### Out of scope

- Authentication, persistence across application restarts, fines, due dates, or external integrations.
- New borrowing actors, borrower identity, reservations, lending periods, or other behavior not established by KAN-5 or the existing business requirements.
- Changes to the application architecture or implementation as part of documenting this scope.

## Acceptance criteria

The following criteria capture the existing API behavior required for book borrowing and return:

1. `POST /api/books` accepts a non-blank title and author, creates a book with a unique identifier as available, returns HTTP 201, and includes its identifier and a `Location` header.
2. A missing or blank title or author is rejected with HTTP 400 and a useful error body.
3. `GET /api/books` returns HTTP 200 and a JSON array; `GET /api/books/{id}` returns HTTP 200 for an existing book and HTTP 404 for an unknown identifier.
4. `POST /api/books/{id}/checkout` changes an available book to unavailable and returns HTTP 200.
5. Checking out a book that is already unavailable returns HTTP 409 and does not change its state.
6. `POST /api/books/{id}/return` changes a checked-out book to available and returns HTTP 200.
7. Returning a book that is already available returns HTTP 409.
8. Checkout or return for an unknown identifier returns HTTP 404.

These criteria do not specify a borrower, return deadline, persistence, or any additional error/status contract. Those details remain unspecified rather than assumed.

## Traceability

| Requirement source | Captured here |
| --- | --- |
| Existing KAN-5 `book_borrowing` story | Borrowing and return scope; approved requirements basis |
| `docs/business-requirements.md` | Existing API routes, validation, state transitions, and HTTP outcomes |
| User project clarification | Playwright in CI is a verification decision only |
