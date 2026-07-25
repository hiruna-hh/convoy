#!/usr/bin/env bash
# Convoy fallback / maintainer installer.
#
# Vendors this repo's skills/ at a given git ref into a target's
# .claude/skills/ directory, one folder per skill, as a skills-directory
# Claude Code plugin. Use this when marketplace access isn't available, or
# when you deliberately want to run a specific ref regardless of what's
# currently pinned in the marketplace.
#
# Usage:
#   ./setup.sh [--repo <path>] [--ref <tag|branch>]
#
# Defaults: --ref is whatever .claude-plugin/marketplace.json currently
# pins the convoy plugin to. Without --repo, skills install to
# ~/.claude/skills/; with --repo <path>, they install to
# <path>/.claude/skills/ instead.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONVOY_REPO_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel)"
MARKETPLACE_JSON="$CONVOY_REPO_ROOT/.claude-plugin/marketplace.json"

default_ref() {
  if command -v jq >/dev/null 2>&1; then
    jq -r '.plugins[0].source.ref' "$MARKETPLACE_JSON"
  else
    grep -o '"ref"[[:space:]]*:[[:space:]]*"[^"]*"' "$MARKETPLACE_JSON" \
      | head -1 \
      | sed -E 's/.*"ref"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/'
  fi
}

REPO=""
REF="$(default_ref)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      REPO="$2"; shift 2 ;;
    --ref)
      REF="$2"; shift 2 ;;
    -h|--help)
      sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1 ;;
  esac
done

if [[ -n "$REPO" ]]; then
  if [[ ! -d "$REPO/.git" ]]; then
    echo "error: '$REPO' does not look like a git repository root (no .git found)" >&2
    exit 1
  fi
  DEST_ROOT="$REPO/.claude/skills"
else
  DEST_ROOT="$HOME/.claude/skills"
fi

SHA="$(git -C "$CONVOY_REPO_ROOT" rev-parse --verify "$REF^{commit}" 2>/dev/null)" || {
  echo "error: ref '$REF' not found in $CONVOY_REPO_ROOT" >&2
  exit 1
}

WORKTREE="$(mktemp -d)"
cleanup() {
  git -C "$CONVOY_REPO_ROOT" worktree remove --force "$WORKTREE" >/dev/null 2>&1 || true
}
trap cleanup EXIT

git -C "$CONVOY_REPO_ROOT" worktree add --detach --quiet "$WORKTREE" "$SHA"

SOURCE_SKILLS="$WORKTREE/skills"
if [[ ! -d "$SOURCE_SKILLS" ]]; then
  echo "error: no skills/ found at ref '$REF' ($SHA)" >&2
  exit 1
fi

MARKER="$DEST_ROOT/.convoy-installed"

if [[ -f "$MARKER" ]]; then
  EXISTING_REF="$(sed -n 's/^ref=//p' "$MARKER")"
  EXISTING_SKILLS="$(sed -n 's/^skills=//p' "$MARKER")"
  if [[ "$EXISTING_REF" != "$REF" ]]; then
    echo "An existing Convoy install (ref $EXISTING_REF) was found at $DEST_ROOT."
    read -r -p "Replace it with ref $REF? [y/N] " CONFIRM
    if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
      echo "Aborted. Left the existing ref $EXISTING_REF install untouched."
      exit 1
    fi
  else
    echo "Convoy ref $REF is already installed at $DEST_ROOT — reinstalling (idempotent)."
  fi
  IFS=',' read -r -a OLD_SKILL_ARR <<< "$EXISTING_SKILLS"
  for skill in "${OLD_SKILL_ARR[@]}"; do
    [[ -n "$skill" ]] && rm -rf "$DEST_ROOT/$skill"
  done
fi

mkdir -p "$DEST_ROOT"
NEW_SKILLS=""
for skill_dir in "$SOURCE_SKILLS"/*/; do
  skill="$(basename "$skill_dir")"
  rm -rf "$DEST_ROOT/$skill"
  cp -R "$skill_dir" "$DEST_ROOT/$skill"
  NEW_SKILLS="${NEW_SKILLS:+$NEW_SKILLS,}$skill"
done

{
  echo "ref=$REF"
  echo "sha=$SHA"
  echo "skills=$NEW_SKILLS"
} > "$MARKER"

echo ""
echo "Convoy ($REF @ ${SHA:0:12}) installed to $DEST_ROOT"
echo "Next: open Claude Code and run the convoy-init skill to scaffold the convoy/ workspace."
