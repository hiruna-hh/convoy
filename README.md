# Convoy

Convoy is an artifact-driven, multi-agent SDLC framework for Claude Code. Every hand-off between agents happens through physical markdown files committed to your repo — never through hidden state — so the pipeline stays auditable and every step is gated by an explicit human sign-off.

## Install

### Plugin installation

```
/plugin marketplace add hiruna-hh/convoy
/plugin install convoy
```

### Fallback installer script

If you don't have marketplace access, run the fallback installer instead. It clones this repo into a temporary folder, vendors the skills into your target project's `.claude/skills/`, then cleans up — no manual clone or cleanup needed. Replace the `--repo` path with your project's path before running.

`setup.sh` is a bash script, so on Windows it needs Git Bash (ships with Git for Windows) even when launched from PowerShell or cmd.

#### PowerShell

```powershell
$tmp = Join-Path $env:TEMP ([guid]::NewGuid())
git clone --quiet https://github.com/hiruna-hh/convoy $tmp
bash "$tmp/setup.sh" --repo "C:\path\to\your\project"
Remove-Item -Recurse -Force $tmp
```

#### cmd.exe

```cmd
set "CONVOY_TMP=%TEMP%\convoy-install-%RANDOM%"
git clone --quiet https://github.com/hiruna-hh/convoy "%CONVOY_TMP%"
bash "%CONVOY_TMP%\setup.sh" --repo "C:\path\to\your\project"
rmdir /s /q "%CONVOY_TMP%"
```

#### Git Bash / macOS / Linux

```bash
tmp=$(mktemp -d)
git clone --quiet https://github.com/hiruna-hh/convoy "$tmp"
"$tmp/setup.sh" --repo "/path/to/your/project"
rm -rf "$tmp"
```

## Quickstart

1. In your target repository, run the `convoy-init` skill. This scaffolds the `convoy/` workspace, seeds `convoy/standards/` with the default organizational standards, and appends a short Convoy block to your `CLAUDE.md`.
2. If you're pointing Convoy at an existing codebase, run `convoy-domain-expert` and `convoy-technical-analyst` to build the initial global context (`convoy/context/domain/`, `convoy/context/architecture/`).
3. Run `convoy-init` again to create your first feature workspace under `convoy/features/<slug>/`.
4. Run the pipeline in order (see below), answering each agent's clarifying questions at its HALT points.

## The `convoy/` workspace

```
convoy/
├── .convoy.json        # framework metadata written by convoy-init
├── context/             # global domain and architecture knowledge
├── standards/            # your org's editable standards (see below)
└── features/
    └── <slug>/
        ├── 00_feature_registry.md
        ├── 00_app_description.md
        └── ...pipeline artifacts
```

## Pipeline

`convoy-requirement-analysis` → `convoy-architect` → `convoy-systems-analyst` → `convoy-coder` → `convoy-manual-tester`

Each step reads the feature's registry to resolve what work is pending, writes its artifact only after you approve it, and updates the registry before handing off. The pipeline also supports change requests and defect-resolution loops re-entering at the right stage — see each skill's own documentation for details.

## Skill index

| Skill | Purpose |
|---|---|
| `convoy-init` | Scaffold the `convoy/` workspace, or create a new feature |
| `convoy-domain-expert` | Build/refresh global domain context (glossary, personas, business rules) |
| `convoy-technical-analyst` | Build/refresh global architecture context (tech stack, schemas, system diagram) |
| `convoy-requirement-analysis` | Turn an app description into a technical spec |
| `convoy-architect` | Turn a technical spec into an implementation plan (and API contract, if needed) |
| `convoy-systems-analyst` | Map the implementation plan into an end-to-end behavioral flow |
| `convoy-coder` | Implement the plan, task by task |
| `convoy-manual-tester` | Produce a manual test suite and a QMetry-ready CSV export |

## Customizing agent behavior

Convoy never asks you to edit an installed skill. Instead, every skill loads `convoy/standards/` before it runs: it lists every file in that directory, checks each file's `applies_to` frontmatter, and treats any file that names its own skill (or `all`) as a binding organizational manual for that session. Drop a new file in `convoy/standards/` with the right `applies_to` value and every matching agent picks it up on its next run — no framework file ever needs to change.

Convoy ships default standards for known gaps (e.g. `qmetry_import_rules.md`, `test_case_formatting.md`) plus a handful of stub standards for things every org customizes differently (coding style, architectural conventions, story-mapping conventions). Look for the "ORGANIZATIONAL STUB" banner in `convoy/standards/` after running `convoy-init` and fill those in.
