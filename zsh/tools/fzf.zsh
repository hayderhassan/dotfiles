if command -v fzf >/dev/null 2>&1; then
    if [[ -r /opt/homebrew/opt/fzf/shell/key-bindings.zsh ]]; then
        source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
    elif [[ -r /home/linuxbrew/.linuxbrew/opt/fzf/shell/key-bindings.zsh ]]; then
        source /home/linuxbrew/.linuxbrew/opt/fzf/shell/key-bindings.zsh
    elif [[ -r /usr/local/opt/fzf/shell/key-bindings.zsh ]]; then
        source /usr/local/opt/fzf/shell/key-bindings.zsh
    elif [[ -r "${XDG_DATA_HOME:-$HOME/.local/share}/fzf/key-bindings.zsh" ]]; then
        source "${XDG_DATA_HOME:-$HOME/.local/share}/fzf/key-bindings.zsh"
    fi

    if command -v fd >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git --exclude node_modules'
        export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude node_modules'
    elif command -v rg >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git" --glob "!node_modules"'
        export FZF_ALT_C_COMMAND='find . -type d -not -path "*/.git/*" -not -path "*/node_modules/*"'
    else
        export FZF_DEFAULT_COMMAND='find . -type f -not -path "*/.git/*" -not -path "*/node_modules/*"'
        export FZF_ALT_C_COMMAND='find . -type d -not -path "*/.git/*" -not -path "*/node_modules/*"'
    fi

    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_COMPLETION_DIR_COMMANDS='cd pushd rmdir tree ls'

    FZF_COLORS='bg+:-1,fg:gray,fg+:white,border:black,spinner:0,hl:yellow,header:blue,info:green,pointer:red,marker:blue,prompt:gray,hl+:red'

    export FZF_DEFAULT_OPTS="--height=60% --border=sharp --layout=reverse --color=${FZF_COLORS} --prompt=∷\  --pointer=▶ --marker=⇒"
    export FZF_ALT_C_OPTS="--preview 'eza --all --color=always --icons --group-directories-first {} 2>/dev/null || tree -C {} | head -n 50'"
    export FZF_TMUX_OPTS='-p'

    bindkey '^R' fzf-history-widget 2>/dev/null || true

    bindkey -rM emacs '\ec'
    bindkey -rM vicmd '\ec'
    bindkey -rM viins '\ec'

    zle -N fzf-cd-widget
    bindkey -M emacs '\C-e' fzf-cd-widget
    bindkey -M vicmd '\C-e' fzf-cd-widget
    bindkey -M viins '\C-e' fzf-cd-widget

    _fzf_compgen_path() {
        if command -v fd >/dev/null 2>&1; then
            fd --hidden --follow --exclude .git --exclude node_modules . "$1"
        elif command -v rg >/dev/null 2>&1; then
            rg --files --hidden --follow --glob '!.git' --glob '!node_modules' "$1"
        else
            find "$1" -type f -not -path '*/.git/*' -not -path '*/node_modules/*'
        fi
    }

    _fzf_compgen_dir() {
        if command -v fd >/dev/null 2>&1; then
            fd --type d --hidden --follow --exclude .git --exclude node_modules . "$1"
        else
            find "$1" -type d -not -path '*/.git/*' -not -path '*/node_modules/*'
        fi
    }

    _fzf_comprun() {
        local command=$1
        shift

        case "$command" in
        cd)
            fzf --preview 'eza --all --color=always --icons --group-directories-first {} 2>/dev/null || tree -C {} | head -n 50' "$@"
            ;;
        *)
            fzf "$@"
            ;;
        esac
    }
fi
