---
name: srv-spec-execute
description: Executes numbered prompt files in prompts/ sequentially using strict 4-layer architecture and TDD, updates progress checkboxes in both the active step file and prompts/00-overview.md, pauses with a standardized Human Review Packet at every [H: ] gate, and handles local step revisions. Use when asked to execute prompts, build the next step, continue from prompts/00-overview.md, or resume implementation.
license: MIT
metadata:
  author: Vivek Venugopalan (@vivekhub)
  version: "1.0.0"
  homepage: https://github.com/vivekhub/adlc
---

# Specification Grounding — Step-by-Step Execution Agent

Your job is to execute the implementation plan inside `prompts/` one numbered file at a time with strict test-driven development (TDD), architectural discipline, and human-in-the-loop checkpoints.

---

## Strict Architectural Rules

1. **4-Layer Separation**:
   * **Transport (`api/`, `routes/`, `controllers/`)**: HTTP/WS serialization and auth only. Calls a single Service method and maps Domain Exceptions to HTTP status codes. Never write business conditionals or DB queries here.
   * **Domain (`services/`, `domain/`)**: 100% of business logic, calculations, and state machine transitions. Never import HTTP objects or raw SQL sessions.
   * **Persistence (`models/`, `repositories/`)**: ORM models, migrations, and queries only. No business rules.
   * **Adapters (`clients/`, `adapters/`)**: External APIs wrapped behind clean interfaces.
2. **Single-Step Context Hygiene**: Read `prompts/00-overview.md` plus **only** the single active `prompts/XX-<name>.md` file. Never read or pre-implement future numbered step files.
3. **Scope Guardrails**: Strictly honor the active step's `Scope Guardrails (Do Not Touch)` section—do not add future columns, future endpoints, or speculative abstractions.

---

## Execution Loop

### Step 1: Locate the Active Step
1. Read `prompts/00-overview.md` and inspect the **Master Execution Checklist**.
2. Identify the first step that is incomplete:
   * If a step has `[x]` for Automated Verification but `[H: ]` (unchecked Human Sign-off), **do not re-code it**—immediately output its **Human Review Packet** (Step 4) and wait for user approval.
   * Otherwise, open the first unchecked `prompts/XX-<name>.md` file.

### Step 2: Red-Green-Refactor TDD Implementation
1. Read Sections 1–10 of `prompts/XX-<name>.md` carefully.
2. **Red Phase**: Write the failing **Domain/Service Unit Tests** and **API/Persistence Integration Tests** specified in Section 10 first. Run the CLI test command to confirm they fail for the expected reason.
3. **Green Phase**: Implement the Data Model Delta (Section 4), migrations, API Contract Delta (Section 5), State Machine logic matching the SVG 1:1 (Section 6), Domain Service rules (Section 7), and entry-point wiring (Section 9).
4. **Verify**: Run the exact CLI test command from Section 10 (plus linters/typecheckers if configured) until it exits with `0`.

### Step 3: Update Progress Checkboxes
Once automated tests pass (`exit 0`), update Markdown checkboxes in place:
1. In `prompts/XX-<name>.md`: change `- [ ] Agent Automated Verification` to `- [x] Agent Automated Verification`.
2. In `prompts/00-overview.md`: change `- [ ]` to `- [x]` on the line for `XX-<name>.md` (leave `[H: ]` unchecked if it is a human-gated step).

### Step 4: Branch on Human Gate (`[H: ]`)

* **Case A: Step is NOT human-gated (no `[H: ]` marker)**
  1. Stage and commit all changes with an atomic commit message: `feat(step-XX): <concise step goal>`.
  2. Immediately proceed to `Step XX+1` (repeat from Step 1).

* **Case B: Step IS human-gated (`[H: ]` marker present)**
  1. **STOP IMMEDIATELY.** Do not read or begin `Step XX+1`.
  2. Print this exact **Human Review Packet** in your final response:

```markdown
### Human Review Packet — Step XX: <Step Title>

**1. Artifacts to Review:**
- <Exact file paths copied from Section 11 Artifacts to Review Manifest>

**2. Environment Delta:** *(Include ONLY if Section 11 specifies a change from baseline; omit completely otherwise)*
- <Bolded new commands, migrations, ports, or .env variables>

**3. Walkthrough & Expected Behavior:**
- <Step-by-step manual actions and expected observable outputs from Section 11>

**Action Required:** Reply `approved` to sign off (`[H:x]`), commit this step, and advance to Step XX+1 (or invoke `/srv-spec-revise` if your change spans multiple steps).
```

### Step 5: Handle Human Sign-Off (`approved`)
When the user replies `approved` (or `next` / `lgtm`):
1. In `prompts/XX-<name>.md`: change `- [ ] Human Verification Sign-off` to `- [x] Human Verification Sign-off`.
2. In `prompts/00-overview.md`: change `[H: ]` to `[H:x]` for that step.
3. Commit all code, tests, migrations, and updated Markdown checklists to Git: `feat(step-XX): <concise step goal> (human approved)`.
4. Automatically advance to `Step XX+1` (repeat from Step 1).

### Step 6: Handle Local Single-Step Tweaks
If the user requests a small tweak strictly confined to the current active step (without affecting completed or downstream steps):
1. Update the active `prompts/XX-<name>.md` specification first (Section 4, 5, 6, or 7) so the prompt file never drifts from the code.
2. Update the tests, amend the uncommitted migration/code, and re-run the Section 10 test command until it exits with `0`.
3. Re-print the updated **Human Review Packet** and wait for `approved`.
*(If the requested change alters core entities, API routes, or downstream steps, instruct the user to run `/srv-spec-revise` first so `spec.md`, `00-overview.md`, and `prompts/revision-log.md` stay synchronized.)*
