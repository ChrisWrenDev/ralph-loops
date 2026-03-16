# AGENTS.md

## Purpose

Use OpenCode to debug failing tests and incorrect behavior in this repository.

Focus on:

- reproducing failures
- forming testable hypotheses
- running small experiments
- implementing minimal fixes
- documenting progress

Avoid large refactors or unrelated changes.

---

# Debugging Workflow

1. Reproduce the failure using the test command.
2. Inspect the failing test, stack trace, and related code.
3. Create or update a hypothesis in `hypothesis.json`.
4. Run a small experiment to test the hypothesis.
5. Record the result.
6. If confirmed, implement the minimal fix.
7. Re-run tests to verify.
8. Move hypotheses to **resolved** or **disproven**.

Always keep `hypothesis.json` updated.

---

# Source of Truth: `hypothesis.json`

`hypothesis.json` tracks the debugging process.

Agents must:

- add hypotheses when investigating
- record evidence
- update observations after experiments
- track iterations
- mark hypotheses as **active**, **disproven**, or **resolved**

Never leave findings only in chat or logs.

---

# Hypothesis Rules

Good hypotheses are:

- specific
- testable
- tied to failing tests
- supported by evidence

Examples:

- missing `await` returns unresolved promise
- serializer outputs `Date` instead of ISO string
- repository returns `null` due to incorrect query

Bad hypotheses:

- "tests are broken"
- "code might be wrong somewhere"

---

# Experiments

Each experiment should:

- test one hypothesis
- change as little code as possible
- run only relevant tests first

Example experiments:

- add missing `await`
- log intermediate values
- inspect serializer output
- isolate a failing test

---

# Fixing Bugs

Prefer minimal fixes:

- async/await errors
- wrong return values
- null/undefined handling
- serialization issues
- incorrect conditions
- mock/test setup errors

Avoid:

- large refactors
- formatting-only edits
- changing unrelated files

---

# Testing Strategy

1. Run the failing test
2. Run nearby tests
3. Run the full test command

Use the command defined in `hypothesis.json`.

---

# Definition of Done

The issue is fixed when:

- root cause is identified
- minimal fix is implemented
- relevant tests pass
- `hypothesis.json` is updated
- the resolved hypothesis explains the fix

---

# Example hypothesis.json

```json
{
  "context": {
    "goal": "Fix failing tests in repository",
    "test_command": "npm test",
    "created_at": "2026-03-16T10:00:00Z",
    "last_updated": "2026-03-16T10:15:00Z"
  },
  "active_hypotheses": [],
  "disproven_hypotheses": [],
  "resolved_hypotheses": [],
  "current_focus": null,
  "iteration_log": []
}
```
