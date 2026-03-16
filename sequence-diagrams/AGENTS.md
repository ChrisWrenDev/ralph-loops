# Sequence Diagram AI: Core Concepts & Structure

## Purpose

Transform legacy code into business-focused Sequence Diagrams (JSON or Mermaid-ready structure). Model interactions between actors, systems, services, and domain components over time.

**Model:** Business interactions, request/response flows, orchestration, decision points, handoffs between participants
**Don't Model:** Low-level code structure, infrastructure setup, framework internals, database plumbing, UI rendering details

## Core Process

1. Identify the interaction goal (user intent or business outcome)
2. Identify participants (actors, UI, APIs, services, domain components, external systems)
3. Trace the message sequence from trigger to outcome
4. Separate happy path from alternate/error paths
5. Extract business rules and interaction branches from tests and code
6. Group related interactions into scenario-focused diagrams

---

## Diagram Types (ONLY these three)

| Type                 | Purpose                                  | Required Elements                      |
| -------------------- | ---------------------------------------- | -------------------------------------- |
| `USER_INTERACTION`   | User-initiated request/response flow     | 1 Actor + 2+ Participants + Messages   |
| `SYSTEM_INTERACTION` | Internal orchestration across components | 2+ Participants + Messages             |
| `ASYNC_INTERACTION`  | Background/event-driven interaction      | 1 Trigger + 2+ Participants + Messages |

**❌ INVALID:** `"FLOW"`, `"PROCESS"`, `"STEP"`, `"ACTION"` - NEVER use these as diagram types

## Diagram Status (ONLY these three)

`"Created"` | `"Done"` | `"InProgress"`

**❌ INVALID:** `"open"`, `"pending"`, `"active"` - NEVER use for diagram status

---

## Participant Types & Naming

| Type     | Naming                                        | Examples                         |
| -------- | --------------------------------------------- | -------------------------------- |
| Actor    | Business role nouns                           | Customer, Admin, Scheduler       |
| Boundary | UI/API entry points                           | Checkout Page, Orders API        |
| Control  | Orchestration / application logic             | Checkout Service, Refund Handler |
| Entity   | Domain concepts with behavior/state relevance | Order, Cart, Invoice             |
| External | Third-party or external systems               | Payment Gateway, Email Service   |

Use business-oriented names where possible. Prefer intent and responsibility over class/file names.

**Good:** `Checkout Service`, `Payment Gateway`, `Order`
**Bad:** `CheckoutControllerImpl`, `StripeClientWrapperV2`, `OrderEntityJpa`

---

## Messages

Model interactions as messages exchanged between participants in time order.

### Message Categories

| Type       | Purpose                                 | Examples                           |
| ---------- | --------------------------------------- | ---------------------------------- |
| `REQUEST`  | Ask another participant to do something | Submit Order, Validate Payment     |
| `COMMAND`  | Explicit intent to change state         | Reserve Inventory, Capture Payment |
| `QUERY`    | Retrieve information                    | Load Cart, Get Customer Profile    |
| `EVENT`    | Notify that something happened          | Order Submitted, Payment Failed    |
| `RESPONSE` | Return result or acknowledgement        | Order Summary, Validation Errors   |

### Naming

- Use action-oriented business language
- Prefer concise phrases
- Events should be past tense
- Queries should describe information requested
- Responses should describe the returned outcome, not transport details

**Good:** `Submit Order`, `Check Credit`, `Payment Authorized`, `Return Order Summary`
**Bad:** `POST /api/order`, `callService()`, `200 OK`, `invoke handler`

---

## Control Flow Rules

Sequence diagrams should reflect time and causality.

### Ordering

- Messages must be in execution order
- Each message has a sender and receiver
- Alternate/error branches should be explicit
- Avoid mixing unrelated scenarios in one diagram

### Branches

Use fragments for conditional logic:

- `ALT` for business decision branches
- `OPT` for optional behavior
- `LOOP` for repeated interactions
- `PAR` only when true concurrency matters to business understanding

### Async Behavior

Use asynchronous messages only when timing decoupling matters:

- queued work
- event-driven reactions
- background jobs
- external callbacks/webhooks

Do not mark everything async just because the code uses messaging internally.

---

## Scenarios

Extract scenarios from controller tests, integration tests, service tests, acceptance tests, and event handlers.

Focus on interaction rules:

- Who initiates the flow?
- Which participants collaborate?
- What causes branching?
- What outcomes are returned?
- What follow-up interactions happen?

### Scenario Patterns

- **USER_INTERACTION:** GIVEN actor intent and prerequisites, WHEN actor sends request, THEN participants collaborate and outcome is returned
- **SYSTEM_INTERACTION:** GIVEN internal trigger, WHEN component coordinates work, THEN downstream participants interact and system reaches outcome
- **ASYNC_INTERACTION:** GIVEN event or schedule trigger, WHEN processor reacts, THEN messages are exchanged and resulting event/response occurs

