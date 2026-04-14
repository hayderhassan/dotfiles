autoload -Uz colors
colors

if command -v dircolors >/dev/null 2>&1; then
    if [[ -r "$ZDOTDIR/core/dircolors" ]]; then
        eval "$(dircolors -b "$ZDOTDIR/core/dircolors")"
    else
        eval "$(dircolors -b)"
    fi
fi

typeset -gr CLR_DIR=111
typeset -gr CLR_LINK=116
typeset -gr CLR_EXEC=108
typeset -gr CLR_CODE=180
typeset -gr CLR_DOC=187
typeset -gr CLR_TEXT=252
typeset -gr CLR_LOG=245
typeset -gr CLR_AUDIO=109
typeset -gr CLR_VIDEO=140
typeset -gr CLR_IMAGE=175
typeset -gr CLR_ARCHIVE=173

typeset -gr CLR_INFO=110
typeset -gr CLR_WARN=180
typeset -gr CLR_ERROR=174
typeset -gr CLR_MUTED=244

typeset -gr CLR_GIT_CLEAN=108
typeset -gr CLR_GIT_STAGED=180
typeset -gr CLR_GIT_DIRTY=173
typeset -gr CLR_GIT_CONFLICT=174

typeset -gr CLR_PROMPT_INSERT=108
typeset -gr CLR_PROMPT_NORMAL=180
