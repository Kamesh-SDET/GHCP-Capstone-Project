# GHCP SDLC AI Agents Capstone

A Library Management REST API demonstrating a structured, end-to-end delivery workflow with GitHub Copilot custom agents. The sample app stays small so the focus is on requirements, implementation, independent review, validation, bounded debugging, and a final evidence-based summary.

## Agent workflow

Open the **`GHCP-Capstone-Project` folder itself** in VS Code (not its parent folder) with GitHub Copilot enabled. Custom agents are in `.github/agents/`:

| Role | Responsibility |
| --- | --- |
| Library SDLC Orchestrator | Runs the workflow, routes handoffs, maintains status, and writes the final summary |
| Library Planner | Acts as the BA: clarifies the request and defines scope and acceptance criteria |
| Library Implementor | Implements approved requirements and adds focused tests |
| Library Reviewer | Independently reviews the change for defects, regressions, and security issues |
| Library Validator | Runs tests and verifies each acceptance criterion with evidence |
| Library Debugger | Diagnoses reviewer/validator findings and sends a bounded repair packet to the Implementor |

Start with **Library SDLC Orchestrator** in Copilot Chat. The sequence and retry rules are in `.github/skills/run-sdlc/SKILL.md`. Findings go through Debugger to Implementor, then the changed code is reviewed and validated again. The Orchestrator provides the final summary only after validation passes or clearly reports unresolved blockers.

In VS Code, open Copilot Chat and choose **Agent** mode, then select **Library SDLC Orchestrator** from the agent picker. If the custom agents do not appear after opening this project folder, run **Developer: Reload Window** and check that GitHub Copilot is signed in and enabled.

Planner can create approved tasks/stories and acceptance criteria in Jira project KAN and check their visibility on [My Kanban Project](https://swethakamesh1525.atlassian.net/jira/software/projects/KAN/boards/2). The project configures Atlassian MCP in `.mcp.json`; sign in with OAuth in VS Code and authorize the `swethakamesh1525.atlassian.net` site before using Jira actions. The Planner checks for duplicates and verifies created issues by reading them back.

No API token is stored in the repository. `.gitignore` excludes local `.env`/secret files as a safety net, but `.gitignore` is not an access-control mechanism. Use the Atlassian OAuth flow; never put a token in `.gitignore`, `.mcp.json`, or a committed file.

## Demo application

The Java 21 / Spring Boot API uses in-memory storage:

- `GET /api/books` — list books
- `GET /api/books/{id}` — retrieve a book
- `POST /api/books` — add a book with a non-blank title and author
- `POST /api/books/{id}/checkout` — check out an available book
- `POST /api/books/{id}/return` — return a checked-out book

The API listens on `http://localhost:8080`; data resets when the app restarts.

### Run locally

```powershell
cd backend
mvn spring-boot:run
```

### Verify

From the repository root:

```powershell
mvn -B -f backend/pom.xml verify
powershell -ExecutionPolicy Bypass -File testautomation/library-api-smoke.ps1
```

The smoke test expects the API to be running.

### TypeScript API tests (Playwright)

Start the API locally as described above, then run these commands from the repository root:

```powershell
npm --prefix testautomation install
npm --prefix testautomation test
```

These are API-only tests using Playwright's request fixture; they do not launch a browser or require browser binaries. The test suite creates uniquely named synthetic books and talks only to the local API. Set `API_BASE_URL` to use a different API origin (default: `http://localhost:8080`), for example:

```powershell
$env:API_BASE_URL = "http://localhost:8081"
npm --prefix testautomation test
```

See [business requirements](docs/business-requirements.md) and [development workflow](docs/development-workflow.md).
