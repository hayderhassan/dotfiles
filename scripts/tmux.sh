#!/bin/sh

install_tmux_plugins() {
    plugins_dir="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/plugins"
    tpm_dir="$plugins_dir/tpm"

    mkdir -p "$plugins_dir"

    if [ -d "$tpm_dir/.git" ]; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would update tmux TPM plugin $tpm_dir"
        else
            git -C "$tpm_dir" pull --ff-only
            log "Updated tmux TPM plugin"
        fi
        return 0
    fi

    if [ -e "$tpm_dir" ]; then
        log "tmux TPM path exists but is not a git repo: $tpm_dir"
        exit 1
    fi

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would clone tmux TPM into $tpm_dir"
    else
        git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm_dir"
        log "Installed tmux TPM plugin"
    fi
}

install_tmux_tpm_plugins() {
    tpm_script="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/plugins/tpm/bin/install_plugins"

    if ! have tmux; then
        log "Skipping tmux plugin install because tmux is not available"
        return 0
    fi

    if [ ! -x "$tpm_script" ]; then
        log "Skipping tmux TPM plugin install because $tpm_script is missing"
        return 0
    fi

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would run tmux TPM plugin installer"
    else
        "$tpm_script"
        log "Installed tmux plugins via TPM"
    fi
}

install_tmux() {
    link_path "$DOTFILES_DIR/tmux" "${XDG_CONFIG_HOME:-$HOME/.config}/tmux"
    link_path "$DOTFILES_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
    install_tmux_plugins
    install_tmux_tpm_plugins
    clean_tmux_plugins
}

clean_tmux_plugins() {
    tpm_clean="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/plugins/tpm/bin/clean_plugins"

    if [ ! -x "$tpm_clean" ]; then
        return 0
    fi

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would run tmux TPM plugin cleanup"
    else
        "$tpm_clean" 2>/dev/null || true
        log "Cleaned unused tmux plugins"
    fi
}
