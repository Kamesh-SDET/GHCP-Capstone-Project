---
name: run-sdlc
description: Run a Library Management change through planning, implementation, review, validation, bounded debugging, and final summary.
---

# Serial Library Management delivery workflow

Keep one request in flight and delegate each phase to its named specialist.

1. **Resume:** read `state/delivery-state.md` and project instructions.
2. **Plan and Jira:** Library Planner acts as the Business Analyst. It clarifies scope, drafts stories/tasks and testable acceptance criteria, and searches project KAN and board 2 for duplicates. After approval, it creates the Jira issue(s) through the authenticated Atlassian MCP, reads them back to verify keys, URLs, and descriptions, and checks board visibility.
3. **Implement:** Library Implementor implements only approved scope, adds focused tests, and runs `mvn -B -f backend/pom.xml verify`.
4. **Review:** Library Reviewer independently reviews the diff and reports actionable findings by severity with file/line evidence.
5. **Validate:** Library Validator runs the relevant tests and verifies every acceptance criterion, reporting commands and expected/actual results.
6. **Debug and repair, only when needed:** route each reviewer or validator finding to Library Debugger. Debugger reproduces and isolates it, then sends Implementor a bounded repair packet. Implementor makes the narrow fix and adds a regression test. Reviewer reinspects code changes; Validator reruns affected checks and all relevant criteria.
7. **Retry limit:** allow at most three repair rounds per finding. If it still fails or cannot be reproduced, stop and report the evidence and blocker; do not claim success.
8. **Final summary:** Orchestrator summarizes scope, Jira keys/links, implementation, review, validation evidence, fixes, changed files, and outstanding risks. Record verified status in `state/delivery-state.md`.

## Handoff contract

Every handoff contains the request, approved acceptance criteria, relevant branch/state, exact phase, and required output. Specialists report work performed, evidence, changed files, and blockers. Findings must identify the observed behavior and expected behavior.

## Guardrails

- Run agents serially and do not skip phases.
- Debugger diagnoses and bounds repairs; only Implementor changes application code.
- Preserve unrelated user changes and do not bypass failing tests.
- Use Jira project `KAN` and board 2 only on `swethakamesh1525.atlassian.net`; do not invent issue keys or claim unverified Jira actions.
- Require user approval before creating the proposed issue breakdown unless the current request explicitly approves it.
- If Atlassian MCP is disconnected or lacks access, stop and report that blocker; never request a token in chat or store one in the repository.
- Merge and deployment remain human decisions.
