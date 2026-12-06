# dotfiles

WSL の Ubuntu をまっさらな状態から開発環境にするための設定とスクリプトです。

## 新規構築

```bash
sudo apt update && sudo apt install -y git curl
git clone https://github.com/Mikoshiba-Kyu/dotfiles ~/dotfiles
~/dotfiles/setup.sh
exec zsh
```

## 更新

```bash
cd ~/dotfiles && git pull && ./setup.sh
```
