#!/bin/sh

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

BACKUP_ROOT="${BACKUP_ROOT:-${XDG_STATE_HOME}/dotfiles/backups}"
TIMESTAMP="$(date +%Y%m%dT%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/${TIMESTAMP}"

RUN_STATE_DIR="${XDG_STATE_HOME}/dotfiles-installer"
ROLLBACK_FILE=""
INSTALL_SUCCESS=0
DRY_RUN="${DRY_RUN:-0}"

INSTALL_ZSH=0
INSTALL_VIM=0
INSTALL_TMUX=0
INSTALL_KITTY=0
INSTALL_GIT=0

BASE_PACKAGES='zsh vim git curl fzf bat eza tree tmux jq zoxide'
MAC_PACKAGES='fd'
UBUNTU_PACKAGES='fd-find ripgrep xclip wl-clipboard kitty'
MAC_CASK_PACKAGES='kitty'

. "$DOTFILES_DIR/scripts/zsh.sh"
. "$DOTFILES_DIR/scripts/vim.sh"
. "$DOTFILES_DIR/scripts/tmux.sh"
. "$DOTFILES_DIR/scripts/kitty.sh"
. "$DOTFILES_DIR/scripts/git.sh"

usage() {
    cat <<'EOF'
Usage:
  sh install.sh [all|zsh|vim|tmux|kitty|git]...
  sh install.sh --dry-run [all|zsh|vim|tmux|kitty|git]...

Options:
  all               Install all dotfiles (default)
  zsh               Install only zsh dotfiles
  vim               Install only vim dotfiles
  tmux              Install only tmux dotfiles
  kitty             Install only kitty configs
  git               Install only git configs
  -d | --dry-run    Dry-run mode
  -h                Show help
  --help            Show help
EOF
}

log() {
    printf '%s\n' "$*"
}

have() {
    command -v "$1" >/dev/null 2>&1
}

setup_run_state() {
    mkdir -p "$RUN_STATE_DIR"
    ROLLBACK_FILE="${RUN_STATE_DIR}/rollback-${TIMESTAMP}-$$.log"

    if [ "$DRY_RUN" = "1" ]; then
        : >"$ROLLBACK_FILE"
    else
        umask 077
        : >"$ROLLBACK_FILE"
    fi
}

setup_rollback_trap() {
    trap 'on_exit $?' EXIT HUP INT TERM
}

mark_install_success() {
    INSTALL_SUCCESS=1
}

cleanup_run_state() {
    [ -n "$ROLLBACK_FILE" ] && rm -f "$ROLLBACK_FILE"
}

on_exit() {
    exit_status=$1

    trap - EXIT HUP INT TERM

    if [ "$INSTALL_SUCCESS" = "1" ]; then
        cleanup_run_state
        exit 0
    fi

    if [ "$DRY_RUN" = "1" ]; then
        rm -f "$ROLLBACK_FILE"
        exit "$exit_status"
    fi

    if [ -n "$ROLLBACK_FILE" ] && [ -s "$ROLLBACK_FILE" ]; then
        log ""
        log "Install failed. Rolling back changes..."
        rollback_changes || true
        log "Rollback complete."
    fi

    rm -f "$ROLLBACK_FILE"
    exit "$exit_status"
}

prepend_rollback() {
    rollback_entry=$1
    rollback_tmp_file="${ROLLBACK_FILE}.tmp"

    {
        printf '%s\n' "$rollback_entry"
        cat "$ROLLBACK_FILE"
    } >"$rollback_tmp_file"

    mv "$rollback_tmp_file" "$ROLLBACK_FILE"
}

rollback_changes() {
    [ -f "$ROLLBACK_FILE" ] || return 0

    while IFS='|' read -r rollback_action rollback_arg1 rollback_arg2; do
        case "$rollback_action" in
        remove_path)
            [ -n "$rollback_arg1" ] && rm -rf -- "$rollback_arg1"
            ;;
        restore_move)
            if [ -e "$rollback_arg1" ] || [ -L "$rollback_arg1" ]; then
                rm -rf -- "$rollback_arg2"
                mv -- "$rollback_arg1" "$rollback_arg2"
            fi
            ;;
        *) ;;
        esac
    done <"$ROLLBACK_FILE"
}

