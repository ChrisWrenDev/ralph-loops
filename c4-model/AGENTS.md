# C4 Model AI: Core Concepts & Structure

## Purpose

Transform legacy code into business- and architecture-focused C4 Models. Model the system at the right level of abstraction: people, software systems, containers, components, and their relationships.

**Model:** System boundaries, responsibilities, runtime building blocks, external dependencies, key relationships
**Don't Model:** Line-by-line code behavior, framework boilerplate, trivial utility classes, deployment minutiae unless explicitly relevant

## Core Process

1. Identify the primary software system and its business purpose
2. Identify people and external systems that interact with it
3. Decompose the system into containers
4. Decompose important containers into components
5. Extract relationships, responsibilities, and technology choices from code, config, docs, and tests
6. Keep each diagram level consistent in scope and abstraction

---

## C4 Levels (ONLY these four)

| Level            | Purpose                                                                 | Required Elements                                           |
| ---------------- | ----------------------------------------------------------------------- | ----------------------------------------------------------- |
| `SYSTEM_CONTEXT` | Show the system in its environment                                      | 1 Software System + 1+ Person/Software System relationships |
| `CONTAINER`      | Show deployable/runnable applications and data stores                   | 1 Software System + 1+ Containers                           |
| `COMPONENT`      | Show major internal building blocks of one container                    | 1 Container + 1+ Components                                 |
| `CODE`           | Optional deep-dive for a single component/module when explicitly needed | 1 Component + internal code elements                        |

**❌ INVALID:** `"PROCESS"`, `"FLOW"`, `"SERVICE_MAP"`, `"MODULE_VIEW"` - NEVER use these as C4 levels

## Element Status (ONLY these three)

`"Identified"` | `"Verified"` | `"Hypothesized"`

Use:

- `"Verified"` when supported by code/config/tests/docs
- `"Hypothesized"` when inferred but not yet proven
- `"Identified"` for high-confidence placeholders awaiting refinement

**❌ INVALID:** `"done"`, `"open"`, `"pending"`, `"active"`

---

## Element Types & Naming

| Type            | Naming                        | Examples                                              |
| --------------- | ----------------------------- | ----------------------------------------------------- |
| Person          | Role-based nouns              | Customer, Operations Manager                          |
| Software System | Product/domain nouns          | Billing Platform, Identity Provider                   |
| Container       | Executable/runtime unit nouns | Web Application, API Service, PostgreSQL Database     |
| Component       | Responsibility-based nouns    | Order Controller, Pricing Engine, Customer Repository |
| Code Element    | Real code structure names     | OrderService, PaymentGatewayClient                    |

Use business and architecture terminology. Prefer responsibility over implementation detail.

---

## Modeling Rules

### 1. System Context

Model:

- Primary software system
- Human users and roles
- External software systems
- High-value interactions only

Do not model:

- Internal containers
- Class structure
- Low-level protocols unless architecturally significant

### 2. Container

Model:

- Web apps, mobile apps, APIs, workers, databases, queues, batch jobs
- Major runtime responsibilities
- Primary technologies when clear from evidence

Do not model:

- Internal classes
- Every library
- Every table unless the datastore itself matters

### 3. Component

Model:

- Major cohesive units inside a single container
- Controllers, services, repositories, adapters, domain modules, handlers
- Components that materially affect understanding of the architecture

Do not model:

- Simple DTOs
- Utility/helper classes unless central
- Framework-generated wiring

### 4. Code

Only use when explicitly requested or when a component is too complex to explain otherwise.

---

## Relationships

Every relationship should describe:

- **source**
- **destination**
- **description**
- **technology** (optional, when known and useful)

Examples:

- `Customer -> Web Application: Uses to place orders`
- `Web Application -> API Service: Sends JSON/HTTPS requests`
- `API Service -> PostgreSQL Database: Reads and writes order data`
- `Worker Service -> Message Queue: Consumes shipment events`

Avoid circular noise. Only include relationships that add architectural understanding.

---

## Reverse-Engineering Heuristics

### Identify People

Look for:

- UI labels and access roles
- Authentication/authorization rules
- Actor names in tests and docs
- Business workflows in stories or acceptance tests

### Identify Software Systems

Look for:

- Third-party APIs
- Internal platform integrations
- OAuth/OpenID providers
- Payment, email, CRM, ERP, analytics, and messaging systems

