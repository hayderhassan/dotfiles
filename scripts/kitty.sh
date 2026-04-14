#!/bin/sh

install_kitty() {
    link_path "$DOTFILES_DIR/kitty" "${XDG_CONFIG_HOME:-$HOME/.config}/kitty"
}
