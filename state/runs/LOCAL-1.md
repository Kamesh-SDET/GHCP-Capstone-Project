# LOCAL-1: Filter the Library Management book list by availability

- Phase: done (local run; changes uncommitted)
- Jira: skipped by user for this run
- Branch: feature/local-1-filter-by-availability
- Base SHA: 79399f2034549be0888887f525072b6543e6f547
- Changes that existed before the run (not part of this story): .mcp.json, README.md "Claude Code workflow" section, .claude/, CLAUDE.md, state/runs/
- Confluence: skipped, draft only

## Requirement and scope

As an API client, I want to filter the Library Management book list by availability, so I can get only the available or only the checked-out books.

In scope: optional `available` query parameter on `GET /api/books`; HTTP 400 with the existing JSON error shape (`message`) for invalid values; automated tests; updates to `docs/business-requirements.md` and the README endpoint list.

Out of scope: other filters, pagination, configurable sorting, changes to book fields or other endpoints, persistence, authentication, UI.

Approved decisions: only `true` and `false` are accepted; an empty value is an error. Unrecognized parameters are still ignored.

## Acceptance criteria

Setup for AC1-AC3 and AC8: the catalog contains only A (available) and B (checked out), with A's ID lower than B's.

- AC1. `GET /api/books?available=true` returns 200 and an array with only A, `available: true`.
- AC2. `GET /api/books?available=false` returns 200 and an array with only B, `available: false`.
- AC3. `GET /api/books` returns 200 and A then B (existing behavior).
- AC4. With no checked-out books, `?available=false` returns 200 and `[]`. With no available books, `?available=true` returns 200 and `[]`.
- AC5. `?available=` followed by `maybe`, `1` or `yes` returns 400 with a JSON body whose `message` contains `available`.
- AC6. `?available=` (empty) returns 400 with a JSON body whose `message` contains `available`.
- AC7. After checkout (200), a book is in `?available=false` and not in `?available=true`. After return (200), the reverse.
- AC8. With a second available book C (ID higher than B), `?available=true` returns 200 and A then C (ascending `id`), each with exactly `id`, `title`, `author`, `available`.
- AC9. The existing automated tests pass without changes to their expected results.

## Environment

Maven is not on PATH. In each Bash command first run:
`export PATH="/c/tools/apache-maven-3.10.3-bin/apache-maven-3.10.3/bin:$PATH"`

## Findings

| ID | Source | Severity | Summary | Round | Status |
| --- | --- | --- | --- | --- | --- |

## Validation evidence

Verify command: BUILD SUCCESS, 18 tests, 0 failures. API tested over HTTP on port 8080.

| Criterion | Check | Expected | Actual | Result |
| --- | --- | --- | --- | --- |
| AC1 | GET ?available=true (A available, B checked out) | 200, only A | 200, only A | PASS |
| AC2 | GET ?available=false (same state) | 200, only B | 200, only B | PASS |
| AC3 | GET without parameter | 200, A then B | 200, A then B | PASS |
| AC4 | Both filters with no matching books | 200 [] | 200 [] for both | PASS |
| AC5 | maybe, 1, yes | 400, message names available | 400 "Query parameter 'available' must be true or false" | PASS |
| AC6 | Empty value | 400, message names available | 400, same body | PASS |
| AC7 | Checkout, then return | Book moves between filters | As expected | PASS |
| AC8 | A and C available, B checked out | A then C, 4 fields each | As expected | PASS |
| AC9 | BookControllerTest unmodified | 6 of 6 pass | 6 of 6 pass | PASS |
| Regression | library-api-smoke.ps1 | Pass | Pass | PASS |

Observation: a repeated parameter (?available=true&available=false) returns 400.

## Log

| Phase | Agent | Outcome |
| --- | --- | --- |
| preflight | orchestrator | Baseline verify passed, 6 tests |
| planning | sdlc-planner | Story drafted; approved by user on 2026-12-31 |
| implementing | sdlc-implementor | Reported done; 18 tests pass (12 new) |
| reviewing | sdlc-reviewer | CLEAN, no findings (read-only review, tests not run by reviewer) |
| validating | sdlc-validator | PASS on AC1-AC9, verify and smoke test |
| debugging | sdlc-debugger | Not needed, no findings |
| documenting | sdlc-documenter | Draft saved in LOCAL-1-confluence-draft.md; not published (user skipped Confluence) |
| drill | sdlc-debugger | Separate test on a scratch copy with a planted bug: root cause correctly identified. Not part of this story |
