# ADLC — Agentic Development Life Cycle

> **Deterministic, human-in-the-loop specification grounding for Claude Code, OpenAI Codex CLI, and OpenCode.**  
> Created by **[Vivek Venugopalan (`@vivekhub`)](https://github.com/vivekhub)**

**ADLC** turns a single `spec.md` into a modular, multi-file TDD execution blueprint (`prompts/00-overview.md` + `prompts/01-*.md`, `02-*.md`, ...) with strict **4-layer architectural boundaries**, **just-in-time data model & API evolution**, **inline SVG state machines**, and **mandatory human verification gates**.

---

## How ADLC Works

![ADLC process flow](./README.svg)

---

## Included Skills

| Skill | Role | Claude Code | OpenAI Codex CLI | OpenCode |
| :--- | :--- | :--- | :--- | :--- |
| **`srv-spec-plan`** | Decomposes `spec.md` into `prompts/00-overview.md` + numbered `01-*.md` vertical slices with SVGs & TDD tests. | `/srv-spec-plan` | `$srv-spec-plan` | *"Use `srv-spec-plan` on `spec.md`"* |
| **`srv-spec-execute`** | Executes steps one-by-one via Red-Green-Refactor TDD, updates checkboxes, and pauses at `[H: ]` gates. | `/srv-spec-execute` | `$srv-spec-execute` | *"Run `srv-spec-execute`"* |
| **`srv-spec-revise`** | Propagates mid-flight schema, API, or state machine changes across `spec.md`, `00-overview.md`, and pending steps while logging to `prompts/revision-log.md`. | `/srv-spec-revise` | `$srv-spec-revise` | *"Use `srv-spec-revise` to..."* |

---

## Quick Install

### Option 1: Universal Agent Skills CLI (`npx`)
```bash
npx skills add vivekhub/adlc
```

### Option 2: Zero-Dependency Shell Installer
Install into the **current project** (`.claude/skills`, `.codex/skills`, `.opencode/skills`):
```bash
curl -fsSL https://raw.githubusercontent.com/vivekhub/adlc/main/install.sh | bash
```

Or install **globally** across all projects (`~/.claude/skills`, `~/.codex/skills`, `~/.opencode/skills`):
```bash
curl -fsSL https://raw.githubusercontent.com/vivekhub/adlc/main/install.sh | bash -s -- --global
```

---

## Core Architectural Principles

1. **Strict 4-Layer Separation**: `Transport/API` (`api/`) -> `Domain/Service` (`services/`) -> `Persistence/Repository` (`repositories/`, `models/`) + `External Adapters` (`adapters/`). Zero business logic in route handlers; zero HTTP imports in services.
2. **Two-Tier Schema & API Evolution**: Macro entity relationships and endpoint registries live in `prompts/00-overview.md`; exact columns, migrations, and request/response DTOs evolve just-in-time inside each step's `Data Model Delta` and `API Contract Delta`.
3. **Visual State Machine Governance**: Every stateful workflow is rendered as a self-contained `<svg>` diagram and verified visually by a human before downstream features build on top of it.
4. **Append-Only Revision Ledger**: Every mid-project change requested via `srv-spec-revise` is permanently recorded in `prompts/revision-log.md` (`REV-001`, `REV-002`, ...).

## License
MIT — Created by Vivek Venugopalan [@vivekhub](https://github.com/vivekhub)
