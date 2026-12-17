# -------------------------------------------------------------------
# Login shell environment (PATH and tool homes)
# -------------------------------------------------------------------

[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
[[ -r ~/.cargo/env ]] && source ~/.cargo/env

export EDITOR=vim VISUAL=vim

export BUN_INSTALL=$HOME/.bun
export WASMTIME_HOME=$HOME/.wasmtime

# Prepend tool dirs; (N/) drops any that don't exist, -U drops duplicates.
typeset -U path
path=(
  ~/.local/bin(N/)
  ~/.orbstack/bin(N/)
  ~/.opencode/bin(N/)
  $BUN_INSTALL/bin(N/)
  $WASMTIME_HOME/bin(N/)
  /opt/homebrew/opt/libpq/bin(N/)   # keg-only: psql, pg_dump, ...
  $path
)

# Machine-specific, untracked (secrets, local overrides)
[[ -r ~/.zprofile.local ]] && source ~/.zprofile.local
