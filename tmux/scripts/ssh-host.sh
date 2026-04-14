#!/usr/bin/env bash
# Detect SSH hostname for the current tmux pane.
# Checks the pane's process tree for an ssh connection.

pane_pid="$(tmux display-message -p '#{pane_pid}')"
[ -z "$pane_pid" ] && exit 0

# Find ssh process in the pane's process tree
if command -v pgrep >/dev/null 2>&1; then
    ssh_pid=$(pgrep -P "$pane_pid" -x ssh 2>/dev/null | head -1)
    # Also check grandchildren (ssh spawned by a shell function)
    if [ -z "$ssh_pid" ]; then
        for child in $(pgrep -P "$pane_pid" 2>/dev/null); do
            ssh_pid=$(pgrep -P "$child" -x ssh 2>/dev/null | head -1)
            [ -n "$ssh_pid" ] && break
        done
    fi
fi

[ -z "$ssh_pid" ] && exit 0

# Get the ssh command line
if [ -f "/proc/$ssh_pid/cmdline" ]; then
    # Linux: read from /proc
    ssh_args=$(tr '\0' ' ' < "/proc/$ssh_pid/cmdline")
else
    # macOS: use ps
    ssh_args=$(ps -o args= -p "$ssh_pid" 2>/dev/null)
fi

[ -z "$ssh_args" ] && exit 0

# Extract hostname from ssh arguments (skip flags with values)
set -- $ssh_args
shift  # remove "ssh" itself

while [ $# -gt 0 ]; do
    case "$1" in
        -[BbcDEeFIiJLlmOopQRSWw])
            shift ;;  # skip flag + its argument
        -*)
            ;;  # skip standalone flags
        *)
            echo "$1"
            exit 0 ;;
    esac
    shift
done
