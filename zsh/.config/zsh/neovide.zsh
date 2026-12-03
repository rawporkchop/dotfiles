# Neovide single-instance wrapper
# Source this from ~/.zshrc:   source ~/path/to/neovide.zsh
#
#   neovide              -> focus/start the shared instance
#   neovide a.txt b.txt  -> open files as new tabs in the running instance
#                           (or start Neovide with them if none is running)
#   neovide -<anything>  -> flags present: bypass the wrapper, run real neovide
#   neovide! ...         -> always start a fresh, separate instance

NEOVIDE_SOCK="${NEOVIDE_SOCK:-${TMPDIR:-/tmp}/neovide-${USER}.sock}"

_neovide_alive() {
  [[ -S "$NEOVIDE_SOCK" ]] &&
    nvim --server "$NEOVIDE_SOCK" --remote-expr '1' &>/dev/null
}

neovide() {
  # Any flag -> hand everything to the real binary untouched.
  local arg
  for arg in "$@"; do
    [[ "$arg" == -* ]] && { command neovide "$@"; return; }
  done

  if _neovide_alive; then
    if (( $# )); then
      # :A = absolute path, so files resolve from *this* shell's cwd.
      nvim --server "$NEOVIDE_SOCK" --remote-tab "${@:A}"
    fi
    # Bring the window to the front where we can. Backgrounded: `open -a`
    # goes through LaunchServices and can block the prompt for ~0.5–1s.
    if [[ "$OSTYPE" == darwin* ]]; then
      { open -a Neovide &>/dev/null } &!
    fi
  else
    rm -f "$NEOVIDE_SOCK"   # clear a stale socket from a crashed instance
    command neovide "$@" -- --listen "$NEOVIDE_SOCK" &!
  fi
}

# Escape hatch: a separate instance that doesn't claim the shared socket.
neovide!() { command neovide "$@" &! }
