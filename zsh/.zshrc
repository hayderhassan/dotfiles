# Kiro CLI pre block. Keep at the top of this file.
[[ -f "${HOME}/.local/share/kiro-cli/shell/zshrc.pre.zsh" ]] && builtin source "${HOME}/.local/share/kiro-cli/shell/zshrc.pre.zsh"

[[ -r "$ZSH_MODULES/core.zsh" ]] && source "$ZSH_MODULES/core.zsh"
[[ -r "$ZSH_MODULES/completion.zsh" ]] && source "$ZSH_MODULES/completion.zsh"
[[ -r "$ZSH_MODULES/keybinds.zsh" ]] && source "$ZSH_MODULES/keybinds.zsh"
[[ -r "$ZSH_MODULES/tools.zsh" ]] && source "$ZSH_MODULES/tools.zsh"
[[ -r "$ZSH_MODULES/prompt.zsh" ]] && source "$ZSH_MODULES/prompt.zsh"
[[ -r "$ZSH_MODULES/plugins.zsh" ]] && source "$ZSH_MODULES/plugins.zsh"

# Kiro CLI post block. Keep at the bottom of this file.
[[ -f "${HOME}/.local/share/kiro-cli/shell/zshrc.post.zsh" ]] && builtin source "${HOME}/.local/share/kiro-cli/shell/zshrc.post.zsh"
