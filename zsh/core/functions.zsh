edit_dir() {
    local oldpwd

    oldpwd=$(pwd) || return
    cd "$1" || return
    "${EDITOR:-vim}"
    cd "$oldpwd" || return
}

zsh_config() {
    edit_dir "$XDG_CONFIG_HOME/zsh"
}

tmux_config() {
    edit_dir "$XDG_CONFIG_HOME/tmux"
}

kitty_config() {
    edit_dir "$XDG_CONFIG_HOME/kitty"
}

vim_config() {
    edit_dir "$XDG_CONFIG_HOME/vim"
}

ssh_config() {
    edit_dir "$HOME/.ssh"
}

edit_scripts() {
    edit_dir "$HOME/bin"
}

hs() {
    case $* in
    *--help* | *-h*)
        printf 'Usage: hs [count] [offset]\n' >&2
        return 0
        ;;
    esac

    case $# in
    0)
        history -i 0
        ;;
    1)
        history -i "$1"
        ;;
    2)
        history -i "$1" "$2"
        ;;
    *)
        printf 'Usage: hs [count] [offset]\n' >&2
        return 1
        ;;
    esac
}

hg() {
    case $* in
    *--help* | *-h*)
        printf 'Usage: hg [count] [offset] pattern\n' >&2
        return 0
        ;;
    esac

    case $# in
    1)
        hs 1 | grep -i -- "$1"
        ;;
    2)
        hs "$1" | grep -i -- "$2"
        ;;
    3)
        hs "$1" "$2" | grep -i -- "$3"
        ;;
    *)
        printf 'Usage: hg [count] [offset] pattern\n' >&2
        return 1
        ;;
    esac
}

pg() {
    case $* in
    *--help* | *-h*)
        printf 'Usage: pg pattern\n' >&2
        return 0
        ;;
    esac

    if [ $# -ne 1 ] || [ -z "$1" ]; then
        printf 'Usage: pg pattern\n' >&2
        return 1
    fi

    ps aux | grep -i --color=always "$1" | grep -v "grep"
}

mkcd() {
    case $* in
    *--help* | *-h*)
        printf 'Usage: mkcd <dir>\n' >&2
        return 0
        ;;
    esac

    if [ -z "$1" ]; then
        printf 'Usage: mkcd <dir>\n' >&2
        return 2
    fi

    mkdir -p -- "$1" && cd -- "$1" || return
}

headc() {
    case $* in
    *--help* | *-h*)
        printf 'Usage: headc [count] file\n' >&2
        return 0
        ;;
    esac

    case $# in
    1)
        bat --paging=never --style=plain -r :10 "$1"
        ;;
    2)
        bat --paging=never --style=plain -r :"$1" "$2"
        ;;
    *)
        printf 'Usage: headc [count] file\n' >&2
        return 1
        ;;
    esac
}

tailc() {
    case $* in
    *--help* | *-h*)
        printf 'Usage: tailc [count] file\n' >&2
        return 0
        ;;
    esac

    case $# in
    1)
        bat --paging=never --style=plain -r -10: "$1"
        ;;
    2)
        bat --paging=never --style=plain -r -"$1": "$2"
        ;;
    *)
        printf 'Usage: tailc [count] file\n' >&2
        return 1
        ;;
    esac
}

get_default_branch() {
    local _branch

    _branch=$(
        git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null |
            sed 's@^refs/remotes/origin/@@'
    )
    if [ -n "$_branch" ]; then
        printf '%s\n' "$_branch"
        return 0
    fi

    git remote set-head origin --auto >/dev/null 2>&1
    _branch=$(
        git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null |
            sed 's@^refs/remotes/origin/@@'
    )
    if [ -n "$_branch" ]; then
        printf '%s\n' "$_branch"
        return 0
    fi

    _branch=$(git symbolic-ref --short HEAD 2>/dev/null)

    if [ -z "$_branch" ] && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        _branch=$(git config --get init.defaultBranch 2>/dev/null || echo "main")
    fi

    if [ -n "$_branch" ] && [ "$_branch" != "HEAD" ]; then
        printf '%s\n' "$_branch"
        return 0
    fi

    return 1
}