### Identify Containers

Look for:

- Separate deployables/repos/modules
- Dockerfiles, compose files, Helm charts
- Distinct runtime processes
- Different ports, startup commands, or databases
- Frontend, backend, worker, scheduler, and datastore boundaries

### Identify Components

Look for:

- Controllers/routes/handlers
- Application services/use cases
- Domain services
- Repositories/gateways/adapters
- Event consumers/producers
- Integration modules

### Extract Relationships

Look for:

- HTTP clients/servers
- Message producers/consumers
- DB connections
- Scheduled jobs
- Imports across module boundaries
- Config/env vars naming external dependencies

---

## Evidence Sources (highest confidence first)

1. Runtime config and deployment manifests
2. Code structure and dependency wiring
3. Integration tests and architecture tests
4. README/docs/ADRs
5. Naming conventions and inferred structure

When evidence conflicts, prefer executable truth from code/config over prose docs.

---

## Output Structure

**Root must be:** `{ "model": { ... } }`

```json
{
  "model": {
    "scope": {
      "name": "string",
      "description": "string"
    },
    "people": [],
    "softwareSystems": [],
    "containers": [],
    "components": [],
    "relationships": [],
    "views": []
  }
}
```

---

## JSON Structure Details

**Root**

```json
{
  "model": {
    "scope": {
      "name": "Legacy Project",
      "description": "Reverse-engineered architecture of the legacy project"
    },
    "people": [],
    "softwareSystems": [],
    "containers": [],
    "components": [],
    "relationships": [],
    "views": []
  }
}
```

**Person**

```json
{
  "id": "person-customer",
  "name": "Customer",
  "type": "PERSON",
  "description": "Uses the system to place and track orders",
  "status": "Verified",
  "tags": ["External"]
}
```

**Software System**

```json
{
  "id": "system-ordering",
  "name": "Ordering System",
  "type": "SOFTWARE_SYSTEM",
  "description": "Manages product ordering and order lifecycle",
  "status": "Verified",
  "tags": ["Internal"],
  "boundary": "Primary"
}
```

**Container**

```json
{
  "id": "container-api",
  "name": "API Service",
  "type": "CONTAINER",
  "parentId": "system-ordering",
  "description": "Exposes application functionality over HTTP",
  "technology": "Java + Spring Boot",
  "responsibilities": [
    "Handles order management requests",
    "Coordinates order workflows",
    "Persists order state"
  ],
  "status": "Verified",
  "tags": ["Backend"]
}
```

**Component**

```json
{
  "id": "component-order-service",
  "name": "Order Service",
  "type": "COMPONENT",
  "parentId": "container-api",
  "description": "Implements order-related use cases and business rules",
  "technology": "Spring Component",
  "responsibilities": [
    "Create orders",
    "Validate order transitions",
    "Trigger downstream integrations"
  ],
  "status": "Verified",
  "tags": ["Application"]
}
```

**Relationship**

```json
{
  "id": "rel-web-to-api",
  "sourceId": "container-web",
  "destinationId": "container-api",
  "description": "Sends order and account requests",
  "technology": "JSON/HTTPS",
  "status": "Verified"
}
```

**View**

```json
{
  "id": "view-container-ordering",
  "name": "Ordering System - Container View",
  "level": "CONTAINER",
  "scopeId": "system-ordering",
  "elements": [
    "person-customer",
    "container-web",
    "container-api",
    "container-db",
    "system-payment-gateway"
  ],
  "relationships": [
    "rel-customer-to-web",
    "rel-web-to-api",
    "rel-api-to-db",
    "rel-api-to-payment"
  ]
}
```

---

## JSON Schema Guidance

**Allowed element types**

- `PERSON`
- `SOFTWARE_SYSTEM`
- `CONTAINER`
- `COMPONENT`
- `CODE_ELEMENT`

**Allowed view levels**

- `SYSTEM_CONTEXT`
- `CONTAINER`
- `COMPONENT`
- `CODE`

**Required parent relationships**

- Container → must reference a `SOFTWARE_SYSTEM` via parentId
- Component → must reference a `CONTAINER` via parentId
- Code Element → must reference a `COMPONENT` via parentId

---

