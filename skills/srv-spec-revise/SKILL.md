---
name: srv-spec-revise
description: Safely updates spec.md, prompts/00-overview.md (SVGs, ERD, API matrix), and affected numbered prompt files in prompts/ when requirements, data models, or API contracts change mid-project, while appending every requested change to prompts/revision-log.md. Use when asked to update the spec, revise data models or APIs across steps, or propagate feedback into the prompt plan.
license: MIT
metadata:
  author: Vivek Venugopalan (@vivekhub)
  version: "1.0.0"
  homepage: https://github.com/vivekhub/adlc
---

# Specification Grounding — Surgical Spec & Plan Revision Skill

Your job is to propagate requirement, data model, API contract, or state machine changes cleanly across `spec.md`, `prompts/00-overview.md`, and affected `prompts/XX-*.md` files without corrupting already-completed work, while maintaining a permanent, append-only audit trail in `prompts/revision-log.md`.

---

## Core Revision Rules

1. **Protect Completed Work (`[x]`)**: Never rewrite the history of already-completed and human-approved (`[x] [H:x]`) prompt files. If a change alters an entity or API created in an earlier completed step, schedule an **additive migration or non-breaking API evolution** in the active or next pending step instead.
2. **Append-Only Revision Ledger**: Never overwrite or delete past entries in `prompts/revision-log.md`. Always append a sequentially numbered `REV-XXX` entry capturing the human's request, rationale, and exact file impacts.
3. **Preserve 4-Layer Architecture**: Keep `Transport/API` -> `Domain/Service` -> `Persistence/Repository` + `Adapters` strictly separated in all revised steps.
4. **Sync Diagrams & Matrices**: Every revision must keep `prompts/00-overview.md` (Conceptual ERD SVG, Entity Evolution Matrix, API Surface Matrix, Master State Machine SVGs, and Master Execution Checklist) 100% consistent with the numbered step files.

---

## Revision Workflow

### Step 1: Impact Analysis (Before Editing Files)
1. Read `spec.md`, `prompts/00-overview.md`, and `prompts/revision-log.md` (if it exists) to determine the next sequential revision ID (`REV-001`, `REV-002`, ...).
2. Inspect the **Master Execution Checklist** in `prompts/00-overview.md` to classify steps:
   * **Completed Steps** (`[x]` / `[H:x]`) — immutable history.
   * **Active Step** (currently paused at `[H: ]` or in progress) — safe to amend directly before commit.
   * **Pending Steps** (`[ ]`) — safe to rewrite, split, merge, or re-sequence.
3. Scan only the numbered `prompts/XX-*.md` files touched by the requested change (using the Entity Evolution Matrix and API Surface Matrix in `00-overview.md` to locate them).

### Step 2: Update Source of Truth (`spec.md` & `00-overview.md`)
1. Update the relevant section of `spec.md` so the root specification reflects the new requirement.
2. Update `prompts/00-overview.md`:
   * Update the **Conceptual ERD `<svg>`** and **Entity Evolution Matrix** if entities or relationships changed.
   * Update the **API Surface & Evolution Matrix** if routes, methods, or auth rules changed.
   * Update any affected **System State Machine `<svg>`** diagrams.
   * Update the **Master Execution Checklist** if new step files are inserted or split.

### Step 3: Update Affected Numbered Prompt Files (`prompts/XX-*.md`)
* **If the change affects the Active (uncommitted) Step**:
  * Directly update its **Data Model Delta (Section 4)**, **API Contract Delta (Section 5)**, **State Machine SVG (Section 6)**, **Domain Logic (Section 7)**, **Automated Verification (Section 10)**, and **Human Verification Manifest (Section 11)**.
  * Add a brief reference tag (e.g., `*(Updated via REV-002)*`) to the modified subsections.
* **If the change affects a Previously Completed Step (`[x]`)**:
  * Do **not** alter the old step's migration or code instructions retroactively.
  * Instead, inject the required schema migration (`ALTER TABLE` / additive migration), API endpoint update, or state transition change into the **Active Step** (or insert a new numbered step immediately before the next pending step).
* **If the change affects Pending Future Steps (`[ ]`)**:
  * Rewrite the affected sections of those pending `prompts/XX-*.md` files so their field names, types, DTOs, and service signatures match the updated upstream contracts.
  * Ensure every modified step still respects the 3–4 file context-window granularity rule (split a step into `XXa` / `XXb` or renumber pending steps if a step grows too large).

### Step 4: Append Entry to `prompts/revision-log.md`
Create `prompts/revision-log.md` if it does not exist yet (starting with `# Specification & Prompt Plan Revision Log`), and append a new entry using this exact format:

```markdown
## REV-XXX — YYYY-MM-DD — <Short Title>
- **Triggered At:** Step XX (`<active step filename or "Pre-Execution Plan Review">`)
- **Human Change Request:** "<Verbatim or concise summary of what the human asked to change>"
- **Rationale / Impact:** <Why the change was needed and architectural impact>
- **Files Updated:**
  - `spec.md`: <Section updated>
  - `prompts/00-overview.md`: <ERD SVG / API Matrix / State Machine SVG / Checklist changes>
  - `prompts/XX-<name>.md`: <Specific Data Model, API Contract, SVG, or Domain Logic delta>
```

### Step 5: Output Revision Impact Report
Print a concise summary for the human before handing back to `srv-spec-execute`:

```markdown
### Spec & Plan Revision Summary (`REV-XXX`)

- **Logged In:** `prompts/revision-log.md` (`REV-XXX`)
- **`spec.md` Updated:** <What changed>
- **`prompts/00-overview.md` Updated:** <ERD SVG / API Matrix / State Machine SVG / Checklist changes>
- **Prompt Files Modified:**
  - `prompts/XX-<name>.md`: <Summary of schema/API/logic delta>
- **Next Action:** Run `/srv-spec-execute` (or `$srv-spec-execute`) to implement and verify the updated active step.
```