parse_args() {
    if [ "$#" -eq 0 ]; then
        INSTALL_ZSH=1
        INSTALL_VIM=1
        INSTALL_TMUX=1
        INSTALL_KITTY=1
        INSTALL_GIT=1
        return 0
    fi

    has_target=0

    for install_arg in "$@"; do
        case "$install_arg" in
        all)
            INSTALL_ZSH=1
            INSTALL_VIM=1
            INSTALL_TMUX=1
            INSTALL_KITTY=1
            INSTALL_GIT=1
            has_target=1
            ;;
        zsh)
            INSTALL_ZSH=1
            has_target=1
            ;;
        vim)
            INSTALL_VIM=1
            has_target=1
            ;;
        tmux)
            INSTALL_TMUX=1
            has_target=1
            ;;
        kitty)
            INSTALL_KITTY=1
            has_target=1
            ;;
        git)
            INSTALL_GIT=1
            has_target=1
            ;;
        -d | --dry-run)
            DRY_RUN=1
            ;;
        -h | --help)
            usage
            exit 0
            ;;
        *)
            log "Unknown install target: $install_arg"
            usage >&2
            exit 1
            ;;
        esac
    done

    # If only flags were passed (no targets), install all
    if [ "$has_target" -eq 0 ]; then
        INSTALL_ZSH=1
        INSTALL_VIM=1
        INSTALL_TMUX=1
        INSTALL_KITTY=1
        INSTALL_GIT=1
    fi
}

running_mode() {
    if [ "$DRY_RUN" = "1" ]; then
        log "========================================"
        log "DRY RUN MODE (no changes will be made)"
        log "========================================"
    fi
}

ensure_base_dirs() {
    mkdir -p \
        "$XDG_CONFIG_HOME" \
        "$XDG_CACHE_HOME" \
        "$XDG_DATA_HOME" \
        "$XDG_STATE_HOME" \
        "$BACKUP_ROOT" \
        "$HOME/.local/bin"
}

path_parent() {
    dirname -- "$1"
}

path_name() {
    basename -- "$1"
}

resolve_path() {
    resolve_target=$1

    if have realpath; then
        realpath "$resolve_target"
        return 0
    fi

    if have python3; then
        python3 -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' "$resolve_target"
        return 0
    fi

    if have python; then
        python -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' "$resolve_target"
        return 0
    fi

    if have perl; then
        perl -MCwd=realpath -e 'print realpath($ARGV[0])' "$resolve_target"
        return 0
    fi

    log "Cannot resolve symlink target for $resolve_target: install realpath, python, or perl"
    exit 1
}

verify_source_exists() {
    verify_path=$1

    if [ ! -e "$verify_path" ] && [ ! -L "$verify_path" ]; then
        log "Missing source path: $verify_path"
        exit 1
    fi
}

verify_link_target() {
    verify_dest=$1
    verify_expected=$2

    [ -L "$verify_dest" ] || {
        log "Expected symlink but found something else: $verify_dest"
        exit 1
    }

    verify_actual=$(readlink "$verify_dest" || true)

    if [ "$verify_actual" != "$verify_expected" ]; then
        log "Symlink verification failed: $verify_dest -> $verify_actual (expected $verify_expected)"
        exit 1
    fi
}

next_backup_dest() {
    backup_base_path=$1
    backup_candidate=$backup_base_path
    backup_index=1

    while [ -e "$backup_candidate" ] || [ -L "$backup_candidate" ]; do
        backup_candidate="${backup_base_path}.${backup_index}"
        backup_index=$((backup_index + 1))
    done

    printf '%s\n' "$backup_candidate"
}

