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
