# Kiro CLI pre block. Keep at the top of this file.
[[ -f "${HOME}/.local/share/kiro-cli/shell/zprofile.pre.zsh" ]] && builtin source "${HOME}/.local/share/kiro-cli/shell/zprofile.pre.zsh"

# ~/.config/zsh/.zprofile — login shell only
# Keep minimal: PATH fixes, agents, etc. Move interactive stuff to .zshrc

# SSH agent
start_ssh_agent() {
    if [[ -S "$SSH_AUTH_SOCK_LINK" ]]; then
        export SSH_AUTH_SOCK="$SSH_AUTH_SOCK_LINK"

        if ssh-add -l >/dev/null 2>&1; then
            return
        fi
    fi

    eval "$(ssh-agent -s)" >/dev/null
    ln -sf "$SSH_AUTH_SOCK" "$SSH_AUTH_SOCK_LINK"
    export SSH_AUTH_SOCK="$SSH_AUTH_SOCK_LINK"
}

load_ssh_key() {
    ssh-add -l >/dev/null 2>&1 && return
    [[ -r "$SSH_KEY" ]] || return

    ssh-add "$SSH_KEY"
}

if [[ "$OSTYPE" == linux* ]]; then
    start_ssh_agent
    load_ssh_key
fi

# Homebrew
if command -v brew >/dev/null 2>&1; then
    eval "$(brew shellenv)"
fi

# User paths
path=(
    "$HOME/.local/bin"
    "$HOME/bin"
    $path
)

# Coreutils (macOS only)
if [[ -n "${HOMEBREW_PREFIX:-}" ]] && [[ -d "${HOMEBREW_PREFIX}/opt/coreutils/libexec/gnubin" ]]; then
    path=(
        "${HOMEBREW_PREFIX}/opt/coreutils/libexec/gnubin"
        $path
    )
fi

# Pyenv
export PYENV_ROOT="$HOME/.pyenv"

if [[ -d "$PYENV_ROOT/bin" ]]; then
    path=(
        "$PYENV_ROOT/bin"
        $path
    )
fi

if command -v pyenv >/dev/null 2>&1; then
    eval "$(pyenv init --path)"
fi

# Rust/rustup must win over Homebrew Rust.
if [[ -d "${HOME}/.cargo/bin" ]]; then
    path=(
        "${HOME}/.cargo/bin"
        $path
    )
fi

# Deduplicate after final ordering.
typeset -U path PATH

export PATH

# Kiro CLI post block. Keep at the bottom of this file.
[[ -f "${HOME}/.local/share/kiro-cli/shell/zprofile.post.zsh" ]] && builtin source "${HOME}/.local/share/kiro-cli/shell/zprofile.post.zsh"
