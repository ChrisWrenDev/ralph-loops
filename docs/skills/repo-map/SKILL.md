# Repo Map Skill

## Purpose

Identify the real structure and boundaries of a subsystem.

## Inputs

- Target directories

## Tasks

- Identify:
  - source files
  - entry points
  - tests
  - config files
  - scripts / CLIs
  - external integrations
- Detect:
  - main modules
  - key abstractions
  - data flow boundaries

## Output

A structured summary:

- Modules
- Entry points
- Key files
- Test coverage
- Config locations
- External dependencies

## Rules

- Use exact file paths
- Do not interpret behavior yet
- Do not summarize loosely

## Refuse If

- Scope is unclear
