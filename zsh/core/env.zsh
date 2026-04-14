# Config paths
export EZA_CONFIG_DIR="$XDG_CONFIG_HOME/eza"

# Runtime/data paths
export TMUX_PLUGIN_MANAGER_PATH="${XDG_DATA_HOME}/tmux/plugins"
export TMUX_RESURRECT_DIR="${XDG_STATE_HOME}/tmux/resurrect"

# Pyenv (shell integration — path init is in .zprofile)
if command -v pyenv >/dev/null 2>&1; then
    eval "$(pyenv init - zsh)"
fi

# fnm (Node version manager)
if command -v fnm >/dev/null 2>&1; then
    eval "$(fnm env --use-on-cd --shell zsh)"
fi
