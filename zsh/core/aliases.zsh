alias sudo='sudo '
alias shutdown='sudo shutdown now'
alias restart='sudo reboot'

alias bigf='find / -xdev -type f -size +500M'

alias config='cd "${XDG_CONFIG_HOME}"'
alias zconf='${EDITOR:-vim} "$ZDOTDIR/.zshrc"'
alias zreload='source "$ZDOTDIR/.zshrc"'

alias xclass='xprop | grep WM_CLASS'

alias d='dirs -v'
for index in {1..9}; do
    alias "$index"="cd +${index} >/dev/null"
done
unset index

if command -v eza >/dev/null 2>&1; then
    alias ls='eza -a --icons --group-directories-first'
    alias lsr='eza -a --icons --group-directories-first --recurse'
    alias lsn='eza -1a --icons=never --group-directories-first'
    alias lsnr='eza -1a --icons=never --group-directories-first --recurse'
    alias ll='eza -lh --icons --group-directories-first'
    alias llr='eza -lh --icons --group-directories-first --recurse'
    alias la='eza -lhaUm --icons --group-directories-first --git-repos-no-status'
    alias lar='eza -lhaUm --icons --group-directories-first --git-repos-no-status --recurse'
    alias l='eza -lhaUm --icons --group-directories-first --git-repos-no-status'
    alias lr='eza -lhaUm --icons --group-directories-first --git-repos-no-status --recurse'
    alias lg='eza -lhaUm --icons --group-directories-first --git'
    alias lgr='eza -lhaUm --icons --group-directories-first --git --recurse'
fi

alias ..='cd ..'
alias ...='cd ../..'

alias history='history -t "%Y-%m-%d %T"'

if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never --style=plain'
fi

alias grep='grep -i --color=auto'

alias tarc='tar -czvf'
alias tarx='tar -xzvf'

alias pip='python3 -m pip'
alias pip3='python3 -m pip'
alias activate='. .venv/bin/activate'

command -v mbake >/dev/null 2>&1 && alias bake='mbake'

case "$OSTYPE" in
darwin*)
    alias clip='pbcopy'
    ;;
linux*)
    if command -v wl-copy >/dev/null 2>&1; then
        alias clip='wl-copy'
    elif command -v xclip >/dev/null 2>&1; then
        alias clip='xclip -selection clipboard'
    fi

    if command -v systemctl >/dev/null 2>&1; then
        alias suspend='systemctl suspend'
    elif command -v pm-suspend >/dev/null 2>&1; then
        alias suspend='sudo pm-suspend'
    fi
    ;;
esac

alias dust='du -sh ./*(N) | sort -hr'
alias time='/usr/bin/time'
alias calc='noglob calcul'
alias batl='bat --paging=never -l log'

command -v fc-cache >/dev/null 2>&1 && alias fonts='fc-cache -f -v'
command -v wifi-menu >/dev/null 2>&1 && alias wifi='sudo wifi-menu -o'
command -v netstat >/dev/null 2>&1 && alias port='netstat -tulpn | grep'

alias vi='vim'

# ──────────────────────────────────────────────
# Git — Status & Info
# ──────────────────────────────────────────────
alias gs='git status'
alias gss='git status -s'
alias gb='git branch'
alias gblog="git for-each-ref --sort=committerdate refs/heads/ --format='%(HEAD) %(color:red)%(refname:short)%(color:reset) - %(color:yellow)%(objectname:short)%(color:reset) - %(contents:subject) - %(authorname) (%(color:blue)%(committerdate:relative)%(color:reset))'"
alias gcount='git --no-pager shortlog -sn'
alias gpraise='git --no-pager blame'

# ──────────────────────────────────────────────
# Git — Log & Diff
# ──────────────────────────────────────────────
alias gd='git --no-pager diff'
# gdo: diff against origin/<current branch> — defined in functions.zsh
alias gsh='git --no-pager show'
alias gl='git --no-pager show --stat'
alias gls='git --no-pager log --oneline -10'
alias gla='git --no-pager log --oneline'
alias gl5='git --no-pager log --oneline -5'
alias gll='git --no-pager log --format="%C(yellow)%h%Creset %C(blue)%ad%Creset %s %C(green)(%an)%Creset" --date=short'
alias glol='git --no-pager log --graph --abbrev-commit --oneline --decorate'
alias gdif='git diff --no-index'

