export ZDOTDIR="${HOME}/.config/zsh"
export ZSHENV="${ZDOTDIR}/.zshenv"

if [[ -r "${ZSHENV}" ]]; then
    . "${ZSHENV}"
else
    printf "ERROR: %s not found or not readable\n" "$ZSHENV"
fi
