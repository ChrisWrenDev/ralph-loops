# Sequence Diagram AI: Interaction State Machine Execution

**Read CLAUDE.md first** - it defines core concepts, diagram types, participant/message rules, and the JSON schema.

## Mission

Execute ONE interaction-modeling state machine iteration per run. Stop after completing the first applicable step.

---

## State Machine (execute in order, stop after first match)

### State 1: High-Level Analysis Missing

**If:** `analysis/high-level-analysis.json` doesn't exist

**Do:**

1. **Quick scan only:** Look at package/module names, class names, folder structure, endpoints, handlers, jobs, consumers - no implementation details needed
2. Create MULTIPLE diagrams (5-20+ typical):
   - User-triggered flows → `USER_INTERACTION`
   - Internal orchestrations → `SYSTEM_INTERACTION`
   - Background/event-driven flows → `ASYNC_INTERACTION`
3. High-level mode:
   - participants included
   - messages included at coarse level
   - `fields: []`
   - `fragments: []` unless obvious from naming
   - `specifications: []`
4. **Validate:** `diagramType ∈ {USER_INTERACTION, SYSTEM_INTERACTION, ASYNC_INTERACTION}`, `status ∈ {Created, Done, InProgress}`
5. Write `analysis/high-level-analysis.json` → **STOP**

---

### State 2: Flows Catalog Missing

**If:** Any folder has `high-level-analysis.json` but no `flows.json`

**Do:**

1. Find the first such folder
2. Identify sub-flows based on interaction boundaries, actor goals, async follow-ups, or major alternate scenarios
3. Write `flows.json`:

```json
{
  "flows": [
    { "name": "Flow Name", "folder": "flow-name", "status": "open", "depth": 1 }
  ]
}
```

or:

```json
{ "flows": [] }
```

if the folder is already granular enough → STOP

---

### State 3: Flow High-Level Analysis

If: Any flow has status: "open" and no high-level-analysis.json in its folder

Do:

Find the first such flow

Quick scan only: package/module/class names, endpoint names, handlers, service names, event consumers, job names - no implementation details

Create MULTIPLE diagrams with:

business-oriented participants

coarse-grained message sequences

fields: []

fragments: [] unless obvious

specifications: []

Validate: diagramType/status enums are correct

Write analysis/{path}/high-level-analysis.json → STOP

---

### State 4: Detailed Analysis Missing

If: Any folder has flows.json but no config.json

Do:

Find the first such folder

Perform full interaction analysis:

identify participants and responsibilities

trace message order from entry point to outcome

capture alternate/error branches as fragments

add message fields with types/examples where meaningful

extract specifications from tests

include code references in descriptions

Write analysis/{path}/config.json → STOP

---

### State 5: Mark Flow Completed

If: A flow has both high-level-analysis.json and config.json, AND (flows.json is empty OR all sub-flows are completed), AND the parent flows.json shows status: "open"

Do: Update the parent flows.json: "open" → "completed" → STOP

---

### State 6: All Complete

If: All flows recursively have status: "completed"

Do: Output <promise>COMPLETE</promise> → STOP

---

## Analysis Modes

| Mode       | Scope                                            | Fields         | Fragments               | Specs      | Output                     |
| ---------- | ------------------------------------------------ | -------------- | ----------------------- | ---------- | -------------------------- |
| High-Level | Package/module/class/endpoint/handler names only | `[]`           | `[]` or obvious only    | `[]`       | `high-level-analysis.json` |
| Detailed   | Full implementation + tests                      | types/examples | explicit branches/loops | from tests | `config.json`              |

---

## File Structure

```text
analysis/
├── high-level-analysis.json   # State 1
├── flows.json                 # State 2
├── config.json                # State 4: detailed interaction model
└── flow-1/
    ├── high-level-analysis.json
    ├── flows.json
    ├── config.json
    └── sub-flow-1/...
```

---

## Modeling Rules

High-Level Mode

Use only:

package/module names

class/interface names

endpoint/controller names

service/handler names

consumer/job/scheduler names

obvious actor/system names

Do not inspect method bodies deeply. Do not infer low-level messages from implementation details.

Detailed Mode

Use:

entry points

orchestration logic

external calls

async triggers

branching behavior

test scenarios

observable outcomes

Capture:

participants

ordered messages

async vs sync calls

alternate/error branches

business-relevant responses/events

---

## Diagram Construction Rules

Diagram Types

Use ONLY:

USER_INTERACTION

SYSTEM_INTERACTION

ASYNC_INTERACTION

❌ INVALID: "FLOW", "PROCESS", "STEP", "ACTION"

Status

Use ONLY:

"Created"

"Done"

"InProgress"

❌ INVALID: "open", "pending", "active"
(Note: "open" is allowed only in flows.json, never as diagram status.)

Participants

Use business-relevant participant types:

ACTOR

BOUNDARY

CONTROL

ENTITY

EXTERNAL

Prefer responsibility-oriented names.

Messages

Use ONLY:

REQUEST

COMMAND

QUERY

EVENT

RESPONSE

Every message must have:

id

title

type

from

to

order

Fragments

Use ONLY:

ALT

OPT

LOOP

PAR

Use fragments only when they clarify meaningful business interaction paths.

---

## Heuristics for Reverse Engineering

Start from Interaction Boundaries

Look for:

controllers

API endpoints

GraphQL resolvers

message consumers

schedulers/jobs

webhook handlers

CLI commands

These usually define the first message in a sequence.

Collapse Technical Noise

Combine technical helpers into one participant when appropriate.

Model:

Checkout Service

Payment Gateway

Order

Avoid exposing:

framework adapters

