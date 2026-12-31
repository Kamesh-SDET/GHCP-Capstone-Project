# Library Management API

Java 21 / Spring Boot demo API used to exercise an agentic SDLC workflow. Storage is in memory.

- Product baseline: `docs/business-requirements.md` plus the approved Jira story.
- Verify backend changes: `mvn -B -f backend/pom.xml verify`
- Smoke test (starts and stops the API if it is not already running): `powershell -ExecutionPolicy Bypass -File testautomation/library-api-smoke.ps1`
- Deliver a requirement end to end with `/run-sdlc <requirement or Jira key>`. Its settings are in `.claude/sdlc-config.json`; private targets go in the uncommitted `.claude/sdlc-config.local.json`.
- `.github/agents/` and `.github/skills/` are the GitHub Copilot version of the workflow. Claude Code uses `.claude/`.

## Rules

- Work on a feature branch, never directly on `main`. Preserve unrelated changes.
- Stage files by explicit path, never `git add -A` or `git commit -a`. Never stage `.mcp.json` while it contains literal credentials.
- Never print, request or store API tokens. Use synthetic data only.
- Never skip the pre-commit checks in `scripts/hooks/review-before-commit.ps1` with `--no-verify` unless the user explicitly asks.
- Report an external action or test result only when there is evidence for it.
- Merging and deploying are human decisions.