gdiffall() {
    local b
    b=$(git branch --show-current 2>/dev/null)
    if [[ -z "$b" ]]; then
        echo "git: not a git repository or not on a branch" >&2
        return 1
    fi

    git fetch --all --prune --quiet

    local remote="origin/$b"
    local stat_out mod_out del_out untracked_out

    stat_out=$(git --no-pager diff "$remote" --stat --color=always 2>/dev/null)
    mod_out=$(git --no-pager diff "$remote" --patch --diff-filter=d --color=always 2>/dev/null)
    del_out=$(git --no-pager diff "$remote" --name-status --diff-filter=DR --color=always 2>/dev/null)
    untracked_out=$(git -c color.status=always status --short 2>/dev/null | grep "^??" || true)

    if [[ -z "$stat_out" && -z "$mod_out" && -z "$del_out" && -z "$untracked_out" ]]; then
        printf "No differences from %s\n" "$remote"
        return 0
    fi

    [[ -n "$stat_out" ]] && printf "%s\n" "$stat_out"

    if [[ -n "$mod_out" ]]; then
        printf "\n--- Modifications ---\n"
        printf "%s\n" "$mod_out"
    fi

    if [[ -n "$del_out" ]]; then
        printf "\n--- Renamed/Deleted ---\n"
        printf "%s\n" "$del_out"
    fi

    if [[ -n "$untracked_out" ]]; then
        printf "\n--- Untracked ---\n"
        printf "%s\n" "$untracked_out"
    fi
}

backup() {
    if [ -z "$1" ]; then
        echo "Error: Please provide a path."
        return 1
    fi

    if [ ! -e "$1" ] && [ ! -L "$1" ]; then
        echo "Error: '$1' does not exist."
        return 1
    fi

    local target="$1"
    local timestamp=$(date +"%Y%m%d-%H%M%S")
    local backup_name="${target}.${timestamp}.bak"

    if [ -e "$backup_name" ] || [ -L "$backup_name" ]; then
        local counter=1
        while [ -e "${target}.${timestamp}_${counter}.bak" ] || [ -L "${target}.${timestamp}_${counter}.bak" ]; do
            ((counter++))
        done
        backup_name="${target}.${timestamp}_${counter}.bak"
    fi

    cp -RP "$target" "$backup_name"
    echo "Created backup: $backup_name"
}
# ──────────────────────────────────────────────
# Git helpers
# ──────────────────────────────────────────────

# Resolve current branch name; prints error and returns 1 if not on a branch
_git_current_branch() {
    local b
    b=$(git branch --show-current 2>/dev/null)
    if [[ -z "$b" ]]; then
        echo "git: not on a branch (detached HEAD?)" >&2
        return 1
    fi
    printf '%s\n' "$b"
}

# Resolve current and default branch in one call; returns "<current>\n<default>"
# Callers split with: current="${pair%%$'\n'*}" / default="${pair##*$'\n'}"
_git_branch_pair() {
    local current default
    current=$(_git_current_branch) || return 1
    default=$(get_default_branch) || {
        echo "git: could not determine default branch" >&2
        return 1
    }
    printf '%s\n%s\n' "$current" "$default"
}

# Shared guard: refuses to run on the default branch
# Pass --force or -f in "$@" to bypass
# Usage: _git_refuse_on_default <current> <default> <display_cmd> [extra args...]
_git_refuse_on_default() {
    local current_branch="$1" default_branch="$2" display_cmd="$3"
    shift 3
    local arg
    for arg in "$@"; do
        [[ "$arg" == "--force" || "$arg" == "-f" ]] && return 0
    done
    if [[ "$current_branch" == "$default_branch" ]]; then
        echo "git: refusing to run on the default branch ($default_branch)" >&2
        [[ -n "$display_cmd" ]] && echo "    $display_cmd" >&2
        echo "    use --force / -f to override" >&2
        return 1
    fi
}

# Amend last commit (no editor)
gca() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git commit --amend --no-edit" "$@" || return 1
    git commit --amend --no-edit
}