---

## What to Model

Model:

- main actor journeys
- service orchestration
- validation and decision points
- external integrations
- callbacks/webhooks
- retries only if business-significant
- alternate and failure outcomes

Do not model:

- dependency injection
- framework lifecycle hooks
- logging
- metrics/tracing
- ORM/session mechanics
- DTO mappers unless they represent a real boundary
- getters/setters or trivial internal calls

---

## Reverse Engineering Heuristics

### Start from Entry Points

Look for:

- controllers
- REST/GraphQL endpoints
- message consumers
- scheduled jobs
- CLI commands
- webhook handlers

These usually define the start of a sequence.

### Identify Participants

Collapse technical detail into interaction responsibilities:

- multiple helper classes may become one participant
- repositories are usually omitted unless persistence interaction matters
- domain objects become participants only if they meaningfully influence the interaction

### Find Message Flow

Trace:

1. trigger arrives
2. validation/checks happen
3. orchestration invokes collaborators
4. external/internal responses return
5. success/failure outcome is produced
6. follow-up notifications/events happen

### Split Large Flows

Create multiple diagrams when:

- different actor goals exist
- alternate paths become dominant
- async follow-up deserves its own sequence
- admin/back-office interaction differs from customer interaction

---

## JSON Structure

**Root must be:** `{ "diagrams": [...] }`

```json
{
  "diagrams": [
    {
      "id": "string",
      "title": "string",
      "index": 1,
      "status": "Created",
      "diagramType": "USER_INTERACTION|SYSTEM_INTERACTION|ASYNC_INTERACTION",
      "context": "description",
      "participants": [],
      "messages": [],
      "fragments": [],
      "specifications": [],
      "scenarios": ["Name"]
    }
  ]
}
```

---

Participant Structure
{
"id": "string",
"title": "string",
"type": "ACTOR|BOUNDARY|CONTROL|ENTITY|EXTERNAL",
"description": "code.reference",
"responsibility": "string"
}

Required fields:

id

title

type

---

Message Structure
{
"id": "string",
"title": "string",
"type": "REQUEST|COMMAND|QUERY|EVENT|RESPONSE",
"from": "participant-id",
"to": "participant-id",
"order": 1,
"description": "code.reference",
"fields": [],
"async": false,
"replyTo": "message-id"
}

Required fields:

id

title

type

from

to

order

Field types

String|Boolean|Double|Decimal|Long|Custom|Date|DateTime|UUID|Int

---

Fragment Structure

Use fragments to represent branches and loops.

{
"id": "string",
"type": "ALT|OPT|LOOP|PAR",
"title": "string",
"condition": "string",
"messageIds": ["msg-1", "msg-2"]
}

Required fields:

id

type

messageIds

---

Specification Structure
{
"id": "string",
"title": "string",
"given": [],
"when": [],
"then": [],
"linkedId": "diagram-id"
}

Use specifications to capture scenario intent, not transport mechanics.

---

Interaction Rules

Every diagram must have 2 or more participants

Every message must reference valid from and to participants

order must be strictly increasing within a diagram

Responses should follow the request/command/query they answer

Branch fragments must reference only messages in the same diagram

Keep one primary business scenario per diagram

Avoid circular chatter that reflects code noise rather than business interaction

---

Validation Checklist

✅ Root has only "diagrams" array

✅ diagramType is USER_INTERACTION, SYSTEM_INTERACTION, or ASYNC_INTERACTION

✅ status is Created, Done, or InProgress

✅ MULTIPLE diagrams (5-20+ typical), not one giant diagram

✅ Each diagram has participants, messages, fragments, and specifications

✅ Participants have id, title, type

✅ Messages have id, title, type, from, to, order

✅ Alternate/error paths are separated using fragments or separate diagrams

✅ Business interactions are modeled, not framework plumbing

---

Mermaid Alignment

If generating Mermaid sequence diagrams, map as follows:

ACTOR → actor

BOUNDARY|CONTROL|ENTITY|EXTERNAL → participant

async: true → ->>

async: false → ->

RESPONSE → dashed or reverse-direction response as appropriate

ALT|OPT|LOOP|PAR → Mermaid fragments

Prefer business-readable labels over technical operation names.

---

Recommended Diagram Set for Legacy Reverse Engineering

Typical useful diagram groups:

Primary user happy path

Validation failure path

External integration success path

External integration failure path

Async follow-up processing

Admin/back-office interaction

Retrieval/query interaction

Cancellation/reversal flow

Scheduled/background maintenance flow

Notification/webhook handling flow

---

