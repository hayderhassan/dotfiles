# +------------+
# |     CD      |
# +------------+
setopt AUTO_CD           # Go to folder path without using cd.
setopt AUTO_PUSHD        # Push the old directory onto the stack on cd.
setopt CDABLE_VARS       # Change directory to a path stored in a variable.
setopt CD_SILENT         # Never print the working directory after a cd
setopt PUSHD_IGNORE_DUPS # Do not store duplicates in the stack.
setopt PUSHD_SILENT      # Do not print the directory stack after pushd or popd.

# +------------+
# | COMPLETION |
# +------------+
setopt ALWAYS_TO_END     # Cursor moves to end of word on completion.
setopt AUTO_LIST         # Automatically list choices on ambiguous completion.
setopt AUTO_MENU         # Use menu completion after the second consecutive request for completion.
setopt AUTO_PARAM_SLASH  #  Add a trailing slash to directory instead of a space.
setopt AUTO_REMOVE_SLASH # Remove trailing slash when the next character typed is a slash, ampersand, semi-colon etc.
setopt COMPLETE_IN_WORD  # Cursor doesn't move to end and completion is done from both ends.
# setopt MENU_COMPLETE        # Automatically highlight first element of completion menu

# +------------+
# |  GLOBBING  |
# +------------+
# setopt EXTENDED_GLOB # Treat the ‘#’, ‘~’ and ‘^’ characters as part of patterns for filename generation, etc.
setopt GLOB_DOTS # Do not require a leading ‘.’ in a filename to be matched explicitly.
setopt MARK_DIRS # Append a trailing ‘/’ to all directory names resulting from filename generation (globbing).

# +------------+
# |     I/O    |
# +------------+
setopt ALIASES # Expand aliases.
# setopt CORRECT              # Try to correct the spelling of commands.
setopt INTERACTIVE_COMMENTS # Allow comments even in interactive shells.
# setopt PATH_DIRS            # Perform a path search even on command names with slashes in them.
setopt SHORT_LOOPS # Allow the short forms of for, repeat, select, if, and function constructs.

# +------------+
# |    ZLE     |
# +------------+
setopt NO_BEEP # No beep on error in ZLE.