# Amend last commit (open editor)
gcae() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git commit --amend" "$@" || return 1
    git commit --amend
}

# Stage everything and amend (no editor)
gaca() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git add . && git commit --amend --no-edit" "$@" || return 1
    git add . && git commit --amend --no-edit
}

# Stage everything and amend (open editor)
gacae() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git add . && git commit --amend" "$@" || return 1
    git add . && git commit --amend
}

# Diff against origin/<current branch> (fetches current branch only)
gdo() {
    local branch
    branch=$(_git_current_branch) || return 1
    git fetch origin "$branch" --quiet 2>/dev/null || true
    git --no-pager diff "origin/$branch" "$@"
}

# Force-push current branch to origin
gpf() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git push --force-with-lease origin $current" "$@" || return 1
    git push --force-with-lease origin "$current"
}

# Force-push current branch to origin, skipping CI (GitLab)
gps() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git push -o ci.skip --force-with-lease origin $current" "$@" || return 1
    git push -o ci.skip --force-with-lease origin "$current"
}

# Force-push current branch to origin, skipping hooks
gpofn() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git push origin --force-with-lease --no-verify $current" "$@" || return 1
    git push origin --force-with-lease --no-verify "$current"
}

# Interactive rebase (fetches all first so remote refs are fresh)
gri() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git rebase -i $*" "$@" || return 1
    git fetch --all --prune --quiet && git rebase -i "$@"
}

# Undo last commit, keep changes staged
grsh() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git reset HEAD~1 --soft" "$@" || return 1
    git reset HEAD~1 --soft
}

# Undo last commit, discard changes
grhh() {
    local pair current default
    pair=$(_git_branch_pair) || return 1
    current="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"
    _git_refuse_on_default "$current" "$default" "git reset HEAD~1 --hard" "$@" || return 1
    git reset HEAD~1 --hard
}

# Checkout the default branch
gcod() {
    local default
    default=$(get_default_branch) || {
        echo "git: could not determine default branch" >&2
        return 1
    }
    git checkout "$default"
}

# Pull --rebase current branch from origin
grb() {
    local branch
    branch=$(_git_current_branch) || return 1
    git pull --rebase origin "$branch"
}

# Switch to default branch, fetch, fast-forward, clean
gre() {
    local default
    default=$(get_default_branch) || {
        echo "git: could not determine default branch" >&2
        return 1
    }
    git checkout "$default" || return 1
    git fetch --all --prune
    git merge --ff-only "origin/$default" || {
        echo "git: fast-forward failed, run 'git status' to inspect" >&2
        return 1
    }
    git clean-all
}

# Delete all local branches already merged into the default branch
gclean() {
    local default
    default=$(get_default_branch) || {
        echo "git: could not determine default branch" >&2
        return 1
    }
    git branch --merged | grep -v '^\*' | grep -v "$default" | xargs -r -n 1 git branch -d
}

# Non-interactive rebase onto origin/<default branch> (fetches default branch only)
grod() {
    local default
    default=$(get_default_branch) || {
        echo "git: could not determine default branch" >&2
        return 1
    }
    git fetch origin "$default" --quiet && git rebase "origin/$default"
}

# Show ahead/behind vs remote tracking branch and default branch (fetches once)
gahead() {
    local pair branch default counts behind ahead
    pair=$(_git_branch_pair) || return 1
    branch="${pair%%$'\n'*}"
    default="${pair##*$'\n'}"

    git fetch --all --prune --quiet

    printf "Branch: %s\n" "$branch"

    local remote="origin/$branch"
    if git rev-parse --verify "$remote" >/dev/null 2>&1; then
        counts=$(git rev-list --left-right --count "${remote}...HEAD")
        behind="${counts%%$'\t'*}"
        ahead="${counts##*$'\t'}"
        printf "Remote:  ↑ %s  ↓ %s  (%s)\n" "$ahead" "$behind" "$remote"
    else
        printf "Remote:  no tracking branch\n"
    fi

    local default_remote="origin/$default"
    if git rev-parse --verify "$default_remote" >/dev/null 2>&1; then
        counts=$(git rev-list --left-right --count "${default_remote}...HEAD")
        behind="${counts%%$'\t'*}"
        ahead="${counts##*$'\t'}"
        printf "Default: ↑ %s  ↓ %s  (%s)\n" "$ahead" "$behind" "$default_remote"
        if [[ "$behind" -gt 0 ]]; then
            printf "  → grod  (git fetch origin %s && git rebase origin/%s)\n" "$default" "$default"
        fi
    else
        printf "Default: %s not found\n" "$default_remote"
    fi
}

