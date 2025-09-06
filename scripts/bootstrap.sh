#!/usr/bin/env bash
set -euo pipefail

# Bootstrap a brand-new macOS laptop for dotfiles managed by chezmoi.
# Usage:
#   ./bootstrap.sh <github_username> [repo_name]
#
# Notes:
# - Make sure your private GitHub repo already exists and contains the provided .dotfiles contents.
# - Sign in to the Mac App Store BEFORE running this script so Brewfile MAS apps can install.

GITHUB_USER="${1:-}"
REPO_NAME="${2:-dotfiles}"

if [[ -z "${GITHUB_USER}" ]]; then
  echo "Usage: $0 <github_username> [repo_name]"
  exit 1
fi

echo "==> Pre-flight checks"
# 1) Xcode Command Line Tools
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Installing Xcode Command Line Tools..."
  xcode-select --install || true
  echo "Please complete the Xcode CLT installer GUI, then rerun this script."
  exit 1

  echo ""
  echo "If no GUI installer appeared, install CLT manually:"
  echo "  1) List:    softwareupdate -l | grep -i 'Command Line Tools'"
  echo "  2) Install: sudo softwareupdate -i 'Command Line Tools for Xcode-<VERSION>'"
  echo "  3) Switch:  sudo xcode-select --switch /Library/Developer/CommandLineTools"
  echo "  4) Verify:  xcode-select -p && git --version && clang --version"
  echo ""
else
  echo "Xcode Command Line Tools already installed."
fi

# 2) Homebrew
if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Ensure brew in current shell
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

echo "Homebrew: $(brew --version | head -n1)"

# 3) chezmoi
if ! command -v chezmoi >/dev/null 2>&1; then
  echo "Installing chezmoi..."
  brew install chezmoi
fi

# 4) Create chezmoi config pointing to ~/.dotfiles as the source directory
mkdir -p "${HOME}/.config/chezmoi"
CHEZ_TOML="${HOME}/.config/chezmoi/chezmoi.toml"
if [[ ! -f "${CHEZ_TOML}" ]]; then
  cat > "${CHEZ_TOML}" <<'EOF'
# Chezmoi configuration
sourceDir = "~/.dotfiles"
noTTY = false

[git]
# Keep control via helper scripts; leave autoCommit/autoPush false
autoCommit = false
autoPush = false
EOF
  echo "Wrote ${CHEZ_TOML}"
else
  echo "Found existing ${CHEZ_TOML} (leaving as-is)."
fi

# 5) Initialize chezmoi from GitHub via SSH
echo "==> Initializing chezmoi from git@github.com:${GITHUB_USER}/${REPO_NAME}.git"
chezmoi init --ssh "git@github.com:${GITHUB_USER}/${REPO_NAME}.git"
chezmoi apply

# 6) Install all packages from Brewfile
BREWFILE="${HOME}/.dotfiles/Brewfile"
if [[ -f "${BREWFILE}" ]]; then
  echo "==> Installing packages from ${BREWFILE}"
  # Strongly recommend signing into the App Store manually for MAS apps.
  if ! mas account >/dev/null 2>&1; then
    echo "WARNING: You are not signed into the App Store (mas)."
    echo "Brew bundle may fail for MAS apps (e.g., Things, MindNode)."
    echo "Open the App Store app and sign in, then re-run: brew bundle --file=\"${BREWFILE}\""
  fi
  brew bundle --file="${BREWFILE}" || true
else
  echo "WARNING: Brewfile not found at ${BREWFILE}"
fi

# 7) Set zsh as default shell (if not already)
if [[ "${SHELL}" != "/bin/zsh" ]]; then
  echo "==> Setting default shell to zsh"
  chsh -s /bin/zsh || true
fi

cat <<'EONEXT'

✅ Base setup complete.

Next steps (recommended):

1) Sign in to 1Password app and enable "Developer > Use SSH agent" (Preferences).
   - Then sign in in terminal:  `op signin`

2) Authenticate GitHub CLI via SSH:
   - `gh auth login`    (choose SSH, use browser flow)

3) Python via pyenv (choose a specific version):
   - `pyenv install 3.12.5`    # or latest stable
   - `pyenv global 3.12.5`

4) Go environment check:
   - `go version`

5) Cloud CLIs:
   - `gcloud init`
   - `aws configure sso` (or `aws configure`)
   - `oci session authenticate` (or `oci setup config`)

6) Optional iTerm2 settings (see README).

If you update dotfiles, use:
   ~/.dotfiles/push.sh      # commit & push to GitHub
   ~/.dotfiles/update.sh    # pull updates on other machines

EONEXT
