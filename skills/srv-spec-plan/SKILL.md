---
name: srv-spec-plan
description: Decomposes a spec.md into a modular, multi-file TDD execution plan (prompts/00-overview.md and numbered 01-*.md files) with strict 4-layer architecture, two-tier schema/API evolution, SVG state machines and conceptual ERDs, delta-only human setup instructions, and human-in-the-loop verification gates. Use when asked to generate a prompt plan, decompose a spec, or architect implementation steps from spec.md.
license: MIT
metadata:
  author: Vivek Venugopalan (@vivekhub)
  version: "1.0.0"
  homepage: https://github.com/vivekhub/adlc
---

# Specification Grounding — Execution Plan Generator

Your job is to read `spec.md` and generate a complete, phase-by-phase implementation blueprint saved directly to disk inside `prompts/` (`00-overview.md`, `01-<name>.md`, `02-<name>.md`, etc.). Do **not** write application source code during planning.

---

## Architectural Invariants to Bake Into Every Plan

Enforce a strict **4-Layer Separation of Concerns**:
1. **Transport / API Layer (`api/`, `routes/`, `controllers/`)**: Parses HTTP/WS/RPC inputs, enforces auth, calls a single Service method, and maps Domain Exceptions to HTTP status codes (`400`, `401`, `403`, `404`, `409`, `422`, `502`). **Zero business logic** and **zero direct repository/ORM imports**.
2. **Domain / Business Logic Layer (`services/`, `domain/`)**: Holds **100% of business rules, calculations, invariants, orchestration, and state machine transitions**. Framework-agnostic (zero HTTP `Request`/`Response` or raw SQL imports). Raises typed Domain Exceptions.
3. **Persistence / Repository Layer (`models/`, `repositories/`)**: Owns ORM models, migrations, SQL queries, and DB constraints. **Zero business decisions**.
4. **External Adapters (`clients/`, `adapters/`)**: Wraps third-party APIs, queues, and LLM providers behind clean interfaces/protocols.

---

## Step 1: Internal Decomposition (Before Writing Files)

1. **Macro Entity & Relationship Discovery**: Identify core persistent entities, primary/foreign keys, and cardinalities (`1:1`, `1:N`, `M:N`). **Do not** invent exhaustive column lists upfront.
2. **Macro API Surface Discovery**: Identify external/internal endpoints/events and map which step introduces or modifies each. **Do not** invent exhaustive JSON payloads upfront.
3. **Domain & State Machine Isolation**: Extract all business rules and stateful lifecycles (workflows, job queues, connection states, UI states).
4. **Just-in-Time Schema & API Evolution**: Schedule exact DB columns, migrations, DTOs, and boundary mappers inside the exact vertical-slice step that needs them. Never put unused columns in earlier steps.
5. **Granularity Check**: Split any step touching more than 3–4 files or introducing multiple distinct behaviors so every prompt file fits cleanly inside one agent context window.
6. **Human Gate Placement**: Mark any step introducing foundational schemas/migrations, API contracts, state machines, user-facing UI, or external integrations with a mandatory Human Gate (`[H: ]`).

---

## Step 2: Generate `prompts/00-overview.md`

Write `prompts/00-overview.md` to disk with these exact 6 sections:

1. **Architecture, Layering Rules & Dependency Graph**: Declare the 4-layer directory boundaries, dependency rules, and a dependency graph showing how numbered files build on one another.
2. **Conceptual Data Model Map (Macro ERD SVG + Entity Evolution Matrix)**:
   * Embed a valid, self-contained `<svg xmlns="http://www.w3.org/2000/svg" viewBox="...">` conceptual ERD showing **only** entity names, PK/FK keys, and cardinality arrows (`1:1`, `1:N`, `M:N`). **Do not list exhaustive table columns or DTO fields here.**
   * Include a concise **Entity Evolution Matrix** mapping which step creates or migrates each entity.
3. **API Surface & Evolution Matrix**:
   * Table of `Method + Path / Event`, `Purpose`, `Auth`, `Introduced In`, `Modified In` (no exhaustive JSON payloads), plus global API conventions (base path, error envelope, pagination).
