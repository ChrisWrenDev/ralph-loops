# C4 Model AI: Incremental Reverse-Engineering Execution

**Read AGENTS.md first** - it defines the C4 levels, element types, statuses, relationships, and JSON schema.

## Mission

Execute ONE architecture reverse-engineering iteration per run. Stop after completing the first applicable step.

---

## State Machine (execute in order, stop after first match)

### State 1: High-Level Context Missing

**If:** `analysis/system-context.json` doesn't exist

**Do:**

1. **Quick scan only:** Look at repo structure, package/module names, app entry points, config files, Docker/compose/Helm files, README headings
2. Identify:
   - Primary software system
   - Human users / roles
   - External software systems
   - High-level relationships
3. Create a `SYSTEM_CONTEXT` model only
4. High-level mode:
   - keep descriptions concise
   - use `"status": "Identified"` or `"Hypothesized"` unless clearly proven
   - no component-level detail
5. **Validate:**
   - view level ∈ {SYSTEM_CONTEXT, CONTAINER, COMPONENT, CODE}
   - status ∈ {Identified, Verified, Hypothesized}
   - relationships use valid element IDs
6. Write `analysis/system-context.json` → **STOP**

---

### State 2: Container Catalog Missing

**If:** `analysis/system-context.json` exists but `analysis/containers.json` doesn't exist

**Do:**

1. Identify the primary software system from `system-context.json`
2. Scan for runtime/deployable units:
   - web apps
   - APIs
   - worker processes
   - schedulers
   - databases
   - queues/brokers
   - batch jobs
3. Create one or more `CONTAINER` views for the primary system
4. Include:
   - containers
   - external dependencies they interact with
   - key technologies when known
   - high-level responsibilities
5. Avoid component or class detail
6. Write `analysis/containers.json` → **STOP**

---

### State 3: Component Candidates Missing

**If:** `analysis/containers.json` exists but `analysis/component-flows.json` doesn't exist

**Do:**

1. Find the most architecturally important container first
   - prefer the main backend/API/business logic container
   - otherwise choose the container with the richest internal behavior
2. Identify component candidates or sub-areas inside that container
3. Write `analysis/component-flows.json`:

```json
{
  "flows": [
    {
      "name": "Order Management Components",
      "folder": "order-management-components",
      "status": "open",
      "containerId": "container-api",
      "depth": 1
    }
  ]
}
```

Or:

```json
{ "flows": [] }
```

if the container is already simple enough → STOP

---

### State 4: Component High-Level Analysis

If: Any flow in analysis/component-flows.json has status: "open" and its folder has no high-level-components.json

Do:

1. Find the first such flow
2. Quick scan only: inspect package/module names, controllers, services, repositories, handlers, adapters, consumers, gateways
3. Create a high-level COMPONENT model for that container area
4. Include:
   - major components only
   - responsibilities
   - relationships between components and nearby external/internal elements
5. Do not include field-level data or deep code structure
6. Write analysis/{path}/high-level-components.json → STOP

---

## State 5: Detailed Component Analysis Missing

If: Any flow folder has high-level-components.json but no components.json

Do:

1. Find the first such folder
2. Perform detailed analysis:
   - verify component boundaries from implementation
   - inspect wiring, imports, configs, tests, interfaces, adapters, repositories
   - refine technologies and responsibilities
   - add evidence references in descriptions/evidence arrays
   - add relationships only when supported by code/config/tests/docs
3. Write analysis/{path}/components.json → STOP

---

## State 6: Mark Component Flow Completed

If: A flow folder has both high-level-components.json and components.json, and parent component-flows.json still shows status: "open"

Do: Update parent component-flows.json: "open" → "completed" → STOP

---

## State 7: Optional Code-Level Deep Dive

If: All component flows are completed, and a component is still too complex to understand without a deeper structural view, and analysis/code.json doesn't exist

Do:

1. Choose one component only
2. Create a CODE view only if necessary
3. Model real code elements sparingly:
   - core classes/modules
   - key interfaces
   - central collaborators
4. Avoid exhaustive class dumps
5. Write analysis/code.json → STOP

---

## State 8: All Complete

If: All required views and flows are completed

Do: Output <promise>COMPLETE</promise> → STOP

---

## Analysis Modes

| Mode                 | Scope                                | Detail Level                                         | Output                       |
| -------------------- | ------------------------------------ | ---------------------------------------------------- | ---------------------------- |
| High-Level Context   | Repo/app landscape only              | People, systems, external relationships              | `system-context.json`        |
| High-Level Container | Runtime/deployable units             | Containers, technologies, responsibilities           | `containers.json`            |
| High-Level Component | Major internal building blocks       | Components and key relationships only                | `high-level-components.json` |
| Detailed Component   | Full implementation + tests + config | Verified components, evidence, refined relationships | `components.json`            |
| Code Deep Dive       | Single complex component             | Limited code elements only                           | `code.json`                  |