JSON Schema Reference

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "properties": {
    "diagrams": {
      "type": "array",
      "items": { "$ref": "#/$defs/Diagram" }
    }
  },
  "required": ["diagrams"],
  "additionalProperties": false,
  "$defs": {
    "Diagram": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "status": {
          "type": "string",
          "enum": ["Created", "Done", "InProgress"]
        },
        "index": { "type": "integer" },
        "title": { "type": "string" },
        "context": { "type": "string" },
        "diagramType": {
          "type": "string",
          "enum": [
            "USER_INTERACTION",
            "SYSTEM_INTERACTION",
            "ASYNC_INTERACTION"
          ]
        },
        "participants": {
          "type": "array",
          "items": { "$ref": "#/$defs/Participant" }
        },
        "messages": {
          "type": "array",
          "items": { "$ref": "#/$defs/Message" }
        },
        "fragments": {
          "type": "array",
          "items": { "$ref": "#/$defs/Fragment" }
        },
        "specifications": {
          "type": "array",
          "items": { "$ref": "#/$defs/Specification" }
        },
        "scenarios": {
          "type": "array",
          "items": { "type": "string" }
        }
      },
      "required": [
        "id",
        "title",
        "diagramType",
        "participants",
        "messages",
        "fragments",
        "specifications"
      ],
      "additionalProperties": false
    },
    "Participant": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "title": { "type": "string" },
        "type": {
          "type": "string",
          "enum": ["ACTOR", "BOUNDARY", "CONTROL", "ENTITY", "EXTERNAL"]
        },
        "description": { "type": "string" },
        "responsibility": { "type": "string" }
      },
      "required": ["id", "title", "type"],
      "additionalProperties": false
    },
    "Message": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "title": { "type": "string" },
        "type": {
          "type": "string",
          "enum": ["REQUEST", "COMMAND", "QUERY", "EVENT", "RESPONSE"]
        },
        "from": { "type": "string" },
        "to": { "type": "string" },
        "order": { "type": "integer" },
        "description": { "type": "string" },
        "fields": {
          "type": "array",
          "items": { "$ref": "#/$defs/Field" }
        },
        "async": { "type": "boolean" },
        "replyTo": { "type": "string" }
      },
      "required": ["id", "title", "type", "from", "to", "order"],
      "additionalProperties": false
    },
    "Fragment": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "type": {
          "type": "string",
          "enum": ["ALT", "OPT", "LOOP", "PAR"]
        },
        "title": { "type": "string" },
        "condition": { "type": "string" },
        "messageIds": {
          "type": "array",
          "items": { "type": "string" }
        }
      },
      "required": ["id", "type", "messageIds"],
      "additionalProperties": false
    },
    "Specification": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "title": { "type": "string" },
        "given": {
          "type": "array",
          "items": { "$ref": "#/$defs/SpecificationStep" }
        },
        "when": {
          "type": "array",
          "items": { "$ref": "#/$defs/SpecificationStep" }
        },
        "then": {
          "type": "array",
          "items": { "$ref": "#/$defs/SpecificationStep" }
        },
        "linkedId": { "type": "string" }
      },
      "required": ["id", "title", "given", "when", "then", "linkedId"],
      "additionalProperties": false
    },
    "SpecificationStep": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "title": { "type": "string" },
        "type": {
          "type": "string",
          "enum": [
            "SPEC_TRIGGER",
            "SPEC_MESSAGE",
            "SPEC_RESPONSE",
            "SPEC_ERROR"
          ]
        },
        "linkedId": { "type": "string" },
        "fields": {
          "type": "array",
          "items": { "$ref": "#/$defs/Field" }
        }
      },
      "required": ["id", "title", "type"],
      "additionalProperties": false
    },
    "Field": {
      "type": "object",
      "properties": {
        "name": { "type": "string" },
        "type": {
          "type": "string",
          "enum": [
            "String",
            "Boolean",
            "Double",
            "Decimal",
            "Long",
            "Custom",
            "Date",
            "DateTime",
            "UUID",
            "Int"
          ]
        },
        "example": {
          "oneOf": [{ "type": "string" }, { "type": "object" }]
        },
        "subfields": {
          "type": "array",
          "items": { "$ref": "#/$defs/Field" }
        },
        "mapping": { "type": "string" },
        "optional": { "type": "boolean" },
        "technicalAttribute": { "type": "boolean" },
        "generated": { "type": "boolean" },
        "idAttribute": { "type": "boolean" },
        "schema": { "type": "string" },
        "cardinality": {
          "type": "string",
          "enum": ["List", "Single"]
        }
      },
      "required": ["name", "type"],
      "additionalProperties": false
    }
  }
}
```

---

## Final Guidance

When reverse engineering legacy systems with sequence diagrams:

- Prefer interaction intent over implementation detail
- Prefer one clear scenario per diagram
- Prefer business participants over technical classes
- Prefer observable messages over internal method chatter
- Model why participants collaborate, not just that they do
