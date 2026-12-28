#!/usr/bin/env zsh

if [[ $(uname) == "Linux" ]]; then
  sudo apt update -y
  sudo apt upgrade -y
  sudo apt autoremove -y
  sudo apt clean
  sudo apt full-upgrade -y
  do-release-upgrade -c
  fwupdmgr get-upgrades
fi

# brew (mise 自体も brew で管理しているので先に実行)
# Brewfile にあって未導入の Formula / Cask を入れる (NO_UPGRADE で、導入済みのものは更新しない)
# Formula と自動更新機能のない Cask を更新する
# (自動更新機能を持つ Cask は各アプリに任せる。呼び出し元のシェルに依存しないようここでも指定)
# Brewfile にない Formula / Cask は削除する
echo "=== brew ==="
HOMEBREW_BUNDLE_NO_UPGRADE=1 brew bundle --file=$DOTFILES/Brewfile
HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1 brew upgrade --yes
brew bundle cleanup --force --formula --cask --file=$DOTFILES/Brewfile
brew autoremove
brew cleanup

# zshrc で使うキャッシュファイルの再生成
echo "=== zsh cache ==="
if [[ $(uname) == "Darwin" ]]; then
  brew shellenv > $DOTFILES/zsh/brew.shellenv.mac.zsh
elif [[ $(uname) == "Linux" ]]; then
  brew shellenv > $DOTFILES/zsh/brew.shellenv.linux.zsh
fi
# op は mac だけに入れている (ない環境で実行すると空のファイルができる)
if [[ -x "$(command -v op)" ]]; then
  op completion zsh > $DOTFILES/zsh/op.completion.zsh
fi

# mise (brew の後に実行)
echo "=== mise ==="
mise completion zsh > $DOTFILES/zsh/mise.completion.zsh
mise upgrade --bump
mise prune -y

if [[ -d $DOTFILES ]]; then
  (
    echo "=== fetch dotfiles ==="
    cd $DOTFILES
    git f
  )
fi

if [[ -d $DEV/jxck.io ]]; then
  (
    echo "=== fetch jxck.io ==="
    cd $DEV/jxck.io
    git f
    npm ci
  )
fi

echo "=== cleanup.sh ==="
cleanup.sh

echo "=== done ==="
