#!/usr/bin/env bash
# Dotfiles installer — installs missing tools, then symlinks configs into this repo.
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

clone() {
    [ -d "$2" ] || git clone --depth 1 "$1" "$2"
}

[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
if ! command -v brew >/dev/null; then
    echo "Homebrew is missing. Install it from https://brew.sh, then re-run this script."
    exit 1
fi

echo "==> Installing missing tools"
# Only install what's missing: a plain "brew install" also upgrades existing tools
for formula in tmux cmake neovim ripgrep zoxide eza bat fd lazygit pyenv fzf thefuck; do
    brew list --formula "$formula" >/dev/null 2>&1 || brew install "$formula"
done
[ -d /Applications/Ghostty.app ] || brew install --cask ghostty
[ -e "$HOME/Library/Fonts/IosevkaNerdFont-Regular.ttf" ] || brew install --cask font-iosevka-nerd-font
[ -f "$HOME/.fzf.zsh" ] || "$(brew --prefix fzf)/install" --key-bindings --completion --no-update-rc --no-bash --no-fish

echo "==> Installing Oh My Zsh, theme and plugins"
OMZ="$HOME/.oh-my-zsh"
clone https://github.com/ohmyzsh/ohmyzsh.git "$OMZ"
clone https://github.com/romkatv/powerlevel10k.git "$OMZ/custom/themes/powerlevel10k"
clone https://github.com/zsh-users/zsh-autosuggestions.git "$OMZ/custom/plugins/zsh-autosuggestions"
clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$OMZ/custom/plugins/zsh-syntax-highlighting"

echo "==> Linking zsh"
link "$DOTFILES/zsh/.zshrc"              "$HOME/.zshrc"
if [ -f "$DOTFILES/zsh/.p10k.zsh" ]; then
    link "$DOTFILES/zsh/.p10k.zsh"       "$HOME/.p10k.zsh"
fi

echo "==> Linking tmux"
link "$DOTFILES/tmux/.tmux.conf"         "$HOME/.tmux.conf"

echo "==> Linking ghostty"
link "$DOTFILES/ghostty/config"          "$HOME/.config/ghostty/config"
link "$DOTFILES/ghostty/ghostty-tmux.sh" "$HOME/ghostty-tmux.sh"

echo "==> Installing tmux plugins"
clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
# Separate tmux server, so running sessions are left alone
tmux -L dotfiles-install -f /dev/null new-session -d /bin/sh
trap 'tmux -L dotfiles-install kill-server 2>/dev/null || true' EXIT
tmux -L dotfiles-install set-environment -g TMUX_PLUGIN_MANAGER_PATH "$HOME/.tmux/plugins/"
tmux -L dotfiles-install run-shell "'$HOME/.tmux/plugins/tpm/bin/install_plugins'"

echo ""
if [ ! -d "$HOME/VulkanSDK/1.4.341.1" ]; then
    echo "Vulkan SDK 1.4.341.1 must be installed by hand into ~/VulkanSDK: https://vulkan.lunarg.com/sdk/home"
fi
echo "Done. If anything was backed up, find it in: $BACKUP"
