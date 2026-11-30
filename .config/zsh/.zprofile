if [[ -z "$EDITOR" ]]; then
  export EDITOR='hx'
fi
if [[ -z "$VISUAL" ]]; then
  export VISUAL='hx'
fi
if [[ -z "$PAGER" ]]; then
  export PAGER='less'
fi

if [[ -z "$LANG" ]]; then
  export LANG='en_US.UTF-8'
fi

export LC_ALL=en_US.UTF-8

typeset -gU cdpath fpath mailpath path

# Before building path: shellenv puts Homebrew's dirs first.
() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [[ -x $brew ]] && { eval "$($brew shellenv)"; return }
  done
}

path=(
  $HOME/{,s}bin(N)
  $HOME/.local/bin
  $HOME/.cargo/bin
  /opt/{homebrew,local}/{,s}bin(N)
  /usr/local/{,s}bin(N)
  $path
)

# -X disables screen clearing and mouse-wheel scrolling.
if [[ -z "$LESS" ]]; then
  export LESS='-g -i -M -R -S -w -X -z-4'
fi

if [[ -z "$LESSOPEN" ]] && (( $#commands[(i)lesspipe(|.sh)] )); then
  export LESSOPEN="| /usr/bin/env $commands[(i)lesspipe(|.sh)] %s 2>&-"
fi

if [[ -z "$MANPAGER" ]] && (( $+commands[bat] )); then
  export MANPAGER='bat -plman'
fi

# Drop stale PATH entries injected by macOS path_helper.
() {
  local -a kept
  local dir
  for dir in $path; do
    [[ -d $dir ]] && kept+=$dir
  done
  path=($kept)
}
