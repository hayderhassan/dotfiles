#!/bin/sh

set -eu

DOTFILES_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
DRY_RUN="${DRY_RUN:-0}"

. "$DOTFILES_DIR/scripts/common.sh"

main() {
    setup_run_state
    setup_rollback_trap

    parse_args "$@"
    running_mode
    ensure_base_dirs
    install_packages
    create_compat_shims
    install_dotfiles

    mark_install_success
    cleanup_run_state
    show_summary
}

main "$@"
