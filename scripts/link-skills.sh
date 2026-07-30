#!/usr/bin/env bash
set -euo pipefail

# Dev helper for maintainers of this repo.
#
# Symlinks every skill under skills/ into the local skill directories used by
# each agent harness:
#   ~/.claude/skills  — Claude Code
#   ~/.agents/skills  — Codex and other Agent Skills-compatible harnesses
# Because each entry is a symlink into this repo, `git pull` keeps the installed
# skills current. Re-run after adding, removing, or renaming a skill.
#
# Pass --dry-run to see what it would do without touching anything.

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DESTS=("$HOME/.claude/skills" "$HOME/.agents/skills")

names=()
srcs=()
while IFS= read -r -d '' skill_md; do
  src="$(dirname "$skill_md")"
  names+=("$(basename "$src")")
  srcs+=("$src")
done < <(find "$REPO/skills" -name SKILL.md \
  -not -path '*/node_modules/*' \
  -not -path '*/in-progress/*' \
  -not -path '*/deprecated/*' -print0)

if [ "${#names[@]}" -eq 0 ]; then
  echo "no skills found under $REPO/skills" >&2
  exit 1
fi

for DEST in "${DESTS[@]}"; do
  # A $DEST that is itself a symlink into this repo would make us write the
  # per-skill links back into the working copy. Bail out instead.
  if [ -L "$DEST" ]; then
    resolved="$(cd "$(dirname "$DEST")" && cd "$(readlink "$DEST")" && pwd)"
    case "$resolved" in
      "$REPO"|"$REPO"/*)
        echo "error: $DEST is a symlink into this repo ($resolved)." >&2
        echo "Remove it (rm \"$DEST\") and re-run." >&2
        exit 1
        ;;
    esac
  fi

  [ "$DRY_RUN" -eq 1 ] || mkdir -p "$DEST"

  for i in "${!names[@]}"; do
    name="${names[$i]}"
    src="${srcs[$i]}"
    target="$DEST/$name"

    if [ "$DRY_RUN" -eq 1 ]; then
      echo "would link $name -> $src ($DEST)"
      continue
    fi

    # Replace a real directory only after stashing it, so an unversioned local
    # copy of the skill is never destroyed silently.
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      backup="$target.bak"
      rm -rf "$backup"
      mv "$target" "$backup"
      echo "backed up existing $target -> $backup"
    fi

    ln -sfn "$src" "$target"
    echo "linked $name -> $src ($DEST)"
  done
done
