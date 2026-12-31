# Development workflow

## Local GHCP workflow

Start **Library SDLC Orchestrator** in Copilot Chat and provide a request or story. It delegates serially through Planner (BA), Implementor, Reviewer, and Validator. Findings go to Debugger for diagnosis and a bounded fix handoff to Implementor; changed code is reviewed and validated again. The Orchestrator then writes the final summary and updates the local ledger. See `.github/skills/run-sdlc/SKILL.md` for the retry limit and handoff contract.

Planner can create approved stories/tasks with acceptance criteria in Jira project KAN and check their visibility on [My Kanban Project](https://swethakamesh1525.atlassian.net/jira/software/projects/KAN/boards/2). Before using the Planner, connect the Atlassian MCP server from `.mcp.json` and complete OAuth sign-in for `swethakamesh1525.atlassian.net`. The Planner checks for duplicates, asks for approval of the proposed issue breakdown, creates the approved work items, and reads each one back to verify it.

This project does not store an API token. `.gitignore` excludes local secret files only as a safeguard; it does not secure secrets. If OAuth or Jira permissions are unavailable, the agents must report the blocker rather than request or store a token.

## Implementation and validation

1. Create a feature branch and preserve unrelated changes.
2. Planner defines approved acceptance criteria.
3. Implementor implements one scoped change and adds focused tests.
4. Reviewer inspects the diff; Validator runs the checks and verifies each criterion.
5. If findings exist, Debugger reproduces and bounds each repair for Implementor. Repeat review and validation after code changes.
6. Run `mvn -B -f backend/pom.xml verify`; then run `testautomation/library-api-smoke.ps1`, which starts the API if it is not already running.
7. Record evidence in the final report and local `state/delivery-state.md`.
8. A human approves and merges any pull request.

## Continuous integration

The `CI` GitHub Actions workflow runs Maven verification for pushes and pull requests. Branch protection and required human review must be configured in repository settings; a workflow file cannot enforce those settings.
