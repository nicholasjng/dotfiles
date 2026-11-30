# dotfiles

My personal dotfiles for macOS.

## Installation

```sh
git clone https://github.com/nicholasjng/dotfiles
cd dotfiles
bash bootstrap.sh
```

The script uses its own directory by default, wherever you clone the repo.
To use another checkout, set `DOTFILES_DIR`:

```sh
DOTFILES_DIR=/path/to/dotfiles bash bootstrap.sh
```

## Anatomy

Config files live under `.config/` in the repo, and mirror the XDG layout in `$HOME`. The bootstrap script:

1. Installs Homebrew if needed and installs packages from `Brewfile`.
2. Initialises git submodules (zsh plugins — zsh-autosuggestions, zsh-syntax-highlighting).
3. Moves existing files and symlinks into a unique directory under `$XDG_STATE_HOME/dotfiles-backup` (default `~/.local/state/dotfiles-backup`). Previous backups are preserved.
4. Creates symlinks from `$HOME` into the repo. Re-running leaves correct links in place.
5. Installs the Rust tools listed in `Cargofile` that aren't installed yet (see [Rust tools](#rust-tools)).

`.zshenv` sets `ZDOTDIR=$HOME/.config/zsh`, so zsh loads `.zprofile` and `.zshrc` from there instead of `$HOME`.

The shell prompt is `jj-prompt` (`.config/zsh/plugins/jj-prompt`), a small dependency-free zsh prompt with first-class [jj](https://github.com/jj-vcs/jj) support and a git fallback.

Commit descriptions show the first line, truncated with `…` to at most 50 display
columns or half the terminal width, whichever is smaller. Set
`JJPROMPT_MAX_DESCRIPTION_LENGTH=30` in `.zshrc` before the prompt loads to change
the limit. `JJPROMPT_SYMBOL` changes the prompt symbol, and
`JJPROMPT_MAX_EXEC_TIME` sets the duration threshold in seconds (default 5).

Run `zsh_update_plugins` to update the plugin submodules to their upstream tips.
Commit the changed submodule references to keep other installations in sync.

## Shell helpers

`.config/zsh/functions.zsh` defines a few interactive helpers:

- `va` activates the nearest `.venv` at or above the current directory.
- `mkcd DIR` creates a directory and enters it; `tmpcd` does the same for a fresh temporary one.
- `cdr` jumps to the repository root (jj or git).
- `reload` replaces the shell with a fresh login shell.

Key bindings: `Ctrl-X Ctrl-E` edits the command line in `$EDITOR`, `Ctrl-X b`
inserts a jj bookmark picked with fzf, and `Ctrl-X j` inserts a jj change ID.

History is kept in `$XDG_STATE_HOME/zsh/history` (default `~/.local/state/zsh/history`),
outside the repo.

The jj config adds two aliases: `jj sync` fetches and rebases the current branch
onto `trunk()`, and `jj ship` advances the nearest bookmark and pushes it.
Arguments to `jj ship` go to `jj bookmark advance`, e.g. `jj ship --to @-`.

## Rust tools

`Cargofile` lists Rust tools built from source, one git repo per line, like
`Brewfile` does for Homebrew packages. Run `cargo-sync` (or `cargo sync`) to
install all of them and bring each up to date with its repo's default branch.
Cargo rebuilds a tool only when that branch has moved since the last install.

- `cargo-sync --missing` installs only the tools that aren't installed yet.
  Bootstrap runs this.
- `cargo-sync --force` rebuilds every tool.

Binaries go to `~/.cargo/bin`, or to `$CARGO_INSTALL_ROOT/bin` if that is set.
Fetches go through the system `git`, so private repos work with your ssh
agent. List them with an `ssh://git@github.com/...` URL, because cargo doesn't
accept the `git@github.com:...` form. To add a tool, append its repo URL to
`Cargofile`. If the repo has several binary packages, add the package name
after the URL.

## Helix

Run `helix-build` after bootstrap to build and install `hx` from upstream master.
Set `HELIX_SRC` to use a source directory other than `~/.local/src/helix`.
The script refuses to reset a checkout with local changes or commits that differ
from its recorded `origin/master` tip. It uses Cargo's lockfile and builds the
grammars selected in `.config/helix/languages.toml`.

The runtime directory is embedded in the binary at build time, following
[Helix's source-build instructions](https://docs.helix-editor.com/building-from-source.html),
so custom source locations also work outside a login shell. Re-run `helix-build`
to apply this to an existing installation. `HELIX_RUNTIME` can override that path.

## Zed

Zed [prefers Python language servers installed in the selected virtual environment](https://zed.dev/docs/languages/python#how-zed-uses-python-toolchains).
To explicitly use the project's `.venv` binaries, open `.zed/settings.json`,
type `zed-local-python` inside the top-level braces, and select the snippet
completion. Bootstrap installs this [JSON snippet](.config/zed/snippets/json.json).
If the file already has an `lsp` section, merge the entries into it.
Both `.venv/bin/ty` and `.venv/bin/ruff` must exist.

For copying directly:

```json
{
  "lsp": {
    "ty": {
      "binary": {
        "path": ".venv/bin/ty",
        "arguments": ["server"]
      }
    },
    "ruff": {
      "binary": {
        "path": ".venv/bin/ruff",
        "arguments": ["server"]
      }
    }
  }
}
```
