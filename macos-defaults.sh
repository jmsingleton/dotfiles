#!/usr/bin/env bash
# macOS system settings for a tiling (AeroSpace) desktop. Safe to re-run.
# Some changes (separate Spaces, key repeat) need a log out to take effect.
set -euo pipefail

[[ "$(uname)" == "Darwin" ]] || { echo "macOS only"; exit 1; }

# Keyboard: fast repeat, no press-and-hold accent popup
defaults write NSGlobalDomain KeyRepeat -int 1
defaults write NSGlobalDomain InitialKeyRepeat -int 10
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Dock: auto-hide instantly, no recents, only the apps we use
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.2
defaults write com.apple.dock tilesize -int 45
defaults write com.apple.dock show-recents -bool false

dock_apps=(Ghostty "Google Chrome" Slack Obsidian Discord)
tiles=()
for app in "${dock_apps[@]}"; do
    path="/Applications/$app.app"
    [[ -d "$path" ]] || continue
    tiles+=("<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>file://${path// /%20}/</string><key>_CFURLStringType</key><integer>15</integer></dict></dict><key>tile-type</key><string>file-tile</string></dict>")
done
defaults write com.apple.dock persistent-apps -array "${tiles[@]}"

# Spaces / Mission Control, as AeroSpace recommends
defaults write com.apple.spaces spans-displays -bool true     # "Displays have separate Spaces" off
defaults write com.apple.dock mru-spaces -bool false          # don't reorder Spaces by recent use
defaults write com.apple.dock expose-group-apps -bool true    # group windows by app in Mission Control

# Desktop: no widgets, no drive icons, wallpaper click doesn't hide windows
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager StageManagerHideWidgets -bool true
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false

killall Dock Finder 2>/dev/null || true
echo "Done. Log out and back in for Spaces and key repeat changes."