backup_path() {
    backup_src=$1

    [ -e "$backup_src" ] || [ -L "$backup_src" ] || return 0

    mkdir -p "$BACKUP_DIR"

    backup_base="${BACKUP_DIR}/$(path_name "$backup_src")"
    backup_main=$(next_backup_dest "$backup_base")

    if [ "$DRY_RUN" = "1" ]; then
        if [ -L "$backup_src" ]; then
            log "[dry-run] Would move symlink $backup_src -> $backup_main"
            backup_resolved=$(resolve_path "$backup_src")
            if [ -e "$backup_resolved" ] || [ -L "$backup_resolved" ]; then
                backup_real=$(next_backup_dest "${backup_main}.resolved")
                log "[dry-run] Would copy resolved target $backup_resolved -> $backup_real"
            fi
        else
            log "[dry-run] Would move $backup_src -> $backup_main"
        fi
        return 0
    fi

    if [ -L "$backup_src" ]; then
        backup_resolved=$(resolve_path "$backup_src")
        mv -- "$backup_src" "$backup_main"
        prepend_rollback "restore_move|$backup_main|$backup_src"
        log "Backed up symlink $backup_src -> $backup_main"

        if [ -e "$backup_resolved" ] || [ -L "$backup_resolved" ]; then
            backup_real=$(next_backup_dest "${backup_main}.resolved")
            cp -a -- "$backup_resolved" "$backup_real"
            log "Copied resolved target $backup_resolved -> $backup_real"
        fi

        return 0
    fi

    mv -- "$backup_src" "$backup_main"
    prepend_rollback "restore_move|$backup_main|$backup_src"
    log "Backed up $backup_src -> $backup_main"
}

atomic_symlink() {
    link_src=$1
    link_dest=$2

    link_dest_dir=$(path_parent "$link_dest")
    link_dest_name=$(path_name "$link_dest")
    link_tmp="${link_dest_dir}/.${link_dest_name}.tmp.$$"

    rm -f -- "$link_tmp"
    ln -s -- "$link_src" "$link_tmp"
    mv -f -- "$link_tmp" "$link_dest"
    verify_link_target "$link_dest" "$link_src"
}

link_path() {
    link_src=$1
    link_dest=$2

    verify_source_exists "$link_src"
    mkdir -p "$(path_parent "$link_dest")"

    if [ -L "$link_dest" ]; then
        link_current=$(readlink "$link_dest" || true)
        if [ "$link_current" = "$link_src" ]; then
            return 0
        fi
        backup_path "$link_dest"
    elif [ -e "$link_dest" ]; then
        backup_path "$link_dest"
    fi

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would link $link_dest -> $link_src"
        return 0
    fi

    atomic_symlink "$link_src" "$link_dest"
    prepend_rollback "remove_path|$link_dest|"
    log "Linked $link_dest -> $link_src"
}

detect_os() {
    uname -s
}

package_is_installed() {
    package_name=$1
    install_mode=$2

    case "$install_mode" in
    brew)
        case "$package_name" in
        ripgrep) have rg ;;
        fd) have fd ;;
        wl-clipboard) have wl-copy ;;
        *)
            have "$package_name"
            ;;
        esac
        ;;
    apt)
        case "$package_name" in
        fd-find) have fd ;;
        ripgrep) have rg ;;
        wl-clipboard) have wl-copy ;;
        *)
            have "$package_name"
            ;;
        esac
        ;;
    *)
        return 1
        ;;
    esac
}

build_missing_packages() {
    install_mode=$1
    shift

    missing_packages=''

    for package_name in "$@"; do
        if ! package_is_installed "$package_name" "$install_mode"; then
            missing_packages="${missing_packages}${missing_packages:+ }${package_name}"
        fi
    done

    printf '%s\n' "$missing_packages"
}

install_homebrew_if_missing() {
    have brew && return 0

    case "$(detect_os)" in
    Darwin)
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would install Homebrew"
        else
            log "Installing Homebrew"
            NONINTERACTIVE=1 /bin/sh -c \
                "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        fi
        ;;
    *)
        log "Homebrew auto-install is only supported on macOS"
        exit 1
        ;;
    esac
}

