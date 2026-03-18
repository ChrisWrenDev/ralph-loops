# Code to Doc Skill

## Purpose

Convert code evidence into structured documentation.

## Inputs

- Source files
- Tests
- Config

## Tasks

- Explain responsibilities
- Describe how components interact
- Identify APIs and interfaces
- Extract dependencies

## Rules

- Every claim must map to code/test/config
- Use file paths explicitly
- Be concise and technical
- Do not speculate

## Must Include

- At least one referenced source file
- At least one referenced test (if exists)

## Avoid

- Restating code line-by-line
- Generic descriptions

## If Uncertain

- Add to Open Questions

## Diagram Rule

If the section describes:

- a multi-step flow
- interactions between components
- non-trivial control paths

Then include a Mermaid diagram.

Otherwise:

- do not include a diagram

## coverage.json Responsibilities

This skill owns content-generation state for `section` nodes.

Before acting:

- Read the target section node
- Inspect existing evidence, blockers, and review status
- Use the node title and parent file context to determine what content to write

When updating:

- Record evidence used
- Mark the section `complete` only if content is written and grounded
- Mark the section `blocked` if required evidence is missing or unclear
- Set `review_status` to `needs_review` after successful generation

Fields this skill may update:

- `status`
- `evidence`
- `blockers`
- `review_status`
- `last_updated`

Evidence should include, when available:

- `source_files`
- `test_files`
- `config_files`
- `verified`