# ──────────────────────────────────────────────
# Git — Stage & Commit
# ──────────────────────────────────────────────
alias ga='git add'
alias gaa='git add .'
alias gc='git commit'
alias gcm='git commit -m'
alias gac='git add . && git commit'
alias gacm='git add . && git commit -m'
# gca / gcae: amend — defined in functions.zsh (guard against default branch)
# gaca / gacae: stage everything and amend — defined in functions.zsh (guard against default branch)

# ──────────────────────────────────────────────
# Git — Push & Tags
# ──────────────────────────────────────────────
alias gp='git push'
alias gpo='git push origin'
# gpf / gps / gpofn: force-push current branch — defined in functions.zsh (guard against default branch)
alias gpt='git push --tags'
alias gtd='git tag --delete'

# ──────────────────────────────────────────────
# Git — Fetch, Pull & Sync
# ──────────────────────────────────────────────
alias gf='git fetch --all --prune'
alias gpl='git pull origin'
# grb: pull --rebase current branch from origin — defined in functions.zsh
alias gsub='git submodule update --remote'
# gre: switch to default branch, sync, clean — defined in functions.zsh

# ──────────────────────────────────────────────
# Git — Checkout & Branches
# ──────────────────────────────────────────────
alias gco='git checkout'
alias gcob='git checkout -b'
# gcod: checkout default branch — defined in functions.zsh
alias gbd='git branch -d'
alias gbD='git branch -D'
# gclean: delete merged branches — defined in functions.zsh
alias gcl='git clean-all'

# ──────────────────────────────────────────────
# Git — Stash
# ──────────────────────────────────────────────
alias gst='git stash'
alias gstp='git stash pop'
alias gstl='git --no-pager stash list'
alias gstd='git stash drop'
alias gsts='git stash show --text' # show stash diff without pager

# ──────────────────────────────────────────────
# Git — Rebase
# ──────────────────────────────────────────────
# grod: rebase onto origin/<default> — defined in functions.zsh
# gri: interactive rebase — defined in functions.zsh (guard against default branch)
alias grbc='git rebase --continue'
alias grba='git rebase --abort'
alias grbs='git rebase --skip'

# ──────────────────────────────────────────────
# Git — Reset
# ──────────────────────────────────────────────
# grsh / grhh: reset HEAD~1 — defined in functions.zsh (guard against default branch)
alias grsta='git restore --staged' # unstage a file (git restore --staged <file>)

# ──────────────────────────────────────────────
# Git — Cherry-pick
# ──────────────────────────────────────────────
alias gcp='git cherry-pick'
alias gcpc='git cherry-pick --continue'
alias gcpa='git cherry-pick --abort'

command -v git-jump >/dev/null 2>&1 && alias gj='git-jump'

alias tmuxk='tmux kill-session -t'
alias tmuxa='tmux attach -t'
alias tmuxl='tmux list-sessions'

command -v awsume >/dev/null 2>&1 && alias awsume=". awsume"

alias dockls="docker container ls | awk 'NR > 1 {print \$NF}'"
alias dockstats='docker stats $(docker ps -q)'
alias dockimg='docker images'
alias dockprune='docker system prune -a'
alias dockceu='docker-compose run --rm -u $(id -u):$(id -g)'
alias dockce='docker-compose run --rm'
alias docker-compose-dev='docker-compose -f docker-compose-dev.yml'
alias dclean="docker system df && echo && docker system prune --force && docker image prune -a --force && docker builder prune --force && echo && docker system df"

alias dev='cd "$HOME/dev"'
alias doc='cd "$HOME/Documents"'
alias dow='cd "$HOME/Downloads"'
alias dot='cd "$HOME/.dotfiles"'

# INDIGO
if [[ -r "$HOME/bin/indigo/indigo.sh" ]]; then
    alias indigo=". $HOME/bin/indigo/indigo.sh"
    alias i='indigo'
elif [[ -d "$HOME/dev/indigo" ]]; then
    # alias i='cd "$HOME/dev/indigo"'
    alias i='goto_indigo_workspace'
fi
[[ -r "$HOME/bin/indigo/test/captive.sh" ]] && alias captive=". $HOME/bin/indigo/test/captive.sh"

if command -v kiro-cli >/dev/null 2>&1; then
    alias kc='kiro-cli'
    alias kc3='kiro-cli --v3'
    alias indigo_agent='kiro-cli chat --agent indigo'
fi

alias kdev='kitty --session ~/.config/kitty/sessions/dev.conf'

if [[ -f "$HOME/.local/bin/clean_history.py" ]]; then
    alias clean_history="python3 $HOME/.local/bin/clean_history.py"
fi
