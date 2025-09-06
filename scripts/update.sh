#!/usr/bin/env bash
set -euo pipefail

# Pull & apply latest changes from remote dotfiles on this machine.
cd "${HOME}/.dotfiles" || true
if [[ -d "${HOME}/.dotfiles/.git" ]]; then
  git pull --rebase --autostash || true
fi
chezmoi update
chezmoi apply
echo "✅ Updated & applied dotfiles."
