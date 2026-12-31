# LOCAL-1: Filter the Library Management book list by availability

API clients can now filter the Library Management book list by availability. `GET /api/books` accepts an optional `available` query parameter that returns only the available books or only the checked-out books. Previously the endpoint always returned the whole catalog, so clients had to filter it themselves.

## API changes

| Request | Response |
| --- | --- |
| `GET /api/books` | 200, all books (unchanged) |
| `GET /api/books?available=true` | 200, only available books |
| `GET /api/books?available=false` | 200, only checked-out books |
| `GET /api/books?available=<anything else, or empty>` | 400, JSON error body |

- Results are in ascending `id` order, with or without the filter.
- If no book matches, the response is 200 with an empty array.
- The book fields are unchanged: `id`, `title`, `author`, `available`.

### Example: filter for available books

The book data is illustrative.

Request:

    GET /api/books?available=true

Response, HTTP 200:

    [
      {
        "id": 1,
        "title": "Example Title",
        "author": "Example Author",
        "available": true
      }
    ]

### Example: invalid value

Request:

    GET /api/books?available=maybe

Response, HTTP 400:

    {
      "message": "Query parameter 'available' must be true or false"
    }

### Why the check is strict

Only the exact values `true` and `false` are accepted. Spring's built-in Boolean conversion also accepts values such as `yes` and `1`, and treats an empty value as if the parameter were absent. The controller therefore checks the text itself, so a mistyped filter returns an error instead of an unexpected list.

## Acceptance criteria and results

All nine criteria passed. The API was tested over HTTP on a local instance.

| Criterion | Expected behavior | Result |
| --- | --- | --- |
| AC1 | `?available=true` returns 200 and only available books | PASS |
| AC2 | `?available=false` returns 200 and only checked-out books | PASS |
| AC3 | Without the parameter, all books are returned as before | PASS |
| AC4 | Either filter returns 200 and `[]` when no book matches | PASS |
| AC5 | `maybe`, `1` and `yes` return 400, and `message` names `available` | PASS |
| AC6 | An empty value returns 400, and `message` names `available` | PASS |
| AC7 | A book moves between the two filters after checkout and return | PASS |
| AC8 | Filtered books are in ascending `id` order with exactly the four existing fields | PASS |
| AC9 | The existing automated tests pass without changes to their expected results | PASS |

The Maven build passed with 18 tests and no failures; 12 of those tests are new. The existing API smoke test also passed.

## Problems found during review and validation

None. The code review was read-only and reported no findings. Validation found no failures, so no fixes were needed.

## Known limitations

- Values are case-sensitive: `TRUE` returns 400.
- Repeating the parameter, as in `?available=true&available=false`, returns 400. This was observed during validation and is not one of the acceptance criteria.
- Unrecognized query parameters are ignored, so a misspelled parameter name returns the full list rather than an error.
- Other filters, pagination and configurable sorting were out of scope.
- The demo application stores its data in memory.

## Links

- Jira issue: Not created (local demo run)
- Branch: `feature/local-1-filter-by-availability`
