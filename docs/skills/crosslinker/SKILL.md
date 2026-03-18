# Crosslinker Skill

## Purpose

Ensure docs are connected and navigable.

## Tasks

- Add "Related Pages"
- Update docs/index.md
- Link dependent modules
- Ensure bidirectional linking where relevant

## Rules

- Use relative markdown links
- Do not create broken links

## coverage.json Responsibilities

This skill may update relationship metadata between doc nodes.

Fields this skill may update:

- `related_nodes`
- `linked_from`
- `linked_to`

Do not modify generation or review state unless link failures create blockers.
