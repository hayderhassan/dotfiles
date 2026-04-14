# Completion system configuration
# Format: zstyle ':completion:<function>:<completer>:<command>:<argument>:<tag>' <style> <value>

# -------------------------------
# Core Behavior & Matching Styles
# -------------------------------
zstyle ':completion:*' menu no
zstyle ':completion:*' keep-prefix true
zstyle ':completion:*' complete true
zstyle ':completion:*' complete-options true
zstyle ':completion:*' verbose yes
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' file-sort modification

# Matching rules (case-insensitive, partial, substring)
zstyle ':completion:*' matcher-list \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|[._-]=* r:|=*' \
  'l:|=* r:|=*'

# -------------------------------
# Caching
# -------------------------------
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME}/zsh/.zcompcache"

# -------------------------------
# Grouping & Formatting
# -------------------------------
zstyle ':completion:*' group-name ''
zstyle ':completion:*:matches' group 'yes'
zstyle ':completion:*:options' description 'yes'
zstyle ':completion:*:options' auto-description '%d'
zstyle ':completion:*:default' list-prompt '%S%M matches%s'
zstyle ':completion:*:*:*:*:default' list-colors "${(s.:.)LS_COLORS}"

# Format messages
zstyle ':completion:*:corrections' format " %F{${CLR_INFO}}-- %d (errors: %e) --%f"
zstyle ':completion:*:descriptions' format " %F{${CLR_WARN}}-- %d --%f"
zstyle ':completion:*:messages' format " %F{${CLR_LINK}}-- %d --%f"
zstyle ':completion:*:warnings' format " %F{${CLR_ERROR}}-- no matches found --%f"

# -------------------------------
# Completers
# -------------------------------
zstyle ':completion:*' completer _extensions _complete _match _approximate
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:approximate:*' max-errors 1 numeric
zstyle -e ':completion:*:approximate:*' max-errors \
  'reply=($((($#PREFIX+$#SUFFIX)/3>7?7:($#PREFIX+$#SUFFIX)/3))numeric)'

# -------------------------------
# Command-Specific Behavior
# -------------------------------
zstyle ':completion:*:(rm|kill|diff):*' ignore-line other
zstyle ':completion:*:rm:*' file-patterns '*:all-files'

# Kill command
zstyle ':completion:*:*:*:*:processes' command 'ps -u $LOGNAME -o pid,user,command -w'
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;36=0=01'
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:*:kill:*' force-list always
zstyle ':completion:*:*:kill:*' insert-ids single

# Man pages
zstyle ':completion:*:manuals' separate-sections true
zstyle ':completion:*:manuals.(^1*)' insert-sections true

# -------------------------------
# Directory Completion
# -------------------------------
zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:*:cd:*:directory-stack' menu yes select
zstyle ':completion:*:-tilde-:*' group-order named-directories path-directories users expand

# -------------------------------
# History Completion
# -------------------------------
zstyle ':completion:*:history-words' stop yes
zstyle ':completion:*:history-words' remove-all-dups yes
zstyle ':completion:*:history-words' list false
zstyle ':completion:*:history-words' menu yes

# -------------------------------
# Hostname Completion
# -------------------------------
zstyle -a ':prezto:module:completion:*:hosts' etc-host-ignores '_etc_host_ignores'
zstyle -e ':completion:*:hosts' hosts 'reply=(
  ${=${=${=${${(f)"$(cat {/etc/ssh/ssh_,~/.ssh/}known_hosts(|2)(N) 2> /dev/null)"}%%[#| ]*}//\]:[0-9]*/ }//,/ }//\[/ }
  ${=${(f)"$(cat /etc/hosts(|)(N) <<(ypcat hosts 2> /dev/null))"}%%(\#${_etc_host_ignores:+|${(j:|:)~_etc_host_ignores}})*}
  ${=${${${${(@M)${(f)"$(cat ~/.ssh/config 2> /dev/null)"}:#Host *}#Host }:#*\**}:#*\?*}}
)'

# -------------------------------
# SSH/SCP/RSYNC Completion
# -------------------------------
zstyle ':completion:*:(ssh|scp|rsync):*' tag-order \
  'hosts:-host:host' 'hosts:-domain:domain' 'hosts:-ipaddr:ip address' '*'
zstyle ':completion:*:(scp|rsync):*' group-order users files all-files hosts-domain hosts-host hosts-ipaddr
zstyle ':completion:*:ssh:*' group-order users hosts-domain hosts-host users hosts-ipaddr

zstyle ':completion:*:(ssh|scp|rsync):*:hosts-host' ignored-patterns \
  '*(.|:)*' loopback ip6-loopback localhost ip6-localhost broadcasthost
zstyle ':completion:*:(ssh|scp|rsync):*:hosts-domain' ignored-patterns \
  '<->.<->.<->.<->' '^[-[:alnum:]]##(.[-[:alnum:]]##)##' '*@*'
zstyle ':completion:*:(ssh|scp|rsync):*:hosts-ipaddr' ignored-patterns \
  '^(<->.<->.<->.<->|(|::)([[:xdigit:].]##:(#c,2))##(|%*))' \
  '127.0.0.<->' '255.255.255.255' '::1' 'fe80::*'

# -------------------------------
# User Completion
# -------------------------------
zstyle ':completion:*:*:*:users' ignored-patterns \
  adm amanda apache avahi beaglidx bin cacti canna clamav daemon \
  dbus distcache dovecot fax ftp games gdm gkrellmd gopher \
  hacluster haldaemon halt hsqldb ident junkbust ldap lp mail \
  mailman mailnull mldonkey mysql nagios \
  named netdump news nfsnobody nobody nscd ntp nut nx openvpn \
  operator pcap postfix postgres privoxy pulse pvm quagga radvd \
  rpc rpcuser rpm shutdown squid sshd sync uucp vcsa xfs '_*'
zstyle '*' single-ignored show

# -------------------------------
# Media Players
# -------------------------------
zstyle ':completion:*:*:mpg123:*' file-patterns '*.(mp3|MP3):mp3 files *(-/):directories'
zstyle ':completion:*:*:mpg321:*' file-patterns '*.(mp3|MP3):mp3 files *(-/):directories'
zstyle ':completion:*:*:ogg123:*' file-patterns '*.(ogg|OGG|flac):ogg files *(-/):directories'
zstyle ':completion:*:*:mocp:*' file-patterns '*.(wav|WAV|mp3|MP3|ogg|OGG|flac):ogg files *(-/):directories'

# -------------------------------
# Miscellaneous
# -------------------------------
zstyle ':completion:*:functions' ignored-patterns '(_*|pre(cmd|exec))'
zstyle ':completion:*:*:-subscript-:*' tag-order indexes parameters
zstyle ':completion:*:*:-command-:*:*' group-order aliases builtins functions commands

# -------------------------------
# Custom Plugins
# -------------------------------
zstyle ':completion:*:*:bd:*' tag-order directories

# -------------------------------
# fzf-tab
# -------------------------------
zstyle ':fzf-tab:*' fzf-flags --height=60% --layout=reverse --border=sharp
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --all --color=always --icons --group-directories-first $realpath 2>/dev/null || ls --color=always $realpath'
zstyle ':fzf-tab:complete:*' fzf-preview '[[ -d $realpath ]] && eza --all --color=always --icons --group-directories-first $realpath 2>/dev/null || bat --color=always --style=plain $realpath 2>/dev/null || cat $realpath 2>/dev/null'
