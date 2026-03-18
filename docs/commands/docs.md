# Docs Command (Fractal + Coverage Driven)

## Purpose

Generate, refine, and maintain wiki-style documentation for a module using a recursive (fractal) workflow driven by `coverage.json`.

This command MUST:

- read and update `docs/_state/coverage.json`
- operate on the smallest actionable unit (node)
- use skills appropriate to the node type
- update node state after every step

## Inputs

- target module name or path
- optional explicit scope

## Source of Truth

All progress MUST be tracked in:

docs/\_state/coverage.json

Do NOT rely on memory or prior messages.

---

## Core Concept: Fractal Execution

Documentation is built as a tree of nodes:

- module
  - doc_file
    - section
      - subsection

This command MUST:

- always operate on the **deepest incomplete node**
- update that node
- propagate status upward

---

## Execution Steps

### 1. Load State

- Read `coverage.json`
- Locate node for target module
- If missing → create module node

---

### 2. Select Next Node (Critical Step)

Determine the next actionable node:

Priority order:

1. blocked nodes (try to resolve)
2. stale nodes (refresh)
3. nodes with `review_status = needs_review`
4. deepest node with `status != complete`

Rules:

- Always prefer leaf nodes over parent nodes
- Never regenerate completed nodes unless stale

---

### 3. Route by Node Type

#### MODULE node

Use: `doc-planner`

Actions:

- determine required doc files
- create child `doc_file` nodes
- populate `planned_files`

Update:

- status → in_progress

---

#### DOC_FILE node

Use: `doc-outline`

Actions:

- generate tailored outline
- create `section` child nodes
- populate `expected_sections`

Update:

- status → in_progress

---

#### SECTION node

Use: `code-to-doc`

Actions:

- generate content from code evidence
- reference source files and tests
- update evidence fields

Update:

- status → complete OR blocked
- review_status → needs_review

---

#### FLOW node (or flow-like section)

Use: `flow-extractor`

Actions:

- generate step-by-step flow
- include entry points and failure modes

Update:

- status → complete OR blocked
- review_status → needs_review

---

#### REVIEW NEEDED

Use: `doc-reviewer`

Actions:

- validate correctness, completeness, links, evidence
- identify unsupported claims

Update:

- review_status → approved OR changes_requested
- update blockers if needed

---

#### DRIFTED / STALE

Use: `doc-drift-checker`

Actions:

- detect affected docs from code changes
- mark impacted nodes as stale

Update:

- status → stale → in_progress

---

### 4. Update Node State

After each action:

Update node fields:

- status
- review_status
- updated_by_skill
- blockers
- evidence
- last_verified (if applicable)

Then propagate upward:

- parent.status = complete ONLY if all children complete
- parent.review_status = approved ONLY if all children approved

---

### 5. Write Outputs

- create/update markdown files in `/docs/**`
- update links via `crosslinker`
- ensure docs/index.md is updated if needed

---

### 6. Persist State

Write back:

docs/\_state/coverage.json

This MUST happen every iteration.

---

## Completion Criteria

The module is COMPLETE when:

- all child nodes are `status = complete`
- all nodes are `review_status = approved`
- no nodes are `blocked`
- no nodes are `stale`
- all required doc files exist

When complete, output:

<promise>DOCS\_<MODULE_NAME>\_COMPLETE</promise>

---

## Rules

- Follow AGENTS.md strictly
- Do not guess — use Open Questions or blockers
- Prefer updating over recreating
- Always operate at the smallest unit possible
- Always update coverage.json after work
- Never skip review

---

## Anti-Patterns (Do NOT do)

- Do not regenerate entire module docs blindly
- Do not skip node hierarchy
- Do not write content without updating coverage.json
- Do not mark complete without evidence
- Do not ignore blockers

---

## Mental Model

Think like a build system:

- coverage.json = dependency graph
- nodes = build targets
- skills = compilers
- Ralph loop = scheduler

Your job is to:

- pick the next target
- run the correct compiler
- update the graph
