#!/usr/bin/env bash
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

echo "==> apt"
sudo apt-get update
sudo apt-get upgrade -y
grep -vE '^\s*(#|$)' "$DOTFILES/apt-packages.txt" | xargs sudo apt-get install -y

echo "==> link"
link() { mkdir -p "$(dirname "$2")"; ln -sfn "$1" "$2"; }
link "$DOTFILES/mise/config.toml" "$HOME/.config/mise/config.toml"

echo "==> bashrc"
LINE="[ -f $DOTFILES/bash/bashrc ] && . $DOTFILES/bash/bashrc"
grep -qxF "$LINE" "$HOME/.bashrc" || echo "$LINE" >> "$HOME/.bashrc"

echo "==> docker group"
sudo groupadd -f docker
sudo usermod -aG docker "$USER"

echo "==> mise"
[ -x "$HOME/.local/bin/mise" ] || curl -fsSL https://mise.run | sh
"$HOME/.local/bin/mise" install

echo "done. run: exec bash"
