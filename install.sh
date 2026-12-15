#!/bin/bash
# Usage: ./install.sh [component ...]
# Without arguments, installs everything.

cd "$(dirname "$0")" || exit 1

ALL="brew zsh links rex omp macos launchd"

install_brew() {
  if [ ! -d /opt/homebrew ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi

  brew bundle --file=$PWD/Brewfile
}

install_zsh() {
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi

  zsh -c 'source $HOME/.zshrc; for f in envs mise aliases; do ln -nfs $PWD/zsh/$f.zsh $ZSH_CUSTOM/$f.zsh; done'
}

install_links() {
  ln -nfs $PWD/cursor/settings.json $HOME/Library/Application\ Support/Cursor/User/settings.json
  ln -nfs $PWD/gitconfig $HOME/.gitconfig
  ln -nfs $PWD/gemrc $HOME/.gemrc
  ln -nfs $PWD/irbrc $HOME/.irbrc
  ln -nfs $PWD/rspec $HOME/.rspec
}

install_rex() {
  mkdir -p "$HOME/.config/rex"
  ln -nfs $PWD/rex/init.lua $HOME/.config/rex/init.lua
  bash $PWD/rex/defaults.sh
}

install_omp() {
  mkdir -p "$HOME/.omp/agent/extensions" "$HOME/.omp/agent/themes"
  ln -nfs $PWD/omp/config.yml $HOME/.omp/agent/config.yml
  for ext in $PWD/omp/extensions/*.ts; do
    ln -nfs "$ext" "$HOME/.omp/agent/extensions/$(basename "$ext")"
  done
  for theme in $PWD/omp/themes/*.json; do
    ln -nfs "$theme" "$HOME/.omp/agent/themes/$(basename "$theme")"
  done
}

install_macos() {
  defaults write NSGlobalDomain AppleKeyboardUIMode -int 2
  defaults write -g ApplePressAndHoldEnabled -bool false
}

install_launchd() {
  mkdir -p "$HOME/Library/LaunchAgents"

  for plist in $PWD/launchd/*.plist; do
    name=$(basename "$plist" .plist)
    cp "$plist" "$HOME/Library/LaunchAgents/$name.plist"
    launchctl bootout gui/$(id -u)/$name 2>/dev/null || true
    launchctl bootstrap gui/$(id -u) "$HOME/Library/LaunchAgents/$name.plist"
  done
}

targets=("$@")
[ ${#targets[@]} -eq 0 ] && read -ra targets <<< "$ALL"

for t in "${targets[@]}"; do
  if ! declare -F "install_$t" > /dev/null; then
    echo "unknown component: $t (available: $ALL)" >&2
    exit 1
  fi
done

PS4='  $ '

for t in "${targets[@]}"; do
  echo "==> $t"
  set -x
  "install_$t"
  { set +x; } 2> /dev/null
done
