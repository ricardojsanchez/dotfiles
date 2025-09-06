# ~/.config/bash/aliases.d/core.bash
alias ll='ls -la'
alias gs='git status'
alias ga='git add -A'
alias gc='git commit'
alias gp='git push'
alias gl='git pull --rebase --autostash'

alias brc='vim ~/.config/bash/bashrc'
alias zrc='vim ~/.config/zsh/zshrc'
alias vrc='vim ~/.config/vim/vimrc'
alias trc='vim ~/.config/tmux/tmux.conf'
alias chez='vim ~/.config/chezmoi/chezmoi.toml'

# helper aliases
alias dot-push='$HOME/.dotfiles/scripts/push.sh'
alias dot-update='$HOME/.dotfiles/scripts/update.sh'

# brew helpers
alias brewup='brew update && brew upgrade && brew cleanup'

# cloud CLIs
alias gproj='gcloud config get-value project'
alias gsetproj='gcloud config set project'
alias aprofile='aws configure list-profiles'
