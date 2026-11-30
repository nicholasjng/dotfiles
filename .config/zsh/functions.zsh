# Interactive helpers, sourced from .zshrc.

# Activate the nearest .venv at or above the current directory.
function va() {
    local d=$PWD
    while [[ ! -f $d/.venv/bin/activate ]]; do
        if [[ $d == / ]]; then
            print -u2 'va: no .venv found'
            return 1
        fi
        d=${d:h}
    done
    source "$d/.venv/bin/activate"
}

function mkcd() {
    mkdir -p -- "$1" && cd -- "$1"
}

# Scratch directory; macOS clears it on reboot.
function tmpcd() {
    cd -- "$(mktemp -d)"
}

# Jump to the repository root; jj wins for colocated repos.
function cdr() {
    local root
    root=$(command jj root --ignore-working-copy 2>/dev/null) \
        || root=$(command git rev-parse --show-toplevel 2>/dev/null) \
        || { print -u2 'cdr: not in a repository'; return 1 }
    cd -- "$root"
}

# fzf pickers that insert at the cursor: ^Xb a bookmark, ^Xj a change ID.
function _jj_pick_insert() {
    [[ -n $1 ]] && LBUFFER+=$1
    zle reset-prompt
}

function jj-pick-bookmark() {
    local pick
    pick=$(command jj bookmark list --ignore-working-copy -T 'if(!remote, name ++ "\n")' 2>/dev/null \
        | fzf --height=40% --reverse \
              --preview 'jj log --ignore-working-copy --color=always --limit 15 -r "::{}"')
    _jj_pick_insert "$pick"
}

function jj-pick-change() {
    local pick
    pick=$(command jj log --ignore-working-copy --no-graph --color=always \
            -T 'change_id.shortest(8) ++ " " ++ separate(" ", local_bookmarks, coalesce(description.first_line(), "(no description)")) ++ "\n"' 2>/dev/null \
        | fzf --ansi --height=40% --reverse \
              --preview 'jj show --ignore-working-copy --color=always --stat {1}')
    _jj_pick_insert "${pick%% *}"
}

if (( $+commands[fzf] && $+commands[jj] )); then
    zle -N jj-pick-bookmark
    zle -N jj-pick-change
    bindkey '^Xb' jj-pick-bookmark
    bindkey '^Xj' jj-pick-change
fi
