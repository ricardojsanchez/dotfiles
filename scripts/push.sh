#!/usr/bin/env bash
set -euo pipefail

# Commit & push changes from the ~/.dotfiles repo.
cd "${HOME}/.dotfiles"

git add -A
git commit -m "${1:-Update dotfiles}" || true

current_branch="$(git rev-parse --abbrev-ref HEAD)"
# Detect if upstream is set; if not, set it on first push
if git rev-parse --abbrev-ref --symbolic-full-name "@{u}" >/dev/null 2>&1; then
  git push
else
  git push -u origin "${current_branch}"
fi

echo "✅ Pushed to $(git remote get-url origin) on branch ${current_branch}"
