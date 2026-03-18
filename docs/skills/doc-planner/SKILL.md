# Doc Planner Skill

## Purpose

Determine how many documentation files are needed for a module and define their structure.

## Inputs

- Module scope
- Repo map output

## Goal

Break documentation into logical, maintainable wiki pages.

## Output

Return a plan of files:

- file path
- purpose
- what it should contain

## Rules

### Always create at least:

- 1 module page

### Create additional files when needed:

#### Create a runbook if:

- module has operational/debug complexity

#### Create a flow doc if:

- module has a complex lifecycle or pipeline

#### Create an integration doc if:

- module talks to external systems

#### Create a separate API doc if:

- module exposes many endpoints or interfaces

### Output format

docs/modules/<name>.md

- purpose: overview of module
- includes: responsibilities, key files, dependencies

docs/runbooks/<name>.md

- purpose: debugging + operations
- includes: failure modes, commands, logs

docs/flows/<name>-flow.md

- purpose: explain main system flow
- includes: step-by-step lifecycle

## Constraints

- Do not generate outlines yet
- Do not write content
- Only plan structure

## coverage.json Responsibilities

This skill owns planning-level state.

Before acting:

- Read the target module node
- If missing, create it
- Inspect existing children before adding new ones

When updating:

- Create child nodes only when justified by module complexity
- Add planned output file paths
- Set new child nodes to `planned`
- Set module status to `in_progress` unless already `complete`

Fields this skill may update:

- `children`
- `planned_files`
- `status`
- `type`
- `label`
- `source_paths`
- `expected_outputs`
