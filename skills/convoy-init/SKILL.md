---
name: convoy-init
description: Initialize a repository for the Convoy SDLC framework, or create a new Convoy feature workspace. Use when the user asks to set up Convoy or start a new Convoy feature.
---

This skill scaffolds the team-owned `convoy/` workspace for this build of the Convoy framework (registry-driven tactical pipeline, no macro planning layer). It never edits itself or any other installed skill — only files inside the user's repository.

## Mode A — Repo Initialization
*(No `convoy/` directory present in the repo.)*

1.  **Confirm repo root.** Verify you are operating at the root of the target git repository.
2.  **Build-match guard.** If `convoy/.convoy.json` already exists and its `framework_line` field does not equal `v2`, HALT and report: *"This repo was initialized with a different Convoy build. A workspace's installed skill set is never silently swapped — reinstall the matching build, or ask a human to plan the switch explicitly."*
3.  **Create the workspace skeleton** (never overwrite existing files or directories — report and skip anything that already exists):
    *   `convoy/context/domain/` (with `.keep`)
    *   `convoy/context/architecture/` (with `.keep`)
    *   `convoy/standards/`
    *   `convoy/features/`
4.  **Seed standards.** Copy every file under this plugin's `templates/org_skills/` into `convoy/standards/`, preserving relative paths. Never overwrite a file that already exists at the destination — skip it and report it.
5.  **Write the manifest.** Create `convoy/.convoy.json`:
    ```json
    { "framework_line": "v2", "framework_version": "<this plugin's VERSION>", "initialized": "<ISO-8601 timestamp>" }
    ```
6.  **Update `CLAUDE.md`.** Create the file at the repo root if it doesn't exist. Insert or replace (idempotently) a block delimited by `<!-- convoy:begin -->` / `<!-- convoy:end -->` containing:
    *   A one-paragraph description of the Convoy framework.
    *   The `convoy/context/`, `convoy/standards/`, `convoy/features/` path conventions.
    *   The tactical pipeline order.
    *   An index of installed skill names.
    If the delimited block already exists, replace only its contents — leave the rest of `CLAUDE.md` untouched.
7.  **Report next steps.** Print a summary and recommend, in order: run `convoy-domain-expert` and `convoy-technical-analyst` to build the initial global context for an existing codebase, then Mode B to create the first feature. Recommend one commit: `chore: initialize convoy workspace`.

## Mode B — Feature Creation
*(`convoy/` already exists.)*

1.  Ask the human for a kebab-case feature slug.
2.  Create `convoy/features/<slug>/`.
3.  Copy this plugin's `templates/workspace/00_feature_registry.md` into the feature folder verbatim (do not modify its content).
4.  Create `00_app_description.md` in the feature folder from `templates/workspace/00_app_description_template.md`. Offer to draft its contents from the human's description of the feature.
5.  Point the human at `convoy-requirement-analysis` as the next step.

## Guardrails
*   Never delete or overwrite existing files.
*   On a partial workspace (some but not all of `convoy/context/`, `convoy/standards/`, `convoy/features/` present), report exactly what already exists and create only what's missing.
*   Re-running Mode A on an already-initialized `v2` workspace is idempotent: it reports what exists, fills in only what's missing, and safely replaces the managed `CLAUDE.md` block without duplicating it.
