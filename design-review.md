# Design review record

## Status: completed

The architecture review is complete against the inspected Java 21 / Spring implementation. The separate requirements-documentation finding is recorded below and was repaired in this change; it is not an architecture discrepancy.

## Review scope

The review compared `requirements.md` with the approved KAN-5 `book_borrowing` story and existing `docs/business-requirements.md`, and verified that `architecture.md` reflects the current Java/Spring implementation. No product requirement was inferred to fill an unanswered question.

## Findings and resolutions

- **Architecture:** The architecture description matches the inspected Java 21 / Spring code. The `BookController` → `LibraryService` flow, process-local `ConcurrentHashMap` storage, `AtomicLong` identifier generation, request validation, and exception-to-HTTP error mapping are accurately described.
- **Data-loss risk:** Catalog data is lost on restart because storage is in memory. This risk is documented in `architecture.md` and is out of scope; no persistence change is proposed.
- **Architecture discrepancy:** None found.
- **Requirements documentation:** The KAN-5 story and explicit assumptions were missing from `requirements.md`. This was a separate documentation finding, not an architecture discrepancy, and is resolved by adding the exact story and explicit assumptions to `requirements.md`.
