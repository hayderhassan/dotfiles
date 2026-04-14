#!/bin/sh

install_zsh_plugins() {
    plugins_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"
    mkdir -p "$plugins_dir"

    clone_or_update_plugin "https://github.com/zsh-users/zsh-autosuggestions.git" \
        "$plugins_dir/zsh-autosuggestions"

    clone_or_update_plugin "https://github.com/zsh-users/zsh-syntax-highlighting.git" \
        "$plugins_dir/zsh-syntax-highlighting"

    clone_or_update_plugin "https://github.com/Aloxaf/fzf-tab.git" \
        "$plugins_dir/fzf-tab"

    clone_or_update_plugin "https://github.com/romkatv/gitstatus.git" \
        "$plugins_dir/gitstatus"
}

clone_or_update_plugin() {
    repo_url=$1
    dest=$2

    if [ -d "$dest/.git" ]; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would update plugin $dest"
        else
            git -C "$dest" pull --ff-only
        fi
    elif [ -e "$dest" ]; then
        log "Plugin path exists but is not a git repo: $dest"
        exit 1
    else
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would clone $repo_url -> $dest"
        else
            git clone --depth 1 "$repo_url" "$dest"
        fi
    fi
}

ensure_zsh_history() {
    history_dir="${XDG_STATE_HOME:-$HOME/.local/state}/zsh"
    history_file="${history_dir}/history"
    legacy_history_file="${HOME}/.zsh_history"
    migrated_marker="${history_dir}/.legacy_history_migrated"

    mkdir -p "$history_dir"

    [ -f "$legacy_history_file" ] || return 0
    [ -f "$migrated_marker" ] && return 0

    if [ "$DRY_RUN" = "1" ]; then
        if [ ! -s "$history_file" ]; then
            log "[dry-run] Would copy legacy history to $history_file"
        else
            log "[dry-run] Would append missing legacy history lines to $history_file"
        fi
        return 0
    fi

    touch "$history_file"

    if [ ! -s "$history_file" ]; then
        cp "$legacy_history_file" "$history_file"
        log "Copied legacy history to $history_file"
    else
        awk '
            NR == FNR {
                seen[$0] = 1
                next
            }
            !seen[$0]
        ' "$history_file" "$legacy_history_file" >>"$history_file"

        log "Appended missing legacy history lines to $history_file"
    fi

    : >"$migrated_marker"
}

compile_zsh_files() {
    have zsh || return 0

    plugins_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"

    [ -f "$plugins_dir/zsh-autosuggestions/zsh-autosuggestions.zsh" ] &&
        zsh -fc "zcompile '$plugins_dir/zsh-autosuggestions/zsh-autosuggestions.zsh'" || true

    [ -f "$plugins_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] &&
        zsh -fc "zcompile '$plugins_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh'" || true

    [ -f "$plugins_dir/fzf-tab/fzf-tab.plugin.zsh" ] &&
        zsh -fc "zcompile '$plugins_dir/fzf-tab/fzf-tab.plugin.zsh'" || true

    [ -f "$plugins_dir/gitstatus/gitstatus.prompt.zsh" ] &&
        zsh -fc "zcompile '$plugins_dir/gitstatus/gitstatus.prompt.zsh'" || true
}

install_zsh() {
    # Bootstrap ~/.zshenv is a copy (not symlink) — it must exist before ZDOTDIR is known
    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would copy $DOTFILES_DIR/zsh/zshenv.sh -> $HOME/.zshenv"
    else
        if [ -e "$HOME/.zshenv" ] || [ -L "$HOME/.zshenv" ]; then
            # Only replace if content differs
            if ! cmp -s "$DOTFILES_DIR/zsh/zshenv.sh" "$HOME/.zshenv" 2>/dev/null; then
                backup_path "$HOME/.zshenv"
                cp "$DOTFILES_DIR/zsh/zshenv.sh" "$HOME/.zshenv"
                log "Copied zshenv.sh -> $HOME/.zshenv"
            fi
        else
            cp "$DOTFILES_DIR/zsh/zshenv.sh" "$HOME/.zshenv"
            log "Copied zshenv.sh -> $HOME/.zshenv"
        fi
    fi

    link_path "$DOTFILES_DIR/zsh" "${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
    install_zsh_plugins
    ensure_zsh_history

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would compile zsh plugin files where available"
    else
        compile_zsh_files
    fi
}
