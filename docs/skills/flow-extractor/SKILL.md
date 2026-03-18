# Flow Extractor Skill

## Purpose

Document one real end-to-end flow.

## Examples

- HTTP request lifecycle
- background job
- event processing
- auth flow

## Output

Step-by-step flow:

1. Entry point (file + function)
2. Processing steps
3. External calls
4. Data transformations
5. Exit point

## Requirements

- Reference actual files/functions
- Include failure points
- Keep it linear and readable

## Avoid

- High-level vague descriptions

## coverage.json Responsibilities

This skill owns flow documentation nodes or flow-oriented sections.

Fields this skill may update:

- `status`
- `evidence`
- `blockers`
- `review_status`

When a flow is documented successfully:

- set `status` to `complete`
- set `review_status` to `needs_review`

When a flow cannot be fully traced:

- set `status` to `blocked`
- record the missing verification point in `blockers`
