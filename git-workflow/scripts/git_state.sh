#!/usr/bin/env bash
# Prints a compact git state summary for the git-workflow skill.
# Silent outside git repositories. Read-only: never changes the repository.
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

branch=$(git branch --show-current 2>/dev/null)
dirty=$(git status --porcelain 2>/dev/null)
has_dev=$(git show-ref --verify --quiet refs/heads/dev && echo yes || echo no)

echo "[git-workflow] This repository follows the git-workflow skill: load it before any git operation."
echo "[git-workflow] branch: ${branch:-DETACHED HEAD} | dev exists: $has_dev"

if [ -n "$dirty" ]; then
  echo "[git-workflow] UNCOMMITTED CHANGES ($(echo "$dirty" | wc -l) files):"
  echo "$dirty" | head -15
fi

case "$branch" in
  feature/*|bugfix/*)
    ahead=$( [ "$has_dev" = yes ] && git rev-list --count dev.."$branch" 2>/dev/null || echo "?")
    echo "[git-workflow] On work branch with $ahead commit(s) not in dev."
    ;;
esac

if [ -n "$dirty" ] || [[ "$branch" == feature/* || "$branch" == bugfix/* ]]; then
  echo "[git-workflow] If this prompt starts a NEW task: ask the up-front question (commit? A/B/C) as your very first response, before any research or tool use."
fi
