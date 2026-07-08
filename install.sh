#!/usr/bin/env bash
# Dotfiles installer — creates symlinks from real locations into this repo.
# Safe to re-run: backs up any existing file before replacing.
# Usage: bash install.sh

set -e

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d%H%M%S)"

link() {
    local src="$1"   # path inside dotfiles/
    local dst="$2"   # where the OS / app expects the file

    # Already the right symlink — nothing to do
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        echo "  ok  $dst"
        return
    fi

    # Back up anything real that's in the way
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$BACKUP"
        cp -a "$dst" "$BACKUP/"
        rm -rf "$dst"
        echo "  backed up $dst -> $BACKUP/"
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  linked $dst -> $src"
}

echo "==> Linking zsh"
link "$DOTFILES/zsh/.zshrc"              "$HOME/.zshrc"

echo "==> Linking tmux"
link "$DOTFILES/tmux/.tmux.conf"         "$HOME/.tmux.conf"

echo "==> Linking ghostty"
link "$DOTFILES/ghostty/config"          "$HOME/.config/ghostty/config"
link "$DOTFILES/ghostty/ghostty-tmux.sh" "$HOME/ghostty-tmux.sh"

echo ""
echo "Done. If anything was backed up, find it in: $BACKUP"
