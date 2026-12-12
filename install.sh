#!/bin/bash
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

# link <repo path> <target>
#
# Symlinks <target> to $DOTFILES/<repo path>, creating parent folders.
# - Target is a real file or folder: skipped with a message, never overwritten.
# - Target is already a symlink (even a broken one): replaced.
# - Source is missing: skipped with a message, no link created.
link() {
  local src="$DOTFILES/$1" dst="$2"
  if [ ! -e "$src" ]; then
    echo "skip $dst: $src does not exist"
    return
  fi
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    echo "skip $dst: real file, not a link"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "$dst -> $src"
}

link codevimrc      "$HOME/.codevimrc"
link gitconfig      "$HOME/.gitconfig"
link gvimrc         "$HOME/.gvimrc"
link lldbinit       "$HOME/.lldbinit"
link ripgreprc      "$HOME/.ripgreprc"
link vimrc          "$HOME/.vimrc"
link zshrc          "$HOME/.zshrc"
link zprofile       "$HOME/.zprofile"
link vim            "$HOME/.vim"
link zsh            "$HOME/.zsh"
link macos/vimrc-os "$HOME/.vimrc-os"
link macos/zshrc-os "$HOME/.zshrc-os"

"$DOTFILES/macos/post-install.sh"
