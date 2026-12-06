# dotfiles

WSL の Ubuntu をまっさらな状態から開発環境にするための設定とスクリプトです。

## 使い方

```bash
sudo apt update && sudo apt install -y git curl
git clone https://github.com/Mikoshiba-Kyu/dotfiles ~/dotfiles
~/dotfiles/setup.sh
exec zsh
```

## 更新するとき

setup.sh は、なければ入れて、あれば新しい版に更新する。dotfiles に何か追加したときも、全部を最新にしたいときも同じコマンドでよい。

```bash
cd ~/dotfiles && git pull && ./setup.sh
```

## 手動で設定するもの

Git の個人設定と GitHub の認証はリポジトリに入れず、環境ごとに手で設定する。

```bash
git config --global user.name "Mikoshiba-Kyu"
git config --global user.email "40236427+Mikoshiba-Kyu@users.noreply.github.com"
gh auth login
gh auth setup-git
```

Docker は Windows 側の Docker Desktop を使う。Settings → Resources → WSL Integration で、このディストリを ON にする。

プロンプトの powerlevel10k は記号を使うので、Windows Terminal のフォントを Nerd Font にしておく。
setup.sh で docker グループに入るので、反映には PowerShell で `wsl --terminate <ディストリ名>` してから開き直す。

## 中身

| ファイル | 役割 |
| --- | --- |
| `setup.sh` | apt パッケージ、oh-my-zsh と powerlevel10k・プラグイン、設定ファイルのリンク、ログインシェルを zsh に変更、mise と言語の導入、Claude Code（公式インストーラ）の導入。何度実行しても同じ結果になる |
| `apt-packages.txt` | OS レベルのパッケージ（1 行 1 つ、`#` でコメント） |
| `mise/config.toml` | mise で管理する言語・ツール。`~/.config/mise/config.toml` にリンクされる |
| `zsh/zshrc` | `~/.zshrc` にリンクされる。oh-my-zsh（powerlevel10k、mikoshiba-dev-base と同じ構成）と mise の有効化 |
| `bin/xdg-open` | `~/.local/bin/xdg-open` にリンクされる。URL やファイルを Windows の既定のアプリで開く（gh や Claude Code のログイン、開発サーバーの `--open` など） |
| `bash/bashrc` | bash を使うとき用の設定。`~/.bashrc` の末尾から読み込まれる |

## 追加するとき

- OS のパッケージ: `apt-packages.txt` に追記して `sudo apt install`
- 言語・CLI: `mise use -g <tool>@<version>`（リンク先のこのリポジトリが書き換わる）
- 設定ファイル: このリポジトリに置き、`setup.sh` に `link` 行を追加

変更したら commit して push する。

秘密情報（トークン、秘密鍵など）は入れないこと。公開リポジトリです。
