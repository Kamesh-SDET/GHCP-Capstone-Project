import assert from "node:assert/strict";
import test from "node:test";

import { validateUnreleasedChangelog } from "./check_sdlc_docs.mjs";

test("accepts a non-placeholder Markdown entry in Unreleased", () => {
  assert.deepEqual(
    validateUnreleasedChangelog(
      "# Changelog\n\n## [Unreleased]\n\n- Added book checkout support.\n",
    ),
    [],
  );
});

test("rejects a missing Unreleased section", () => {
  assert.match(
    validateUnreleasedChangelog("# Changelog\n\n## [1.0.0]\n- Released.\n")[0],
    /section is missing/,
  );
});

test("rejects an empty Unreleased section", () => {
  assert.match(
    validateUnreleasedChangelog(
      "# Changelog\n\n## [Unreleased]\n\n## [1.0.0]\n- Released.\n",
    )[0],
    /section is empty/,
  );
});

test("rejects sections containing only placeholder entries", () => {
  assert.match(
    validateUnreleasedChangelog(
      "# Changelog\n\n## [Unreleased]\n- TODO: add changelog entry\n- [ ] Describe changes here\n",
    )[0],
    /non-placeholder Markdown list entry/,
  );
});

test("rejects each reported placeholder, including case and whitespace variants", () => {
  const placeholders = [
    "N/A",
    " n / a ",
    "None",
    " nOnE ",
    "Coming soon",
    "COMING   SOON",
    "Pending",
    " pending ",
    "Changelog entry here",
    " changelog   entry   here ",
  ];

  for (const placeholder of placeholders) {
    assert.match(
      validateUnreleasedChangelog(
        `# Changelog\n\n## [Unreleased]\n- ${placeholder}\n`,
      )[0],
      /non-placeholder Markdown list entry/,
      `expected "${placeholder}" to be rejected as a placeholder`,
    );
  }
});

test("accepts a factual entry alongside a placeholder", () => {
  assert.deepEqual(
    validateUnreleasedChangelog(
      "# Changelog\n\n## [Unreleased]\n- Added book checkout support.\n- Coming soon\n",
    ),
    [],
  );
});

test("does not count an entry from the following section", () => {
  assert.match(
    validateUnreleasedChangelog(
      "# Changelog\n\n## [Unreleased]\n- TODO\n\n## [1.0.0]\n- Added book checkout support.\n",
    )[0],
    /non-placeholder Markdown list entry/,
  );
});