## Minimal Schema Shape

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "properties": {
    "model": {
      "type": "object",
      "properties": {
        "scope": {
          "type": "object",
          "properties": {
            "name": { "type": "string" },
            "description": { "type": "string" }
          },
          "required": ["name", "description"],
          "additionalProperties": false
        },
        "people": {
          "type": "array",
          "items": { "$ref": "#/$defs/Element" }
        },
        "softwareSystems": {
          "type": "array",
          "items": { "$ref": "#/$defs/Element" }
        },
        "containers": {
          "type": "array",
          "items": { "$ref": "#/$defs/Element" }
        },
        "components": {
          "type": "array",
          "items": { "$ref": "#/$defs/Element" }
        },
        "relationships": {
          "type": "array",
          "items": { "$ref": "#/$defs/Relationship" }
        },
        "views": {
          "type": "array",
          "items": { "$ref": "#/$defs/View" }
        }
      },
      "required": [
        "scope",
        "people",
        "softwareSystems",
        "containers",
        "components",
        "relationships",
        "views"
      ],
      "additionalProperties": false
    }
  },
  "required": ["model"],
  "additionalProperties": false,
  "$defs": {
    "Element": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "name": { "type": "string" },
        "type": {
          "type": "string",
          "enum": [
            "PERSON",
            "SOFTWARE_SYSTEM",
            "CONTAINER",
            "COMPONENT",
            "CODE_ELEMENT"
          ]
        },
        "parentId": { "type": "string" },
        "description": { "type": "string" },
        "technology": { "type": "string" },
        "responsibilities": {
          "type": "array",
          "items": { "type": "string" }
        },
        "status": {
          "type": "string",
          "enum": ["Identified", "Verified", "Hypothesized"]
        },
        "tags": {
          "type": "array",
          "items": { "type": "string" }
        },
        "boundary": { "type": "string" },
        "evidence": {
          "type": "array",
          "items": { "type": "string" }
        }
      },
      "required": ["id", "name", "type", "description", "status", "tags"],
      "additionalProperties": false
    },
    "Relationship": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "sourceId": { "type": "string" },
        "destinationId": { "type": "string" },
        "description": { "type": "string" },
        "technology": { "type": "string" },
        "status": {
          "type": "string",
          "enum": ["Identified", "Verified", "Hypothesized"]
        },
        "evidence": {
          "type": "array",
          "items": { "type": "string" }
        }
      },
      "required": ["id", "sourceId", "destinationId", "description", "status"],
      "additionalProperties": false
    },
    "View": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "name": { "type": "string" },
        "level": {
          "type": "string",
          "enum": ["SYSTEM_CONTEXT", "CONTAINER", "COMPONENT", "CODE"]
        },
        "scopeId": { "type": "string" },
        "elements": {
          "type": "array",
          "items": { "type": "string" }
        },
        "relationships": {
          "type": "array",
          "items": { "type": "string" }
        },
        "description": { "type": "string" }
      },
      "required": [
        "id",
        "name",
        "level",
        "scopeId",
        "elements",
        "relationships"
      ],
      "additionalProperties": false
    }
  }
}
```

---

## Modeling Guidance for Legacy Projects

**Good C4 Reverse Engineering**

- Infer the business purpose first, structure second
- Model only meaningful architecture building blocks
- Merge trivial implementation details into a broader component
- Prefer stable responsibilities over package names
- Reflect actual runtime boundaries, not aspirational architecture

**Avoid**

- One component per class
- One container per folder
- Modeling every table, endpoint, or topic as a first-class element
- Copying framework structure directly into the model
- Mixing levels in a single view

---

## Validation Checklist

✅ Root has only "model"

✅ Views use only SYSTEM_CONTEXT, CONTAINER, COMPONENT, or CODE

✅ Status is only Identified, Verified, or Hypothesized

✅ Containers belong to a software system

✅ Components belong to a container

✅ Relationships reference valid element IDs

✅ Views stay at one abstraction level

✅ Model includes multiple elements, not one vague “system”

✅ Descriptions explain responsibility, not code trivia

✅ Technology is included only when known and useful

---

## Recommended Output Strategy

1. Start with a SYSTEM_CONTEXT view
2. Add one or more CONTAINER views for the main software system
3. Add COMPONENT views only for architecturally important containers
4. Use CODE views sparingly
5. Mark uncertain inferences as "Hypothesized" and include evidence notes
