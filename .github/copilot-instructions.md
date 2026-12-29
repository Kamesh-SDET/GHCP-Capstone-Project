# Project instructions

- The demo product is the Library Management API. Treat `docs/business-requirements.md` and the user-approved story as the product baseline.
- Jira planning and issue creation are scoped to project KAN and board 2 ([My Kanban Project](https://swethakamesh1525.atlassian.net/jira/software/projects/KAN/boards/2)) at `https://swethakamesh1525.atlassian.net`. Use the authenticated Atlassian MCP configured in `.mcp.json`; Planner searches for duplicates, gets approval for the issue breakdown, creates issues, reads them back, and checks board visibility.
- Keep changes focused on approved acceptance criteria. Ask before making material product assumptions.
- Use Java 21, Maven, Spring Boot, and the existing dependencies. Local development must not require external services.
- Run `mvn -B -f backend/pom.xml verify` for backend changes and report failures accurately.
- Use synthetic data only. Never add credentials, tokens, or personal information.
- Work on a feature branch, not directly on `main`. Preserve unrelated work.
- Follow `.github/skills/run-sdlc/SKILL.md`: Orchestrator → Planner → Implementor → Reviewer → Validator. Route findings through Debugger for a bounded repair handoff to Implementor, then re-review/re-validate.
- Never store or request Jira API tokens in chat or source-controlled files. The MCP connection uses Atlassian OAuth; if it is unavailable, report the setup blocker instead of falling back to credentials in files.
- Report only actions and test results supported by evidence. Do not claim a push, PR, or external tracker update unless verified.
- A human makes merge and deployment decisions.
