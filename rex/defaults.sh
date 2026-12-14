#!/bin/bash
# Rex.app preferences (theme, font, layout). Quit Rex before running: the app
# rewrites its defaults on quit.
set -e

dir=$(cd "$(dirname "$0")" && pwd)
domain=com.superlogical.rex

defaults write $domain Workspace.customThemes -data "$(xxd -p "$dir/themes.json" | tr -d '\n')"
defaults write $domain Workspace.appearance -string dark
defaults write $domain Workspace.darkThemeID -string custom-E6CAD14D-D2FD-49C6-AEE6-706DBD51BA1C
defaults write $domain Workspace.lightThemeID -string merino-light
defaults write $domain Workspace.interfaceStyle -string blendTheme
defaults write $domain Workspace.tintsPanesWithProgramBackground -bool true
defaults write $domain Workspace.usesPaneGlass -bool false
defaults write $domain Workspace.prefersSampledPaneRim -bool false
defaults write $domain Workspace.showsActivePaneBorder -bool false
defaults write $domain Workspace.activePaneBorderColor -string accent
defaults write $domain Workspace.animationStyle -string off
defaults write $domain Workspace.cursorShadersEnabled -bool false

defaults write $domain Workspace.terminalFontName -string "Hack Nerd Font Mono"
defaults write $domain Workspace.terminalFontPointSize -float 15
defaults write $domain Workspace.terminalCellHeightPercent -float 3
defaults write $domain Workspace.terminalFontSmoothing -bool false
defaults write $domain Workspace.terminalUsesDisplayP3 -bool false

defaults write $domain Workspace.tabStyle -string vertical
defaults write $domain Workspace.tabBarEdge -string top
defaults write $domain Workspace.tabIconTintMode -string off
defaults write $domain Workspace.tabsFillAvailableSpace -bool false
defaults write $domain Workspace.sidebarPosition -string left
defaults write $domain Workspace.sidebarCollapsed -bool true
defaults write $domain Workspace.sidebarWidth -float 480
defaults write $domain Workspace.sidebarTextPointSize -float 14
defaults write $domain Workspace.sidebarShowsActivity -bool false
defaults write $domain Workspace.activityGrouping -string priority
defaults write $domain Workspace.listSearchVimMotions -bool false

defaults write $domain rex.agents.names-sessions -bool true
defaults write $domain rex.client.remoteControl -bool true
defaults write $domain rex.server.automatic-restart-enabled -bool true
defaults write $domain rex.server.tailnet-enabled -bool true
