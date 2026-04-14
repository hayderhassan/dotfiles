autoload -Uz add-zsh-hook

typeset -g VI_MODE='I'
typeset -g PROMPT=''
typeset -g RPROMPT=''
typeset -g PROMPT_LINE1=''
typeset -g PROMPT_LINE2=''
typeset -g PROMPT_SYMBOL=''
typeset -g PROMPT_SYMBOL_COLOUR=''
typeset -g GIT_SEGMENT=''
typeset -g HOST_SEGMENT=''
typeset -g __PROMPT_SHOWN=0
typeset -g __PROMPT_CMD_RAN=''
typeset -g PROMPT_PATH_COLOUR="%F{${CLR_DIR}}"
typeset -g PROMPT_PATH_RESET='%f'

if [[ -r "$ZSH_PLUGINS/gitstatus/gitstatus.prompt.zsh" ]]; then
  source "$ZSH_PLUGINS/gitstatus/gitstatus.prompt.zsh"
  gitstatus_start PROMPT
fi

build_host_segment() {
  local host="${PROMPT_HOSTNAME:-${HOST%%.*}}"
  HOST_SEGMENT="${PROMPT_PATH_COLOUR}${host}${PROMPT_PATH_RESET}%F{${CLR_MUTED}}:%f"
}

update_prompt_symbol() {
  local base depth out i
  if [[ $VI_MODE == 'N' ]]; then
    base='❮'
    PROMPT_SYMBOL_COLOUR="%F{${CLR_PROMPT_NORMAL}}"
  else
    base='❯'
    PROMPT_SYMBOL_COLOUR="%F{${CLR_PROMPT_INSERT}}"
  fi

  depth=${SHLVL:-1}
  if (( depth > 4 )); then
    PROMPT_SYMBOL="${base}×${depth}"
    return
  fi

  out=''
  for (( i = 0; i < depth; ++i )); do
    out+="$base"
  done
  PROMPT_SYMBOL=$out
}

# FIX: Keep PROMPT strictly single-line during active typing state
zle-keymap-select() {
  case $KEYMAP in
    vicmd) VI_MODE='N' ;;
    *) VI_MODE='I' ;;
  esac

  update_prompt_symbol
  PROMPT="%F{${CLR_PROMPT_NORMAL}}${PROMPT_SYMBOL_COLOUR}${PROMPT_SYMBOL}%f "
  zle reset-prompt
}
zle -N zle-keymap-select

zle-line-init() {
  VI_MODE='I'
  update_prompt_symbol
  PROMPT="${PROMPT_SYMBOL_COLOUR}${PROMPT_SYMBOL}%f "
}
zle -N zle-line-init

build_git_segment() {
  local flags colour branch
  GIT_SEGMENT=''
  (( ${+functions[gitstatus_query]} )) || return
  gitstatus_query PROMPT 2>/dev/null || return
  (( VCS_STATUS_RESULT == ok-sync || VCS_STATUS_RESULT == ok-async )) || return

  branch=$VCS_STATUS_LOCAL_BRANCH
  [[ -z $branch ]] && branch=$VCS_STATUS_COMMIT[1,8]
  [[ -z $branch ]] && return

  flags=''
  (( VCS_STATUS_HAS_STAGED == 1 )) && flags+=' +'
  (( VCS_STATUS_HAS_UNSTAGED == 1 )) && flags+=' *'
  (( VCS_STATUS_HAS_UNTRACKED == 1 )) && flags+=' ?'
  (( VCS_STATUS_HAS_CONFLICTED == 1 )) && flags+=' !'

  colour="%F{${CLR_GIT_CLEAN}}"
  if (( VCS_STATUS_HAS_CONFLICTED == 1 )); then
    colour="%F{${CLR_GIT_CONFLICT}}"
  elif (( VCS_STATUS_HAS_UNSTAGED == 1 || VCS_STATUS_HAS_UNTRACKED == 1 )); then
    colour="%F{${CLR_GIT_DIRTY}}"
  elif (( VCS_STATUS_HAS_STAGED == 1 )); then
    colour="%F{${CLR_GIT_STAGED}}"
  fi

  GIT_SEGMENT=" ${colour}${branch}${flags}%f"
}

build_prompt() {
  build_host_segment
  build_git_segment
  update_prompt_symbol

  # Construct the line with the timestamp placed immediately at the end
  PROMPT_LINE1="${HOST_SEGMENT}${PROMPT_PATH_COLOUR}%~${PROMPT_PATH_RESET}${GIT_SEGMENT} %F{${CLR_MUTED}}[%D{%H:%M:%S}]%f"
  PROMPT="${PROMPT_SYMBOL_COLOUR}${PROMPT_SYMBOL}%f "
}

prompt_precmd() {
  local last_status=$?

  # Clean up Kitty shell integration markers inside tmux if present
  [[ -n "$TMUX" ]] && unset KITTY_SHELL_INTEGRATION

  if (( last_status != 0 )); then
    print -P "%F{${CLR_ERROR}}✗ exit ${last_status}%f"
  fi

  # Only add separator if a command was actually executed
  if (( __PROMPT_SHOWN )) && [[ -n "$__PROMPT_CMD_RAN" ]]; then
    print
  else
    __PROMPT_SHOWN=1
  fi
  __PROMPT_CMD_RAN=''

  build_prompt

  # FIX: Print the top directory info line via precmd so Zsh doesn't manage it as part of the core prompt grid
  print -P "$PROMPT_LINE1"
}

prompt_preexec() {
  __PROMPT_CMD_RAN=1
}

add-zsh-hook precmd prompt_precmd
add-zsh-hook preexec prompt_preexec
