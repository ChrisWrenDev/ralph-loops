# Documentation Rules

## Purpose

This repository maintains wiki-style documentation alongside the codebase.
All documentation must be grounded in actual code, tests, configuration, or scripts.

## Core Principles

- Do not invent behavior not supported by code, tests, or config.
- Prefer explicit file paths over vague descriptions.
- Prefer concise technical writing over narrative prose.
- If uncertain, add an "Open Questions" section instead of guessing.
- Documentation must be incrementally improvable.

## Evidence Requirements

- At least one source file must be referenced
- At least one test file must be referenced (if exists)
- Config files must be referenced when relevant

## Style Guidelines

- Use short paragraphs
- Use bullet points for structure
- Avoid marketing or vague language
- Use present tense
- Use exact names from code

## Flow Documentation

Flows must:

- Be step-by-step
- Reference real functions/files
- Include failure points where relevant

## Runbooks

Runbooks must:

- Include reproducible commands
- Include expected vs abnormal behavior
- Include debugging steps

## Cross Linking

- Every page must link to at least 2 related pages (if available)
- Update `docs/index.md` when adding new pages

## Validation Rules

- All referenced file paths must exist
- Markdown links must resolve
- No TODOs without explanation
- No claims without evidence

## Last Verified

Every page must end with:

Last verified against commit: <sha>
Date: <yyyy-mm-dd>

## When Updating Docs

- Prefer editing existing pages over duplicating
- Update "Last verified"
- Update related links if structure changes

## When Unsure

- Do not guess
- Add "Open Questions"
- Point to missing evidence

## Diagrams (Mermaid)

Use Mermaid diagrams where they improve understanding of structure, flow, or relationships.

### When to include diagrams

Include a diagram when the module has:

- multi-step flows (request lifecycle, job processing, event pipelines)
- interactions between multiple components or services
- branching logic or retry behavior
- non-trivial data movement
- external system interactions

Do NOT include diagrams when:

- the module is trivial or self-contained
- the structure is obvious from a short list
- the diagram would duplicate simple text

### Diagram Types

Use the appropriate diagram type:

- flowchart → request flows, job lifecycles, pipelines
- sequenceDiagram → service-to-service interactions
- graph TD → dependencies or relationships
- stateDiagram → state machines or lifecycle states

## State Safety Rules

- Treat `docs/_state/coverage.json` as the source of truth
- Never overwrite the whole file when only one node needs updating
- Never remove existing child nodes unless explicitly merging or deleting duplicates
- Never clear blockers without resolving or superseding them
- Never mark `review_status = approved` unless validation has been performed
- Never mark `status = complete` if required evidence is missing
