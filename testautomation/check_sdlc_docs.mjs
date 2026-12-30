import { readFileSync, statSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";

// Structural/content-marker checks only; semantic accuracy still requires review.
const root = resolve(import.meta.dirname, "..");
const requiredDocuments = new Map([
  [
    "requirements.md",
    [
      "## Purpose and source",
      "As a library API client, I want checkout and return requests to enforce valid book state transitions and report unknown books consistently, so that book availability remains accurate.",
      "## Assumptions",
      "The catalog is in-memory only",
      "No authentication, persistence, fines, or due dates are assumed.",
      "The existing API behavior and tests are the baseline for this scope.",
      "No borrower identity, reservations, lending periods, or external integrations are assumed.",
      "## Scope",
      "## Acceptance criteria",
      "## Traceability",
      "KAN-5",
    ],
  ],
  [
    "architecture.md",
    [
      "## Current implementation",
      "## Components",
      "## Request/data flow",
      "```mermaid",
      "flowchart LR",
      "sequenceDiagram",
    ],
  ],
  [
    "design-review.md",
    [
      "## Status",
      "## Review scope",
      "## Findings and resolutions",
    ],
  ],
  [
    "impl-plan.md",
    [
      "## Prioritized tasks",
      "## Dependencies",
      "## Blockers and open questions",
      "Status / evidence",
    ],
  ],
  [
    ".github/PULL_REQUEST_TEMPLATE.md",
    [
      "## Summary",
      "## Changes Made",
      "## Test Evidence",
      "## Known Limitations",
      "## Reviewer Checklist",
      "Changelog entry prompt",
    ],
  ],
  ["CHANGELOG.md", []],
  [
    ".github/agents/orchestrator.agent.md",
    [
      "PR finalization (only after validation passes)",
      "prepare a merge-ready PR title and body using verified repository changes",
      "every required section from `.github/PULL_REQUEST_TEMPLATE.md`",
      "the corresponding factual changelog entry is present under `CHANGELOG.md`'s `[Unreleased]` section",
      "use it only if it exposes a supported write capability",
      "verify its URL and actual CI/check status before claiming PR-finalization success",
      "provide the verified, ready-to-paste title and body and clearly state the blocker",
      "Do not request or expose credentials, fabricate a PR or URL, or merge.",
    ],
  ],
]);

const unreleasedHeading = /^##[ \t]+\[Unreleased\][ \t]*$/;
const nextSectionHeading = /^##(?:[ \t]+|$)/;
const markdownListEntry = /^[ \t]{0,3}(?:[-*+]|[0-9]+[.)])[ \t]+(\S.*)$/;

function isPlaceholderEntry(entry) {
  const text = entry
    .replace(/<!--[\s\S]*?-->/g, "")
    .trim()
    .replace(/^\[[ xX]\][ \t]*/, "")
    .replace(/^[`*_~[\]()]+|[`*_~[\]()]+$/g, "")
    .trim();

  if (!text) {
    return true;
  }

  return /^(?:todo|tbd|fixme|placeholder)(?:\b.*)?$|^(?:add|write|insert|describe|document)\s+(?:a\s+)?(?:changelog\s+)?(?:entry|changes?)(?:\b.*)?$|^(?:your\s+)?(?:changelog\s+)?entry\s+(?:goes|belongs)\s+here$|^no changes(?: yet| to report)?[.!]?$|^(?:n\s*\/\s*a|none|coming\s+soon|pending|changelog\s+entry\s+here)[.!]?$/i.test(
    text,
  );
}

export function validateUnreleasedChangelog(content) {
  const lines = content.split(/\r?\n/);
  const headingIndex = lines.findIndex((line) => unreleasedHeading.test(line));

  if (headingIndex === -1) {
    return ["CHANGELOG.md: required ## [Unreleased] section is missing"];
  }

  let sectionEnd = headingIndex + 1;
  while (
    sectionEnd < lines.length &&
    !nextSectionHeading.test(lines[sectionEnd])
  ) {
    sectionEnd += 1;
  }

  const sectionLines = lines.slice(headingIndex + 1, sectionEnd);
  if (sectionLines.every((line) => !line.trim())) {
    return ["CHANGELOG.md: ## [Unreleased] section is empty"];
  }

  const hasActualEntry = sectionLines.some((line) => {
    const match = markdownListEntry.exec(line);
    return match !== null && !isPlaceholderEntry(match[1]);
  });

  if (!hasActualEntry) {
    return [
      "CHANGELOG.md: ## [Unreleased] must contain at least one non-placeholder Markdown list entry",
    ];
  }

  return [];
}

function runDocumentChecks() {
  const errors = [];
  for (const [filename, markers] of requiredDocuments) {
    const path = resolve(root, filename);
    try {
      if (!statSync(path).isFile()) {
        errors.push(`${filename}: required document is not a file`);
        continue;
      }
      const content = readFileSync(path, "utf8");
      if (!content.trim()) {
        errors.push(`${filename}: document is empty`);
        continue;
      }
      if (filename === "CHANGELOG.md") {
        errors.push(...validateUnreleasedChangelog(content));
      }
      for (const marker of markers) {
        if (!content.includes(marker)) {
          errors.push(
            `${filename}: required structure/content marker missing: ${marker}`,
          );
        }
      }
    } catch (error) {
      if (error.code === "ENOENT") {
        errors.push(`${filename}: required document is missing`);
      } else {
        throw error;
      }
    }
  }

  if (errors.length > 0) {
    console.error("SDLC document structure check failed:");
    for (const error of errors) {
      console.error(`- ${error}`);
    }
    process.exitCode = 1;
  } else {
    console.log(
      `SDLC document structure check passed for ${[...requiredDocuments.keys()].join(", ")}. This check does not establish semantic accuracy.`,
    );
  }
}

if (
  process.argv[1] &&
  resolve(process.argv[1]) === fileURLToPath(import.meta.url)
) {
  runDocumentChecks();
}
