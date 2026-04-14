# ~/.zshenv — environment for all zsh invocations
# Keep this file fast & side-effect free.

# XDG
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-${HOME}/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"

# Zsh directories
export ZDOTDIR="${XDG_CONFIG_HOME}/zsh"
export ZSH_MODULES="${ZDOTDIR}/modules"
export ZSH_PLUGINS="${XDG_DATA_HOME}/zsh/plugins"

# PATH
typeset -U path PATH

for dir in \
    "${HOME}/.local/bin" \
    "${HOME}/bin" \
    /usr/local/go/bin \
    "${HOME}/go/bin" \
    "${HOME}/julia-1.11.2/bin" \
    "${HOME}/.luarocks/bin" \
    /opt/homebrew/bin \
    /opt/homebrew/sbin \
    "${HOMEBREW_PREFIX}/bin" \
    "${HOMEBREW_PREFIX}/sbin" \
    /usr/local/bin \
    /usr/local/sbin \
    /Library/TeX/texbin; do
    if [[ -d "${dir}" ]]; then
        path=("${dir}" "${path[@]}")
    fi
done

export PATH

# Python
typeset -TUx PYTHONPATH pythonpath :

# if [[ -d "${HOME}/captive" ]]; then
#     pythonpath=("${HOME}/captive" "${pythonpath[@]}")
# fi

# if [[ -d "${HOME}/dev/robot/resources" ]]; then
#     pythonpath=("${HOME}/dev/robot/resources" "${pythonpath[@]}")
# fi

for dir in \
    "${HOME}/captive" \
    "${HOME}/dev/robot/resources" \
    "${HOME}/dev/indigo/indigo-test" \
    "${HOME}/dev/indigo/indigo-test/resources"; do
    if [[ -d "${dir}" ]]; then
        pythonpath=("${dir}" "${pythonpath[@]}")
    fi
done

# TLS/cert overrides (machine-specific, set in local.zsh)
export UV_NATIVE_TLS=true

# SSH agent
export SSH_AUTH_SOCK_LINK="${HOME}/.ssh/ssh_auth_sock"
export SSH_KEY="${SSH_KEY:-${HOME}/.ssh/id_ed25519}"

# Machine-specific environment (not tracked in git)
[[ -r "${XDG_CONFIG_HOME}/zsh/local.zsh" ]] && source "${XDG_CONFIG_HOME}/zsh/local.zsh"
