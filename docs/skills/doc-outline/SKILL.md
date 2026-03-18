# Doc Outline Skill

## Purpose

Generate a wiki-style documentation outline tailored to the specific module, service, package, library, feature area, or subsystem being documented.

The outline should reflect the module's actual role in the codebase rather than applying a generic template unchanged.

## Inputs

- Target module, package, service, or subsystem
- Repo map or discovered file inventory for the target
- Known entry points, tests, configs, scripts, and dependencies

## Primary Goal

Produce a documentation outline that is:

- tailored to the target
- useful for future readers
- aligned with AGENTS.md
- grounded in the real structure of the code

## Output

Return a markdown outline only.

Do not write full prose.
Do not fill sections with detailed content.
Do not invent behavior.

The output should contain:

- the page title
- selected section headings
- optional subsection headings
- short placeholder prompts under each section describing what belongs there

## Tailoring Rules

### 1) Choose sections based on module type

Infer the likely type of module from its files, names, and structure.

Examples:

#### Service / backend module

Prefer sections like:

- Overview
- Responsibilities
- Key Files
- Entry Points
- Request / Job / Event Flows
- Interfaces
- Dependencies
- Configuration
- Failure Modes
- Operational Notes
- Related Pages
- Open Questions
- Last Verified

#### UI / frontend module

Prefer sections like:

- Overview
- User-Facing Purpose
- Key Files
- Routes / Screens / Components
- State Management
- Data Fetching
- Events and Interactions
- Dependencies
- Failure Modes / Edge Cases
- Related Pages
- Open Questions
- Last Verified

#### Shared library / utility package

Prefer sections like:

- Overview
- Responsibilities
- Key Exports
- Key Files
- Consumers
- Dependencies
- Constraints / Assumptions
- Usage Examples
- Test Coverage
- Related Pages
- Open Questions
- Last Verified

#### Infrastructure / deployment module

Prefer sections like:

- Overview
- Responsibilities
- Key Files
- Resources Managed
- Environments
- Configuration
- Deployment Flow
- Dependencies
- Failure Modes
- Operational Notes
- Related Pages
- Open Questions
- Last Verified

#### Data / schema / persistence module

Prefer sections like:

- Overview
- Responsibilities
- Key Files
- Data Model
- Read / Write Paths
- Migrations / Schema Changes
- Dependencies
- Failure Modes
- Operational Notes
- Related Pages
- Open Questions
- Last Verified

### 2) Include only useful sections

Do not include sections that are not relevant.

Examples:

- Do not include "Operational Notes" for a tiny pure utility package unless there is real operational value.
- Do not include "Routes / Screens" for a backend worker.
- Do not include "Deployment Flow" for a UI component folder.

### 3) Add module-specific sections when clearly warranted

If the module strongly suggests a special concern, include a tailored section.

Examples:

- Auth-related module → "Authentication / Authorization Flow"
- Queue worker → "Job Lifecycle" or "Retry / Dead Letter Behavior"
- Event-driven subsystem → "Published Events" and "Consumed Events"
- API layer → "Endpoints" and "Request Lifecycle"
- CLI tool → "Commands" and "Flags / Inputs / Outputs"
- Plugin system → "Extension Points"
- Scheduler / cron module → "Scheduled Jobs"
- Integration module → "External Systems"
- Feature-flag-heavy module → "Feature Flags"

### 4) Keep the outline wiki-friendly

The outline should help a future engineer answer:

- what this module is for
- where to start reading
- how it works
- how it connects to other parts of the system
- how it fails
- what is still unclear

## Required Section Logic

### Always include

These sections should appear in almost every outline:

- Overview
- Key Files
- Related Pages
- Open Questions
- Last Verified

### Include when relevant

Add these only when supported by the module:

- Responsibilities
- Entry Points
- Main Flows
- Interfaces / APIs
- Dependencies
- Configuration
- Failure Modes
- Operational Notes
- Test Coverage
- Usage Examples
- Consumers
- Data Model
- Events
- Commands
- Deployment Flow

## Section Prompt Style

Under each heading, add a short instruction line in plain language.

Example:

- "Summarize what this module does and why it exists."
- "List the most important files and what role each one plays."
- "Describe the main request path through the module."

Keep prompts short and practical.

## Output Format

Use this pattern:

# <Module Name>

## Overview

Briefly state what this module does and why it exists.

## Key Files

List the most important files and what role each one plays.

## ...

## Open Questions

Record unclear behavior, missing evidence, or areas that need verification.

## Last Verified

Add commit SHA and date after documentation is completed.

## Constraints

- Do not write the final documentation
- Do not infer behavior beyond the visible code structure
- Do not include boilerplate sections that add no value
- Prefer specificity over completeness
- Keep the outline concise but structurally useful

## Heuristics

When choosing the outline:

- prefer the module's actual shape over a fixed template
- prefer sections that match how engineers will navigate the code
- prefer one strong flow section over several weak generic sections
- prefer omission over irrelevant headings

## Completion Standard

A good result:

- looks clearly tailored to the target module
- would guide the next writing step effectively
- avoids generic filler headings
- matches the real concerns of the module

## coverage.json Responsibilities

This skill owns outline-level structure for a `doc_file` node.

Before acting:

- Read the target `doc_file` node
- Inspect file type, module type, and existing sections
- Reuse existing section nodes when possible

When updating:

- Create section child nodes for each selected heading
- Populate `expected_sections`
- Avoid duplicating sections already represented in the graph

Fields this skill may update:

- `children`
- `expected_sections`
- `status`

New section nodes should include:

- `type: "section"`
- `title`
- `status: "planned"`
- `review_status: "not_started"`
