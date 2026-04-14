#!/bin/sh

install_git() {
    git_config_src="$DOTFILES_DIR/git"
    git_config_dest="${XDG_CONFIG_HOME:-$HOME/.config}/git"

    # Link config, config-work, and ignore into ~/.config/git/
    link_path "$git_config_src/config" "$git_config_dest/config"
    link_path "$git_config_src/config-work" "$git_config_dest/config-work"
    link_path "$git_config_src/ignore" "$git_config_dest/ignore"

    # Remove legacy ~/.gitconfig and ~/.gitconfig-work if they are plain files
    # (symlinks pointing to the right place are left alone by link_path)
    for legacy in "$HOME/.gitconfig" "$HOME/.gitconfig-work"; do
        if [ -f "$legacy" ] && [ ! -L "$legacy" ]; then
            if [ "$DRY_RUN" = "1" ]; then
                log "[dry-run] Would back up legacy $legacy"
            else
                backup_path "$legacy"
                log "Backed up legacy $legacy"
            fi
        fi
    done

    # Copy platform-specific credential helper
    case "$(uname -s)" in
    Darwin) cp "$git_config_src/credential-mac" "$git_config_dest/credential" ;;
    Linux) cp "$git_config_src/credential-linux" "$git_config_dest/credential" ;;
    esac
}
