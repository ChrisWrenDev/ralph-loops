# Doc Reviewer Skill

## Purpose

Validate documentation quality and correctness.

## Checks

### Accuracy

- Are claims backed by code/tests/config?

### Completeness

- All required sections present?

### References

- File paths valid?
- Links valid?

### Clarity

- No vague language?
- No jargon without explanation?

### Coverage

- Missing flows?
- Missing failure modes?

### Diagram Checks

- Is a diagram present where a flow exists?
- Does the diagram match the described steps?
- Are node labels meaningful and specific?
- Does it reflect real code structure?

Flag issues if:

- diagram contradicts text
- diagram is overly abstract
- diagram adds no value

## Output

- List of issues
- Suggested fixes

## Rules

- Be critical
- Do not rewrite whole doc unless necessary

## coverage.json Responsibilities

This skill owns review state.

Before acting:

- Read the target node and its relevant children
- Inspect status, evidence, expected sections, and linked outputs

When updating:

- Set `review_status` to `approved` when requirements are met
- Set `review_status` to `changes_requested` when issues remain
- Add blockers for factual or structural issues
- Do not mark content complete if evidence is insufficient

Fields this skill may update:

- `review_status`
- `blockers`
- `review_findings`
- `last_reviewed`
