#!/usr/bin/env bash
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

echo "==> apt"
sudo apt-get update
sudo apt-get upgrade -y
grep -vE '^\s*(#|$)' "$DOTFILES/apt-packages.txt" | xargs sudo apt-get install -y

echo "==> oh-my-zsh"
if [ -d "$HOME/.oh-my-zsh" ]; then
  git -C "$HOME/.oh-my-zsh" pull --ff-only -q
else
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
fi
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
# なければ clone、あれば最新に更新
clone() {
  if [ -d "$2" ]; then git -C "$2" pull --ff-only -q; else git clone --depth 1 "$1" "$2"; fi
}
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
MISE="$HOME/.local/bin/mise"
if [ -x "$MISE" ]; then "$MISE" self-update -y; else curl -fsSL https://mise.run | sh; fi
"$MISE" install   # config.toml に追加されたものを入れる
"$MISE" upgrade   # 入っているものを新しい版に更新する

echo "==> claude code（自動更新されるので、なければ入れるだけ）"
[ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash

echo "done. run: exec zsh"
