#!/bin/bash

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

zsh -c 'source $HOME/.zshrc; ln -nfs $PWD/zsh/envs.zsh $ZSH_CUSTOM/envs.zsh'

if [ ! -d /opt/homebrew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

brew bundle --file=$PWD/Brewfile

zsh -c 'source $HOME/.zshrc; ln -nfs $PWD/zsh/mise.zsh $ZSH_CUSTOM/mise.zsh; ln -nfs $PWD/zsh/aliases.zsh $ZSH_CUSTOM/aliases.zsh'

ln -nfs $PWD/cursor/settings.json $HOME/Library/Application\ Support/Cursor/User/settings.json
ln -nfs $PWD/gitconfig $HOME/.gitconfig
ln -nfs $PWD/gemrc $HOME/.gemrc
ln -nfs $PWD/irbrc $HOME/.irbrc
ln -nfs $PWD/rspec $HOME/.rspec

mkdir -p "$HOME/.config/rex"
ln -nfs $PWD/rex/init.lua $HOME/.config/rex/init.lua
bash $PWD/rex/defaults.sh

mkdir -p "$HOME/.omp/agent/extensions"
for ext in $PWD/omp/extensions/*.ts; do
  ln -nfs "$ext" "$HOME/.omp/agent/extensions/$(basename "$ext")"
done

defaults write NSGlobalDomain AppleKeyboardUIMode -int 2
defaults write -g ApplePressAndHoldEnabled -bool false

mkdir -p "$HOME/Library/LaunchAgents"

for plist in $PWD/launchd/*.plist; do
  name=$(basename "$plist" .plist)
  cp "$plist" "$HOME/Library/LaunchAgents/$name.plist"
  launchctl bootout gui/$(id -u)/$name 2>/dev/null || true
  launchctl bootstrap gui/$(id -u) "$HOME/Library/LaunchAgents/$name.plist"
done
