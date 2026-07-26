# Changelog (v2 build)

## 0.1.1
- Renamed the `convoy/.convoy.json` workspace marker's `generation` key to `framework_line`.
- Fixed the fallback installer path in `README.md` (`./setup.sh`, not `./convoy-plugin/setup.sh`).

## 0.1.0
- Initial packaging of the v2 agent roster as a Claude Code plugin: context maintenance plus the registry-driven tactical pipeline with change-request and defect-resolution loops.
- Standards layer inverted: agents load `convoy/standards/` by `applies_to` frontmatter instead of hardcoded file references.
- Workspace paths renamed: `1_global_core_context` → `convoy/context`, `2_agent_skills` → `convoy/standards`, `4_requirement_workspace` → `convoy/features`.

## 0.1.2
- Restructured the README's Install section: separate marketplace-install and fallback-installer subsections, with ready-to-run PowerShell, cmd.exe, and Git Bash/macOS/Linux scripts