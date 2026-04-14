export HISTFILE="${XDG_STATE_HOME}/zsh/history" # History filepath

HISTSIZE=200000 # Maximum events for internal history
SAVEHIST=200000 # Maximum events in history file

mkdir -p "${HISTFILE:h}"

HISTTIMEFORMAT="%d-%m-%Y %T"

# History behaviour
setopt APPEND_HISTORY          # Write new commands to $HISTFILE
setopt EXTENDED_HISTORY        # Write the history file in the ':start:elapsed;command' format.
setopt INC_APPEND_HISTORY_TIME # History entry is written out to the file after the command is finished.
setopt HIST_EXPIRE_DUPS_FIRST  # Expire a duplicate event first when trimming history.
# setopt HIST_FIND_NO_DUPS      # Do not display a previously found event.
# setopt HIST_IGNORE_ALL_DUPS # Delete an old recorded event if a new event is a duplicate.
setopt HIST_IGNORE_DUPS # Do not record an event that was just recorded again.
# setopt HIST_IGNORE_SPACE      # Do not record an event starting with a space.
# setopt HIST_NO_STORE          # Do not store history command.
setopt HIST_REDUCE_BLANKS # Collapse superfluous spaces
# setopt HIST_SAVE_NO_DUPS  # Do not write a duplicate event to the history file.
setopt HIST_VERIFY   # Do not execute immediately upon history expansion.
setopt SHARE_HISTORY # Share history between all sessions.
