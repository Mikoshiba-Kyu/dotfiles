#!/usr/bin/env bash
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

echo "==> apt"
sudo apt-get update
sudo apt-get upgrade -y
grep -vE '^\s*(#|$)' "$DOTFILES/apt-packages.txt" | xargs sudo apt-get install -y

echo "==> oh-my-zsh"
[ -d "$HOME/.oh-my-zsh" ] || sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
clone() { [ -d "$2" ] || git clone --depth 1 "$1" "$2"; }
clone https://github.com/romkatv/powerlevel10k              "$ZSH_CUSTOM/themes/powerlevel10k"
clone https://github.com/zsh-users/zsh-autosuggestions      "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone https://github.com/zsh-users/zsh-syntax-highlighting  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

echo "==> link"
link() { mkdir -p "$(dirname "$2")"; ln -sfn "$1" "$2"; }
link "$DOTFILES/mise/config.toml" "$HOME/.config/mise/config.toml"
link "$DOTFILES/zsh/zshrc"         "$HOME/.zshrc"
link "$DOTFILES/bin/xdg-open"       "$HOME/.local/bin/xdg-open"

echo "==> bashrc"
LINE="[ -f $DOTFILES/bash/bashrc ] && . $DOTFILES/bash/bashrc"
grep -qxF "$LINE" "$HOME/.bashrc" || echo "$LINE" >> "$HOME/.bashrc"

echo "==> docker group"
sudo groupadd -f docker
sudo usermod -aG docker "$USER"

echo "==> login shell"
ZSH_PATH="$(command -v zsh)"
[ "$(getent passwd "$USER" | cut -d: -f7)" = "$ZSH_PATH" ] || sudo chsh -s "$ZSH_PATH" "$USER"

echo "==> mise"
[ -x "$HOME/.local/bin/mise" ] || curl -fsSL https://mise.run | sh
"$HOME/.local/bin/mise" install

echo "==> claude code"
[ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash

echo "done. run: exec zsh"
