#!/bin/sh

VIM_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/vim"
VIM_PLUG_FILE="$VIM_DATA_DIR/autoload/plug.vim"
VIM_PLUGGED_DIR="$VIM_DATA_DIR/plugged"

VIM_EXPECTED_PLUGINS="catppuccin ale vim-commentary vim-surround vim-fugitive lightline.vim lightline-ale vim-gitgutter fzf fzf.vim fern.vim"

install_vim_plug() {
    if [ -s "$VIM_PLUG_FILE" ]; then
        return 0
    fi

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would install vim-plug to $VIM_PLUG_FILE"
    else
        curl -fLo "$VIM_PLUG_FILE" --create-dirs \
            https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
        log "Installed vim-plug to $VIM_PLUG_FILE"
    fi
}

vim_plugins_missing() {
    [ -d "$VIM_PLUGGED_DIR" ] || return 0

    for plugin_dir in $VIM_EXPECTED_PLUGINS; do
        if [ ! -d "$VIM_PLUGGED_DIR/$plugin_dir" ]; then
            return 0
        fi
    done

    return 1
}

install_vim_plugins() {
    if ! have vim; then
        log "Skipping Vim plugin install because vim is not available"
        return 0
    fi

    if ! vim_plugins_missing; then
        log "Vim plugins already installed"
        return 0
    fi

    if [ -d "$VIM_PLUGGED_DIR" ]; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would remove $VIM_PLUGGED_DIR"
        else
            rm -rf "$VIM_PLUGGED_DIR"
        fi
    fi

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would run: vim +PlugInstall +qall (headless)"
    else
        vim -es -u "$HOME/.vimrc" -i NONE -c 'PlugInstall' -c 'qall' 2>/dev/null
        log "Installed Vim plugins"
    fi
}

install_vim() {
    # Clean legacy non-XDG paths
    if [ -d "$HOME/.vim" ]; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would remove legacy ~/.vim"
        else
            rm -rf "$HOME/.vim"
            log "Removed legacy ~/.vim"
        fi
    fi

    link_path "$DOTFILES_DIR/vim" "${XDG_CONFIG_HOME:-$HOME/.config}/vim"
    link_path "$DOTFILES_DIR/vim/vimrc" "$HOME/.vimrc"
    install_vim_plug
    install_vim_plugins
}