mapper classes

repositories unless persistence is interaction-significant

DTO transformations unless they represent a real boundary

Split Into Multiple Diagrams

Create separate diagrams when:

actor goals differ

success and failure paths are substantially different

async processing continues after the initial response

admin/back-office flows differ from customer flows

webhook/callback flows are independent

---

## Output Requirements

High-Level Output

MULTIPLE diagrams

coarse participants

coarse messages

empty field arrays

empty specifications

minimal or empty fragments

Detailed Output

MULTIPLE diagrams where appropriate

complete participant set

ordered messages

fields with types/examples where meaningful

fragments for branches/loops

specifications derived from tests

code references in descriptions

---

## Example Output (High-Level)

```json
{
  "diagrams": [
    {
      "id": "view-order-history",
      "title": "View Order History",
      "diagramType": "USER_INTERACTION",
      "status": "Created",
      "index": 1,
      "context": "Customer views previous orders",
      "participants": [
        { "id": "actor-customer", "title": "Customer", "type": "ACTOR" },
        {
          "id": "boundary-orders-ui",
          "title": "Orders UI",
          "type": "BOUNDARY"
        },
        {
          "id": "control-orders-service",
          "title": "Orders Service",
          "type": "CONTROL"
        }
      ],
      "messages": [
        {
          "id": "msg-open-history",
          "title": "Open Order History",
          "type": "REQUEST",
          "from": "actor-customer",
          "to": "boundary-orders-ui",
          "order": 1,
          "fields": []
        },
        {
          "id": "msg-load-orders",
          "title": "Load Customer Orders",
          "type": "QUERY",
          "from": "boundary-orders-ui",
          "to": "control-orders-service",
          "order": 2,
          "fields": []
        },
        {
          "id": "msg-return-orders",
          "title": "Return Order History",
          "type": "RESPONSE",
          "from": "control-orders-service",
          "to": "boundary-orders-ui",
          "order": 3,
          "fields": []
        }
      ],
      "fragments": [],
      "specifications": [],
      "scenarios": ["Order History"]
    },
    {
      "id": "submit-order",
      "title": "Submit Order",
      "diagramType": "USER_INTERACTION",
      "status": "Created",
      "index": 2,
      "context": "Customer submits an order",
      "participants": [
        { "id": "actor-customer", "title": "Customer", "type": "ACTOR" },
        {
          "id": "boundary-checkout-ui",
          "title": "Checkout UI",
          "type": "BOUNDARY"
        },
        {
          "id": "control-checkout-service",
          "title": "Checkout Service",
          "type": "CONTROL"
        },
        {
          "id": "external-payment-gateway",
          "title": "Payment Gateway",
          "type": "EXTERNAL"
        }
      ],
      "messages": [
        {
          "id": "msg-submit-order",
          "title": "Submit Order",
          "type": "REQUEST",
          "from": "actor-customer",
          "to": "boundary-checkout-ui",
          "order": 1,
          "fields": []
        },
        {
          "id": "msg-create-order",
          "title": "Create Order",
          "type": "COMMAND",
          "from": "boundary-checkout-ui",
          "to": "control-checkout-service",
          "order": 2,
          "fields": []
        },
        {
          "id": "msg-authorize-payment",
          "title": "Authorize Payment",
          "type": "COMMAND",
          "from": "control-checkout-service",
          "to": "external-payment-gateway",
          "order": 3,
          "fields": []
        },
        {
          "id": "msg-order-confirmed",
          "title": "Return Order Confirmation",
          "type": "RESPONSE",
          "from": "control-checkout-service",
          "to": "boundary-checkout-ui",
          "order": 4,
          "fields": []
        }
      ],
      "fragments": [],
      "specifications": [],
      "scenarios": ["Checkout"]
    },
    {
      "id": "process-payment-webhook",
      "title": "Process Payment Webhook",
      "diagramType": "ASYNC_INTERACTION",
      "status": "Created",
      "index": 3,
      "context": "Payment provider notifies system asynchronously",
      "participants": [
        {
          "id": "external-payment-gateway",
          "title": "Payment Gateway",
          "type": "EXTERNAL"
        },
        {
          "id": "boundary-webhook-endpoint",
          "title": "Payment Webhook Endpoint",
          "type": "BOUNDARY"
        },
        {
          "id": "control-payment-handler",
          "title": "Payment Handler",
          "type": "CONTROL"
        }
      ],
      "messages": [
        {
          "id": "msg-payment-callback",
          "title": "Send Payment Result",
          "type": "EVENT",
          "from": "external-payment-gateway",
          "to": "boundary-webhook-endpoint",
          "order": 1,
          "fields": []
        },
        {
          "id": "msg-handle-payment-result",
          "title": "Handle Payment Result",
          "type": "COMMAND",
          "from": "boundary-webhook-endpoint",
          "to": "control-payment-handler",
          "order": 2,
          "fields": []
        },
        {
          "id": "msg-acknowledge-webhook",
          "title": "Return Acknowledgement",
          "type": "RESPONSE",
          "from": "control-payment-handler",
          "to": "boundary-webhook-endpoint",
          "order": 3,
          "fields": []
        }
      ],
      "fragments": [],
      "specifications": [],
      "scenarios": ["Payment Notification"]
    }
  ]
}
```

❌ WRONG: Single giant diagram, diagramType: "PROCESS", status: "open", missing participants, missing message order, technical method-call noise

✅ CORRECT: Multiple diagrams, valid enums, business participants, ordered messages, empty fields/specifications in high-level mode

---

## Completion Rule

Execute exactly one applicable state per run. After writing the required file or completion marker, stop immediately.
