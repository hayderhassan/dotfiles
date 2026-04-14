autoload -Uz compinit
_comp_options+=(globdots) # With hidden files

# Cache compinit to speed up startup and avoid compaudit prompts.
ZSH_COMPDUMP="${XDG_CACHE_HOME}/zsh/.zcompdump"
[[ -d "${ZSH_COMPDUMP:h}" ]] || mkdir -p "${ZSH_COMPDUMP:h}"

# Docker CLI completions
if [[ -d "/Users/hayder/.docker/completions" ]]; then
    fpath=(/Users/hayder/.docker/completions $fpath)
fi

# -C: skip rehash if mtime unchanged; -d: use custom dump path
compinit -C -d "$ZSH_COMPDUMP"

# Ensure complist module is available for menu select UIs
zmodload -i zsh/complist