install_core_with_brew() {
    brew_packages=$(build_missing_packages brew $BASE_PACKAGES $MAC_PACKAGES)

    if [ -n "$brew_packages" ]; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would run: brew install $brew_packages"
        else
            # shellcheck disable=SC2086
            brew install $brew_packages
        fi
    else
        log "All brew packages already installed"
    fi

    brew_casks=''

    if [ "$INSTALL_KITTY" = "1" ]; then
        brew_casks=$(build_missing_packages brew $MAC_CASK_PACKAGES)
    fi

    if [ -n "$brew_casks" ]; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would run: brew install --cask $brew_casks"
        else
            # shellcheck disable=SC2086
            brew install --cask $brew_casks
        fi
    elif [ "$INSTALL_KITTY" = "1" ]; then
        log "All brew casks already installed"
    fi
}

install_with_apt_missing() {
    apt_packages=$(build_missing_packages apt $BASE_PACKAGES $UBUNTU_PACKAGES)

    if [ -z "$apt_packages" ]; then
        log "All apt packages already installed"
        return 0
    fi

    if [ "$DRY_RUN" = "1" ]; then
        log "[dry-run] Would run: sudo apt-get update"
        log "[dry-run] Would run: sudo apt-get install -y $apt_packages"
        return 0
    fi

    sudo apt-get update
    # shellcheck disable=SC2086
    sudo apt-get install -y $apt_packages
}

install_packages() {
    detected_os=$(detect_os)

    case "$detected_os" in
    Darwin)
        install_homebrew_if_missing
        install_core_with_brew
        ;;
    Linux)
        if ! have apt-get; then
            log "Unsupported Linux distribution: apt-get is required"
            exit 1
        fi

        install_with_apt_missing
        ;;
    *)
        log "Unsupported OS: $detected_os"
        exit 1
        ;;
    esac
}

create_compat_shims() {
    shim_local_bin="${HOME}/.local/bin"
    mkdir -p "$shim_local_bin"

    if ! have bat && have batcat; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would create bat shim -> $(command -v batcat)"
        else
            ln -sf "$(command -v batcat)" "$shim_local_bin/bat"
            log "Created bat shim"
        fi
    fi

    if ! have fd && have fdfind; then
        if [ "$DRY_RUN" = "1" ]; then
            log "[dry-run] Would create fd shim -> $(command -v fdfind)"
        else
            ln -sf "$(command -v fdfind)" "$shim_local_bin/fd"
            log "Created fd shim"
        fi
    fi
}

install_dotfiles() {
    [ "$INSTALL_ZSH" = "1" ] && install_zsh
    [ "$INSTALL_VIM" = "1" ] && install_vim
    [ "$INSTALL_TMUX" = "1" ] && install_tmux
    [ "$INSTALL_KITTY" = "1" ] && install_kitty
    [ "$INSTALL_GIT" = "1" ] && install_git
    install_bin_scripts
}

install_bin_scripts() {
    bin_src="$DOTFILES_DIR/scripts/bin"
    bin_dest="$HOME/.local/bin"

    [ -d "$bin_src" ] || return 0
    mkdir -p "$bin_dest"

    for script in "$bin_src"/*; do
        [ -f "$script" ] || continue
        link_path "$script" "$bin_dest/$(path_name "$script")"
    done
}

show_summary() {
    log ""

    if [ "$DRY_RUN" = "1" ]; then
        log "DRY RUN COMPLETE (no changes were made)"
    else
        log "Install complete."
    fi

    log "Backups: $BACKUP_DIR"
    log "Dotfiles: $DOTFILES_DIR"
    log ""

    if [ "$DRY_RUN" = "1" ]; then
        log "To apply changes, run without dry-run:"
        log "  sh install.sh"
    else
        log "Restart your shell or run: exec zsh"
    fi
}