# Diff vs origin/<current> with sections per change type (fetches current branch only)
gdiffall() {
    local branch
    branch=$(_git_current_branch) || return 1

    git fetch origin "$branch" --quiet 2>/dev/null || true

    local remote="origin/$branch"
    local stat_out mod_out del_out untracked_out

    stat_out=$(git --no-pager diff "$remote" --stat --color=always 2>/dev/null)
    mod_out=$(git --no-pager diff "$remote" --patch --diff-filter=d --color=always 2>/dev/null)
    del_out=$(git --no-pager diff "$remote" --name-status --diff-filter=DR --color=always 2>/dev/null)
    untracked_out=$(git -c color.status=always status --short 2>/dev/null | grep "^??" || true)

    if [[ -z "$stat_out" && -z "$mod_out" && -z "$del_out" && -z "$untracked_out" ]]; then
        printf "No differences from %s\n" "$remote"
        return 0
    fi

    [[ -n "$stat_out" ]] && printf "%s\n" "$stat_out"

    if [[ -n "$mod_out" ]]; then
        printf "\n--- Modifications ---\n"
        printf "%s\n" "$mod_out"
    fi

    if [[ -n "$del_out" ]]; then
        printf "\n--- Renamed/Deleted ---\n"
        printf "%s\n" "$del_out"
    fi

    if [[ -n "$untracked_out" ]]; then
        printf "\n--- Untracked ---\n"
        printf "%s\n" "$untracked_out"
    fi
}

# Reattach detached HEAD: find remote branch containing current commit, checkout and pull
greattach() {
    if git symbolic-ref HEAD >/dev/null 2>&1; then
        echo "git: HEAD is not detached" >&2
        return 1
    fi

    local branch
    branch=$(git branch -r --contains HEAD 2>/dev/null | grep -v 'HEAD' | head -n 1 | xargs)
    branch="${branch#origin/}"

    if [[ -z "$branch" ]]; then
        echo "git: could not find a remote branch containing $(git rev-parse --short HEAD 2>/dev/null)" >&2
        return 1
    fi

    echo "git: reattaching to $branch"
    git checkout "$branch" && git pull origin "$branch"
}

indigo_mcp() {
    INDIGO_MCP_CONTAINER="indigo-mcp"

    # 1. Check if the Docker Daemon is running
    if ! docker info >/dev/null 2>&1; then
        echo "❌ Docker daemon is not running. Please start Docker."
        return
    fi

    # 2. Check the specific container's state
    # This safely handles hidden states like a container caught in an endless crash loop
    CONTAINER_STATUS=$(docker container inspect -f '{{.State.Status}}' "$INDIGO_MCP_CONTAINER" 2>/dev/null)

    if [ "$CONTAINER_STATUS" = "running" ]; then
        # echo "✅ Docker is active and '$INDIGO_MCP_CONTAINER' is running."
        docker exec -it $INDIGO_MCP_CONTAINER sh
    else
        echo "⚠️ Docker is active, but '$INDIGO_MCP_CONTAINER' is NOT running (Status: ${CONTAINER_STATUS:-not found})."
    fi
}

goto_indigo_workspace() {
    local dir
    case "$1" in
    i)
        dir="indigo"
        ;;
    it)
        dir="indigo-test"
        ;;
    ct)
        dir="captive_test"
        ;;
    rfm)
        dir="rf-mgmt"
        ;;
    mcp)
        dir="mcp/indigo-server"
        ;;
    *)
        dir=""
        ;;
    esac
    cd "$HOME/dev/indigo/$dir"
}
