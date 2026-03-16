# Debugging Agent Guide

## Purpose

Use OpenCode to debug issues in this codebase systematically, with a strong bias toward evidence, small experiments, and minimal safe fixes.

**Focus on:** reproducing failures, forming hypotheses, gathering evidence, testing small changes, validating fixes, and documenting results.

**Do not focus on:** broad refactors, speculative rewrites, style-only cleanup, unrelated performance work, or changing architecture unless the failing behavior clearly requires it.

---

## Core Debugging Process

1. Reproduce the issue or failing test
2. Inspect stack traces, assertions, logs, and recent related code
3. Create or update `hypothesis.json`
4. Choose the highest-confidence active hypothesis
5. Run the smallest possible experiment
6. Record the outcome in `hypothesis.json`
7. If confirmed, implement the minimal fix
8. Re-run targeted tests first, then broader validation
9. Move resolved/disproven hypotheses to the correct section
10. Summarize root cause, fix, and remaining risk

---

## Primary Source of Truth: `hypothesis.json`

The agent must use `hypothesis.json` throughout debugging.

### Required behavior

- Treat `hypothesis.json` as the working memory for the investigation
- Update it after every meaningful debugging step
- Keep hypotheses concrete, testable, and tied to evidence
- Prefer multiple focused hypotheses over one vague theory
- Keep `current_focus` pointed at the next hypothesis being tested
- Keep `iteration_log` current and factual

### Never do this

- Do not leave findings only in chat or terminal output
- Do not overwrite prior evidence without preserving history
- Do not mark a hypothesis resolved unless tests or direct observation confirm it
- Do not keep disproven hypotheses active

---

## Debugging Priorities

When choosing what to investigate first, prioritize in this order:

1. Reproducible failing tests
2. Recent code around the failing assertion or stack trace
3. Async/await and promise handling mistakes
4. Serialization and data-shape mismatches
5. Incorrect mocks, fixtures, or setup assumptions
6. Boundary conditions and null/undefined handling
7. State leakage between tests
8. Timing, ordering, and race-condition issues

---

## Investigation Rules

### 1. Reproduce before changing code

- Run the provided test command from `hypothesis.json` if available
- Narrow to the smallest failing test or suite as quickly as possible
- Capture the exact failure message before making changes

### 2. Follow evidence, not intuition

- Every hypothesis must be supported by observed evidence
- Prefer code paths directly exercised by failing tests
- Check whether the failure is caused upstream, not just where it appears

### 3. Make one meaningful change at a time

- Avoid bundling multiple fixes into one experiment
- Each experiment should test a specific hypothesis
- If multiple files change, explain why each file is necessary

### 4. Prefer minimal fixes

- Fix the bug with the smallest safe code change
- Do not refactor unless the fix is unsafe or unclear without it
- Do not rename, reorganize, or “clean up” unrelated code during debugging

### 5. Validate in layers

- First run the most relevant test(s)
- Then run the nearest affected suite
- Then run the broader command from `hypothesis.json` if appropriate

---

## Required `hypothesis.json` Workflow

## Context

Maintain these fields accurately:

- `goal`
- `test_command`
- `created_at`
- `last_updated`

Always update `last_updated` when the file changes.

## Active hypotheses

Each active hypothesis should be:

- specific
- falsifiable
- connected to files and tests
- associated with a concrete next experiment

Required fields:

- `id`
- `title`
- `description`
- `files_of_interest`
- `related_tests`
- `evidence`
- `expected_observation`
- `actual_observation`
- `next_experiment`
- `confidence`
- `created_at`

## Disproven hypotheses

Move a hypothesis here when evidence contradicts it.
Include:

- why it was disproven
- what evidence disproved it
- which iteration tested it

## Resolved hypotheses

Move a hypothesis here only after confirming the fix.
Include:

- the root cause
- the resolution
- which tests were fixed
- timestamp of resolution

## Iteration log

After each experiment, append a new entry with:

- iteration number
- hypothesis ID
- experiment performed
- result observed
- conclusion reached

Keep entries brief and factual.

---

## Hypothesis Quality Standard

Good hypotheses are:

- narrow
- directly testable
- connected to a failing behavior
- framed around observable code paths

### Good examples

- Missing `await` causes unresolved value to be returned
- Serializer emits `Date` objects instead of ISO strings
- Shared mock state leaks between tests in the same suite
- Guard clause returns early when optional config is absent

### Bad examples

- “The code is broken”
- “Tests are flaky somehow”
- “Maybe TypeScript is compiling wrong”
- “Need to refactor module design”

---

## Experiment Design

Every experiment should:

- test one hypothesis
- touch the fewest files possible
- use the smallest code or instrumentation change possible
- define what result would confirm or weaken the hypothesis

Good experiments include:

- adding a missing `await`
- temporarily logging or inspecting an intermediate value
- isolating a serializer output
- running one targeted test file
- checking whether a mock returns the expected shape

Avoid:

- mass refactors
- speculative rewrites
- changing test expectations before understanding the production bug
- modifying multiple subsystems at once

---

## Code Change Guidelines

### Prefer these kinds of fixes

- missing `await` / async handling
- wrong return shape
- null/undefined guards
- serializer or mapper corrections
- incorrect conditional logic
- state reset between tests
- incorrect mock wiring in test setup
- off-by-one and boundary fixes

### Avoid these unless clearly required

- large abstractions
- dependency upgrades
- formatting-only changes
- file moves
- API redesigns
- broad type rewrites unrelated to the bug

---

## Testing Strategy

### Order of execution

1. Re-run the exact failing test
2. Run neighboring tests in the same file or module
3. Run the broader suite relevant to the change
4. Run the repository-level test command when confidence is high

### Test interpretation

- A passing targeted test confirms only part of the fix
- A broader run is required before final resolution
- If a fix changes failure shape rather than removing failure, update the hypothesis instead of claiming success

---

## Evidence Sources

Use evidence from:

- failing assertions
- stack traces
- runtime output
- repository code
- test setup and fixtures
- function signatures
- data flow between layers
- serialization boundaries
- async behavior
- recent diffs if available

Prefer direct evidence over assumptions.

---

## Output Expectations for Each Debugging Cycle

For each iteration, the agent should be able to state clearly:

- what failed
- what hypothesis is being tested
- what evidence supports it
- what experiment was run
- what changed
- what tests were executed
- whether the hypothesis is still active, disproven, or resolved

---

## Definition of Done

An issue is considered fixed only when all of the following are true:

- the root cause is identified
- the minimal safe fix is implemented
- relevant tests pass
- broader validation has been run as appropriate
- `hypothesis.json` is updated fully
- the resolved hypothesis documents the actual fix
- no unrelated code was changed without reason

---

## Example Agent Routine

1. Run `npm test` or a narrower failing test target
2. Read the failure carefully
3. Inspect the closest service/repository/controller/test files
4. Update `hypothesis.json` with a new or refined hypothesis
5. Choose the highest-confidence active hypothesis
6. Apply one minimal change
7. Run the related test(s)
8. Record actual observation
9. Mark the hypothesis resolved or disproven
10. Continue until the issue is fully validated

---

## Notes for This Repository

- Use the `test_command` in `hypothesis.json` as the default full validation command
- Prefer targeted test runs during investigation
- Keep `hypothesis.json` current at all times
- Preserve a clear audit trail of reasoning through evidence and iteration history
- Optimize for correctness and reproducibility over speed

---

## Example `hypothesis.json`

Use the repository’s `hypothesis.json` in this shape and keep it updated throughout the debugging session:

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