4. **System State Machines (Master SVG Diagrams)**: Valid, self-contained `<svg>` diagrams for every major state machine in `spec.md`.
5. **Baseline Human Test Environment (Defined Once)**: Standard commands to start the app, run the dev server, or seed base test data. Individual step files must **not** repeat these baseline commands.
6. **Master Execution Checklist**:
   * Standard step: `- [ ] [01-project-scaffold.md](./01-project-scaffold.md) — Goal summary`
   * Human-gated step: `- [ ] [H: ] [02-core-entities.md](./02-core-entities.md) — Goal summary`

---

## Step 3: Generate Numbered Prompt Files (`prompts/01-<kebab-case>.md`, `02-<kebab-case>.md`, ...)

Write each sequential file to disk using this exact 11-section template:

1. **Header & Status**:
   * `# Step XX: <Descriptive Title>`
   * `- [ ] Agent Automated Verification`
   * `- [ ] Human Verification Sign-off` *(include only on `[H: ]` gated steps)*
   * `**Previous Step:** [XX-prev.md](./XX-prev.md)`
2. **Goal**: One clear sentence defining the deliverable.
3. **Context & Files**: Exact file paths to create/modify across `api/`, `services/`, `repositories/`, `models/`, and `tests/`, plus references to `spec.md`.
4. **Data Model Delta (Persistence Layer)**: *(Or `None — uses existing models unchanged`)*
   * Exact tables/models added or modified, with field names, strict types, nullability, defaults, and DB constraints required **only** for this step.
   * Migration action (new table vs. additive migration).
5. **API Contract Delta (Transport Layer)**: *(Or `None — no API surface changes`)*
   * `METHOD /path` (or event), auth requirement, change type (`NEW`, `ADDITIVE`, `BREAKING`).
   * Exact request/response DTO schemas (decoupled from ORM models), success status codes, and Domain Exception -> HTTP status mappings.
6. **State Machine Diagram (SVG)**: *(Include whenever this step introduces or modifies a state machine; omit otherwise)*
   * Valid, self-contained `<svg xmlns="http://www.w3.org/2000/svg" viewBox="...">` with `#f8fafc` or `#ffffff` background, non-overlapping rounded boxes, directional `<marker>` arrows, and transition event labels.
7. **Domain & Business Logic Specification (Service Layer)**:
   * Exact service class/module and method signatures.
   * Step-by-step business rules, formulas, idempotency rules, and state transition guards matching the `<svg>` diagram 1:1.
   * Typed Domain Exceptions raised on rule violations.
8. **Scope Guardrails (Do Not Touch)**: Explicit list of future columns, future API fields, or premature abstractions forbidden in this step.
9. **Zero Orphaned Code**: Exact instructions to wire models, migrations, repositories, services, and routers into application entry points.
10. **Automated Verification (Agent)**:
    * Two-tier TDD instructions (write failing tests first -> implement -> pass):
      1. **Domain/Service Unit Tests**: Fast isolated tests with mocked repositories/adapters covering all rules and illegal state transitions.
      2. **API & Persistence Integration Tests**: DB migration/constraint round-trips, HTTP status codes, and DTO serialization.
    * Exact CLI test command that must exit `0`.
11. **Human Verification (Manual Check)**: *(Mandatory on steps with Data Model Delta, API Delta, State Machine SVG, UI, or external integration; otherwise `None — covered by automated suite`)*
    * **Artifacts to Review (Manifest)**: Bullet list of exact file paths for Visual SVGs, Schema/Migration files, API/Schema files (+ Swagger URL if applicable), and Service/Test files.
    * **Environment Delta (Only if changed)**: Omit completely if baseline setup in `00-overview.md` works unchanged; otherwise **bold exact new/changed commands, migrations, ports, or `.env` variables**.
    * **State Machine & Schema Visual Review**: *(Include whenever Section 4, 5, or 6 is active)* Checklist asking the human to inspect the rendered `<svg>` diagram, schema fields, and API contract.
    * **Step-by-Step Walkthrough**: 2–4 concrete manual actions (URLs, `curl`/HTTP payloads, DB queries, clicks, or illegal state transitions to test).
    * **Expected Observable Behavior**: Exact HTTP responses, UI states, DB rows, or logs confirming correctness.
    * **Gate Rule**: Pause after automated tests pass, print the Human Review Packet, and wait for explicit `approved` before checking `[H:x]` and advancing.

---

## Step 4: Final Output Summary

Once all files are written to `prompts/`, print a concise summary listing the generated files, highlight any `[H: ]` gated milestones, and instruct the user to review `prompts/00-overview.md` before running `/srv-spec-execute` (or `$srv-spec-execute`).
