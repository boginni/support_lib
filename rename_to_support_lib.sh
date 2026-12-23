#!/usr/bin/env bash
# Renames ../feature_support_lib to ../support_lib and rewrites every reference.
# Default is a dry run. Pass --apply to change files, --remote after renaming the repo on GitHub.
set -euo pipefail

ROOT=/home/bfranca/StudioProjects
OLD=feature_support_lib
NEW=support_lib
CLAUDE_PROJECTS=$HOME/.claude/projects
OLD_MEM=$CLAUDE_PROJECTS/-home-bfranca-StudioProjects-feature-support-lib
NEW_MEM=$CLAUDE_PROJECTS/-home-bfranca-StudioProjects-support-lib

APPLY=0; REMOTE=0
for a in "$@"; do
  case $a in
    --apply) APPLY=1 ;;
    --remote) REMOTE=1 ;;
    *) echo "unknown option $a" >&2; exit 1 ;;
  esac
done

cd "$ROOT"
[[ -d $OLD && ! -L $OLD ]] || { echo "$OLD is missing or already a symlink" >&2; exit 1; }
[[ ! -e $NEW ]] || { echo "$NEW already exists" >&2; exit 1; }

files() {
  grep -rlI --exclude-dir={.dart_tool,build,.git,node_modules} \
    --exclude=activity.jsonl --exclude='*.jsonl' "$OLD" . \
    | grep -v '/tracker/chats/' || true
}

mapfile -t FILES < <(files)
mapfile -t LOCK_DIRS < <(printf '%s\n' "${FILES[@]}" | grep '/pubspec.lock$' | xargs -r -n1 dirname | sort -u)
mapfile -t MEM_FILES < <(grep -rlI --include='*.md' "$OLD" "$CLAUDE_PROJECTS"/*/memory 2>/dev/null || true)

echo "files to rewrite: ${#FILES[@]}"
echo "pub get in: ${#LOCK_DIRS[@]} dirs"
echo "memory notes to rewrite: ${#MEM_FILES[@]}"
echo "projects with uncommitted work (the rewrite adds to it):"
printf '%s\n' "${FILES[@]}" | sed 's#^\./##' | cut -d/ -f1 | sort -u | while read -r p; do
  n=$( { git -C "$p" status --porcelain 2>/dev/null || true; } | wc -l)
  if [[ $n -gt 0 ]]; then echo "  $p ($n)"; fi
done

if [[ $APPLY -eq 0 ]]; then
  echo; echo "dry run: nothing changed. Run with --apply."
  exit 0
fi

printf '%s\0' "${FILES[@]}" | xargs -0 sed -i "s/$OLD/$NEW/g"

mv "$OLD" "$NEW"
ln -s "$NEW" "$OLD"

if [[ -d $OLD_MEM && ! -e $NEW_MEM ]]; then
  cp -a "$OLD_MEM" "$NEW_MEM"
fi
[[ ${#MEM_FILES[@]} -gt 0 ]] && printf '%s\0' "${MEM_FILES[@]}" | xargs -0 sed -i "s/$OLD/$NEW/g"
[[ -d $NEW_MEM ]] && grep -rlI "$OLD" "$NEW_MEM/memory" 2>/dev/null | xargs -r sed -i "s/$OLD/$NEW/g"

if [[ $REMOTE -eq 1 ]]; then
  git -C "$NEW" remote set-url origin "git@github.com:boginni/$NEW.git"
  git -C "$NEW" ls-remote origin HEAD >/dev/null && echo "remote ok"
fi

FAILED=()
for d in "$NEW" "${LOCK_DIRS[@]}"; do
  if ! (cd "$d" && flutter pub get >/dev/null 2>&1); then FAILED+=("$d"); fi
done

echo
echo "pub get failed in: ${FAILED[*]:-none}"
echo "references left: $(files | grep -cv "^\./$NEW/" || true)"
echo "When all is well: rm $ROOT/$OLD (the symlink), and later $OLD_MEM."
