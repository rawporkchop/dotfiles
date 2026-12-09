#!/usr/bin/env bash
# Bootstrap a new Mac: Homebrew + packages, plugin managers, then symlink configs with stow.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
PACKAGES=(zsh tmux aerospace git karabiner alacritty kitty nvim)

if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

brew bundle --file="$DOTFILES/Brewfile"

# tmux plugin manager (press prefix + I inside tmux to install plugins)
[ -d ~/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# zsh plugins sourced from .zshrc
[ -d ~/.zshplugins/zsh-autocomplete ] ||
  git clone --depth 1 https://github.com/marlonrichert/zsh-autocomplete ~/.zshplugins/zsh-autocomplete

# mddog
command -v mddog >/dev/null || curl -fsSL https://mddog.dev/install.sh | sh

# Existing files would make stow refuse; move them aside first.
cd "$DOTFILES"
for pkg in "${PACKAGES[@]}"; do
  (cd "$pkg" && find . -type f ! -name .DS_Store | sed 's|^\./||') | while read -r target; do
    if [ -e ~/"$target" ] && [ ! -L ~/"$target" ]; then
      mv ~/"$target" ~/"$target.pre-dotfiles" && echo "backed up ~/$target"
    fi
  done
  stow -v -t ~ "$pkg"
done

echo "Done. Open a new shell; in tmux press prefix + I to install plugins."
echo "Then run update-aerospace to build AeroSpace (it explains the one-time certificate setup)."
