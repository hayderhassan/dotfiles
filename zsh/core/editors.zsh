export EDITOR="vim"
export VISUAL="${VISUAL:-$EDITOR}"
export PAGER="${PAGER:-less}"
export LESS="-R --use-color -Dd+g$ --mouse"

if command -v bat >/dev/null 2>&1; then
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"

    # Configure bat for rich output when used directly
    # export BAT_STYLE="numbers,changes,header"
    # export BAT_THEME="TwoDark"
fi
