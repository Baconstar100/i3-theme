#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Updating apt package index..."
sudo apt-get update

echo "==> Installing i3 desktop environment & utilities..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    x11-xserver-utils \
    x11-utils \
    i3-wm \
    i3lock \
    i3status \
    alacritty \
    polybar \
    picom \
    rofi \
    dunst \
    libnotify-bin \
    feh \
    fonts-jetbrains-mono \
    fonts-font-awesome \
    git \
    curl

echo "==> Creating target directories..."
mkdir -p "$HOME/.config" "$HOME/.local" "$DOTFILES_DIR/rofi"

echo "==> Symlinking configuration directories..."
for dir in alacritty i3 picom polybar rofi; do
    if [ -d "$DOTFILES_DIR/$dir" ]; then
        if [ -e "$HOME/.config/$dir" ] && [ ! -L "$HOME/.config/$dir" ]; then
            mv "$HOME/.config/$dir" "$HOME/.config/${dir}.bak.$(date +%s)"
        fi
        ln -sfn "$DOTFILES_DIR/$dir" "$HOME/.config/$dir"
        echo "Linked ~/.config/$dir -> $DOTFILES_DIR/$dir"
    fi
done

if [ -d "$DOTFILES_DIR/bin" ]; then
    if [ -e "$HOME/.local/bin" ] && [ ! -L "$HOME/.local/bin" ]; then
        mv "$HOME/.local/bin" "$HOME/.local/bin.bak.$(date +%s)"
    fi
    ln -sfn "$DOTFILES_DIR/bin" "$HOME/.local/bin"
    chmod +x "$DOTFILES_DIR/bin/"* 2>/dev/null || true
    echo "Linked ~/.local/bin -> $DOTFILES_DIR/bin"
fi

if [ -f "$DOTFILES_DIR/.Xresources" ]; then
    if [ -e "$HOME/.Xresources" ] && [ ! -L "$HOME/.Xresources" ]; then
        mv "$HOME/.Xresources" "$HOME/.Xresources.bak.$(date +%s)"
    fi
    ln -sfn "$DOTFILES_DIR/.Xresources" "$HOME/.Xresources"
    echo "Linked ~/.Xresources -> $DOTFILES_DIR/.Xresources"
fi

if [ -x "$DOTFILES_DIR/polybar/launch.sh" ]; then
    chmod +x "$DOTFILES_DIR/polybar/launch.sh"
fi

echo "==> Applying Xresources & Synthweave theme..."
if [ -n "${DISPLAY:-}" ] && [ -f "$HOME/.Xresources" ]; then
    xrdb -merge "$HOME/.Xresources"
fi

if [ -x "$HOME/.local/bin/apply-theme.sh" ]; then
    "$HOME/.local/bin/apply-theme.sh"
fi

echo "==> Setup complete!"
