if command -v zoxide >/dev/null 2>&1; then
    export _ZO_ECHO=1
    export _ZO_EXCLUDE_DIRS="$HOME/.cache/*:/tmp/*"
    export _ZO_FZF_OPTS="$FZF_DEFAULT_OPTS --select-1 --exit-0 --bind 'bspace:backward-delete-char/eof' --preview 'eza --tree --level=1 --icons {2} 2>/dev/null || ls -CF {2}'"
    eval "$(zoxide init zsh --hook prompt)"
    alias cd='z'
fi