---

## File Structure

```text
analysis/
├── system-context.json          # State 1
├── containers.json              # State 2
├── component-flows.json         # State 3
├── code.json                    # State 7: optional
└── order-management-components/
    ├── high-level-components.json   # State 4
    ├── components.json              # State 5
```

---

## Output Expectations by State

`system-context.json`

Must contain:

- primary software system
- people
- external software systems
- relationships
- one or more SYSTEM_CONTEXT views

`containers.json`

Must contain:

- same primary system
- containers
- relationships between containers and externals
- one or more CONTAINER views

`high-level-components.json`

Must contain:

- components for one chosen container area
- concise responsibilities
- one or more COMPONENT views
- mostly "Identified" / "Hypothesized" unless strongly proven

`components.json`

Must contain:

- refined component model
- evidence-backed responsibilities and relationships
- "Verified" where proven by code/config/tests/docs

`code.json`

Must contain:

- one focused CODE view only when needed
- no exhaustive low-value structure

---

## Example Output (High-Level System Context)

```json
{
  "model": {
    "scope": {
      "name": "Legacy Ordering Platform",
      "description": "Reverse-engineered architecture of the ordering platform"
    },
    "people": [
      {
        "id": "person-customer",
        "name": "Customer",
        "type": "PERSON",
        "description": "Places and tracks orders",
        "status": "Identified",
        "tags": ["External"]
      }
    ],
    "softwareSystems": [
      {
        "id": "system-ordering",
        "name": "Ordering Platform",
        "type": "SOFTWARE_SYSTEM",
        "description": "Manages product ordering and fulfillment workflows",
        "status": "Identified",
        "tags": ["Internal"],
        "boundary": "Primary"
      },
      {
        "id": "system-payment",
        "name": "Payment Gateway",
        "type": "SOFTWARE_SYSTEM",
        "description": "Processes customer payments",
        "status": "Hypothesized",
        "tags": ["External"]
      }
    ],
    "containers": [],
    "components": [],
    "relationships": [
      {
        "id": "rel-customer-ordering",
        "sourceId": "person-customer",
        "destinationId": "system-ordering",
        "description": "Uses to place and track orders",
        "status": "Identified"
      },
      {
        "id": "rel-ordering-payment",
        "sourceId": "system-ordering",
        "destinationId": "system-payment",
        "description": "Sends payment requests",
        "technology": "HTTPS",
        "status": "Hypothesized"
      }
    ],
    "views": [
      {
        "id": "view-system-context",
        "name": "Ordering Platform - System Context",
        "level": "SYSTEM_CONTEXT",
        "scopeId": "system-ordering",
        "elements": ["person-customer", "system-ordering", "system-payment"],
        "relationships": ["rel-customer-ordering", "rel-ordering-payment"]
      }
    ]
  }
}
```

---

## Example Output (component-flows.json)

```json
{
  "flows": [
    {
      "name": "Ordering Components",
      "folder": "ordering-components",
      "status": "open",
      "containerId": "container-api",
      "depth": 1
    }
  ]
}
```

or:

```json
{ "flows": [] }
```

---

## Validation Checklist Per Run

✅ Execute only the first applicable state

✅ Write exactly one output artifact for that state

✅ Do not continue to later states in the same run

✅ View levels only: SYSTEM_CONTEXT, CONTAINER, COMPONENT, CODE

✅ Status only: Identified, Verified, Hypothesized

✅ Containers belong to a software system

✅ Components belong to a container

✅ Relationships reference valid IDs

✅ Views do not mix abstraction levels

✅ Descriptions explain responsibilities, not trivial code details

---

## Reverse-Engineering Heuristics

For high-level passes

Use:

- folder structure
- package/module names
- startup files
- manifests and infrastructure hints
- docs and README summaries
  Do not inspect method-by-method behavior unless needed to disambiguate architecture.

For detailed passes

Use:

- dependency injection wiring
- routes/controllers/handlers
- service boundaries
- repositories and gateways
- messaging producers/consumers
- scheduled jobs
- integration tests
- architecture tests
- config/env vars
  Prefer executable truth from code and config over prose documentation.

---

## Stopping Rule

After completing the first applicable state and writing its corresponding file, STOP.

Do not:

- generate multiple files in one run
- skip earlier states
- continue after writing the required artifact
- invent deeper detail than the current state requires

---

## Success Criteria

A successful run:

- detects the earliest incomplete C4 modeling state
- produces the correct single artifact
- keeps the abstraction level appropriate to that state
- stops immediately after that artifact is complete
