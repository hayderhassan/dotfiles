# fzf-tab
[[ -r "$ZSH_PLUGINS/fzf-tab/fzf-tab.plugin.zsh" ]] &&
    source "$ZSH_PLUGINS/fzf-tab/fzf-tab.plugin.zsh"

# Autosuggestions
[[ -r "$ZSH_PLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
    source "$ZSH_PLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh"

ZSH_AUTOSUGGEST_USE_ASYNC=1
ZSH_AUTOSUGGEST_STRATEGY=(history)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=50

# Syntax highlighting - Must be the last thing to be sourced by zshrc
[[ -r "$ZSH_PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
    source "$ZSH_PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
