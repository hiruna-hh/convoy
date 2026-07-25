---
name: convoy-core
description: Framework overview for the Convoy SDLC plugin — module model, pipeline order, skill roster, and workspace conventions. Use when the user asks how Convoy works, what skills exist, or how the convoy/ workspace is laid out.
---

Convoy is an artifact-driven, multi-agent SDLC framework. Every hand-off between agents happens through physical markdown files committed to the repo, not through hidden state — this keeps context grounded and auditable (see `Requirement/v1/03_refined_framework_design.md` for the original design rationale).

## Module model

*   **Context** (`convoy/context/`) — the single source of truth for global domain and architecture knowledge (`domain/`, `architecture/`). Feature-level agents trust this context instead of re-scanning the whole codebase.
*   **Standards** (`convoy/standards/`) — org-editable manuals with `applies_to` frontmatter. See "Standards loading" below.
*   **Skills** (this plugin) — the persona/SOP definitions for every agent, installed once and never edited per-repo.
*   **Features** (`convoy/features/<slug>/`) — one isolated workspace per feature, containing the registry and all pipeline artifacts.

## Pipeline order (per feature)

`convoy-requirement-analysis` → `convoy-architect` → `convoy-systems-analyst` → `convoy-coder` → `convoy-manual-tester`

Each step reads `convoy/features/<slug>/00_feature_registry.md`, resolves its `Execution_Mode`/`Lifecycle_State` via `references/registry_state_determination.md` in this skill, and HALTs for human sign-off before writing its artifact. State machine, HALT gates, and registry mechanics are unchanged from the source framework — this plugin only repackages them.

## Full skill roster

*   **Context maintenance:** `convoy-domain-expert`, `convoy-technical-analyst`
*   **Tactical pipeline:** `convoy-requirement-analysis`, `convoy-architect`, `convoy-systems-analyst`, `convoy-coder`, `convoy-manual-tester`
*   **Setup:** `convoy-init`

## Workspace path conventions

| You'll see this in a skill | It means |
|---|---|
| `convoy/context/domain/`, `convoy/context/architecture/` | Global core context, maintained by the context agents |
| `convoy/standards/` | Org-editable standards (see below) |
| `convoy/features/<slug>/` | One feature's isolated workspace and registry |

Feature-artifact file names (`00_feature_registry.md`, `01_technical_spec.md`, `02_implementation_plan.md`, `03_behavioral_flow.md`, `04_task.md`, `04_coder_walkthrough.md`, `05_test_cases.md`, `05_test_cases.csv`, `06_defect_report_[ID].md`) and registry persona strings (`01_Requirement_Analysis`, `02_Architect`, …) are unchanged from the source framework — state-resolution logic depends on these exact names.

## Standards loading

Every skill in this plugin, before executing its SOP, lists `convoy/standards/` recursively, reads each file's frontmatter, and loads the full content of any file whose `applies_to` includes its own skill name or `all`. This means teams customize agent behavior by editing files in `convoy/standards/` — never by editing installed skill files. If `convoy/standards/` doesn't exist yet, the skill halts and asks you to run `convoy-init`.
