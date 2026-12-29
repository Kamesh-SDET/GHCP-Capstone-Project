<!-- Changelog entry prompt: add a concise, factual entry under [Unreleased] in CHANGELOG.md, or explain why no entry is needed. -->

## Summary
<!-- Summarize the change in 2-3 sentences. -->

## Changes Made
<!-- List the material changes. -->
-

## Test Evidence
<!-- List commands run and link to the relevant CI run. Include actual results for Maven verify, Playwright, npm audit, and the SDLC document checker as applicable. Cite the pull_request dependency-review job/log or summary for Maven/npm vulnerability coverage; if no PR workflow result exists, explicitly state "NOT RUN — pending PR workflow". Do not claim a local Maven vulnerability scan was performed. -->
-

## Known Limitations
<!-- Record unresolved risks, blocked checks, or "None known" with evidence. -->

## Reviewer Checklist
- [ ] Correctness and approved acceptance criteria reviewed
- [ ] Security, secrets handling, and input validation reviewed
- [ ] Error handling reviewed, including missing files/empty repositories where applicable
- [ ] Happy-path, not-found, and missing-required-field coverage reviewed where applicable
- [ ] Clarity and DRY reviewed
- [ ] `npm audit --prefix testautomation --audit-level=low` result recorded (or explicitly marked NOT RUN with reason)
- [ ] GitHub Actions `dependency-review` evidence for `backend/pom.xml` and `testautomation/package-lock.json` linked/referenced (or explicitly marked NOT RUN — pending PR workflow); do not claim local Maven audit coverage
