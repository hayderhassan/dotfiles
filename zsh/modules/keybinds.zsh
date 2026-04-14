bindkey -v

# Fix backspace/delete in vi mode
bindkey -M viins '^?' backward-delete-char   # Backspace in insert mode
bindkey -M viins '^H' backward-delete-char   # Ctrl-H in insert mode
bindkey -M viins '^W' backward-kill-word     # Ctrl-W in insert mode
bindkey -M viins '^U' backward-kill-line     # Ctrl-U in insert mode

# Allow backspace past the point where insert mode was entered
zle -A kill-whole-line vi-kill-line
zle -A backward-kill-word vi-backward-kill-word
zle -A backward-delete-char vi-backward-delete-char
