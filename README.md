# Dotfiles (chezmoi) — macOS Developer Setup

This repository contains the source of truth for my macOS developer environment, managed with **chezmoi** and installed with **Homebrew**.

## Goals
- One-command bootstrap for new Mac (M-series).
- XDG Base Directory layout (`~/.config`).
- zsh (default) + bash (scripting), shared env in `~/.profile`.
- Secrets via 1Password (CLI + SSH agent).
- Python (pyenv) and Go.
- Cloud CLIs: gcloud, aws, oci.
- Minimal files in `$HOME`; most config under `~/.config`.

### Command Line Tools (CLT) troubleshooting

On a brand-new Mac (including Apple Silicon like M4), running:

```bash
xcode-select --install
```

may just print `install requested` without showing a GUI installer.

**If that happens, install CLT manually via softwareupdate:**

1. List available updates and find the exact version string:
   ```bash
   softwareupdate -l | grep -i 'Command Line Tools'
   ```

2. Install it (replace `<VERSION>` with the string from above, e.g., `15.3`):
   ```bash
   sudo softwareupdate -i 'Command Line Tools for Xcode-<VERSION>'
   ```

3. Point `xcode-select` to the installed tools:
   ```bash
   sudo xcode-select --switch /Library/Developer/CommandLineTools
   ```

4. Verify installation:
   ```bash
   xcode-select -p
   git --version
   clang --version
   ```

If you have the full Xcode app, switch instead:
```bash
sudo xcode-select --switch /Applications/Xcode.app
sudo xcodebuild -license accept
```

## Install on a brand-new Mac

### Seed your repo (first time only)

```bash
# Inside the unzipped starter:
cd <unzipped>/.dotfiles

# Initialize repo locally
git init
git branch -M main
git remote add origin git@github.com:<YOUR_GITHUB_USERNAME>/dotfiles.git

# Set your identity for THIS REPO ONLY (per-repo):
git config user.name "Your Full Name"
git config user.email "your.email@example.com"

# First commit and push (sets upstream)
git add -A
git commit -m "Initial dotfiles"
git push -u origin main
```

> If you see `fatal: The current branch main has no upstream branch`, re-run the final line with `-u`:
>
> ```bash
> git push -u origin main
> ```

### Run the bootstrap

From the unzipped folder (sibling of `.dotfiles`):
```bash
chmod +x ./bootstrap.sh
./bootstrap.sh <YOUR_GITHUB_USERNAME> [dotfiles]
```

## Post-install steps

### 1Password & SSH agent
- Install 1Password app (via Brewfile), open it, sign in.
- Enable **Developer → Use SSH agent** in 1Password preferences.
- In terminal:
  ```bash
  op signin
  ```

### GitHub
```bash
gh auth login     # choose SSH, browser flow
```

### Python (pyenv)
```bash
pyenv install 3.12.5      # or your preferred version
pyenv global 3.12.5
```

### Go
- `GOPATH` is set to `~/.local/share/go` in `.zshenv`.
- Confirm:
  ```bash
  go version
  ```

### Cloud CLIs
```bash
gcloud init
aws configure sso     # or 'aws configure'
oci session authenticate   # or 'oci setup config'
```

## Shell model

- **`~/.profile`**: shared env, sources correct shell rc.
- **zsh**: configs under `~/.config/zsh/`; shim `~/.zshrc` just sources it.
- **bash**: configs under `~/.config/bash/`; shim `~/.bashrc` just sources it.

Edit shortcuts:
```bash
zrc   # edit zshrc
brc   # edit bashrc
vrc   # edit vimrc
trc   # edit tmux.conf
chez  # edit chezmoi config
dot-push   # commit & push changes
dot-update # pull & apply changes
```

## iTerm2 preferences (optional)
You can store preferences under `~/.config/iterm2` and point iTerm2 to that folder:
```bash
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$HOME/.config/iterm2"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
```

## Updating & syncing

- Make changes with `chezmoi edit <file>` or edit files inside `~/.dotfiles/`.
- Push from any machine:
  ```bash
  ~/.dotfiles/scripts/push.sh
  ```
- Pull & apply on a second machine:
  ```bash
  ~/.dotfiles/scripts/update.sh
  ```

## Secrets policy
- **Never commit secrets** to this repo.
- Use the 1Password CLI in templates, e.g.:
  ```
  {{ (includeSecret "op://MyVault/MyItem/token") }}
  ```

## Structure (chezmoi source)
```
.dotfiles/
  Brewfile
  README.md
  scripts/
    push.sh
    update.sh
  dot_profile
  dot_zshenv
  dot_zprofile
  dot_zshrc
  dot_bashrc
  dot_config/
    bash/bashrc
    bash/aliases.d/core.bash
    zsh/zshrc
    zsh/aliases.d/core.zsh
    git/config
    vim/vimrc
    tmux/tmux.conf
  private_dot_ssh/
    config.tmpl
  .chezmoiignore
```
