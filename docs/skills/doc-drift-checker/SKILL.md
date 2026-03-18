# Doc Drift Checker Skill

## Purpose

Detect outdated documentation.

## Inputs

- Changed files (git diff)
- Existing docs

## Tasks

- Map changed code to docs
- Identify affected pages
- Suggest updates

## Output

- Files needing updates
- What sections are impacted

## Rules

- Be precise
- Do not rewrite full docs

## coverage.json Responsibilities

This skill owns freshness and drift state.

Before acting:

- Read the target node's source paths and last verified metadata
- Compare relevant changed files to node coverage

When updating:

- Mark affected nodes as `stale` or `drifted`
- Do not rewrite content directly
- Leave the node ready for regeneration by another skill

Fields this skill may update:

- `status`
- `drift_status`
- `blockers`
- `last_checked_for_drift`
