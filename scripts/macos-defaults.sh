#!/usr/bin/env bash

######################################
# Apply macOS settings that differ from the defaults
#
# Captured from macOS 27.2. Run after `brew bundle` (the Colemak DH layout
# comes from the colemak-dh cask), then log out and back in for keyboard
# and input source changes to take effect.
#
# Not scripted, set by hand: menu bar item layout, per-app notifications,
# login items, computer name, firewall (managed by work enrolment).
######################################

set -euo pipefail

# stop System Settings from overwriting changes made below
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

###### Keyboard

defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g InitialKeyRepeat -int 10
defaults write -g KeyRepeat -int 1
# globe/fn key: do nothing
defaults write com.apple.HIToolbox AppleFnUsageType -int 0

###### Text input

defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticDashSubstitutionEnabled -bool false
defaults write -g NSAutomaticInlinePredictionEnabled -bool false
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write -g NSAutomaticTextCompletionEnabled -bool false
defaults write -g WebAutomaticSpellingCorrectionEnabled -bool false

###### Input sources: Australian + Colemak DH ANSI, Colemak selected

readonly AUSTRALIAN='<dict><key>InputSourceKind</key><string>Keyboard Layout</string><key>KeyboardLayout ID</key><integer>15</integer><key>KeyboardLayout Name</key><string>Australian</string></dict>'
readonly COLEMAK='<dict><key>InputSourceKind</key><string>Keyboard Layout</string><key>KeyboardLayout ID</key><integer>-7379</integer><key>KeyboardLayout Name</key><string>Colemak DH ANSI</string></dict>'
readonly CHAR_PALETTE='<dict><key>Bundle ID</key><string>com.apple.CharacterPaletteIM</string><key>InputSourceKind</key><string>Non Keyboard Input Method</string></dict>'
readonly PRESS_AND_HOLD='<dict><key>Bundle ID</key><string>com.apple.PressAndHold</string><key>InputSourceKind</key><string>Non Keyboard Input Method</string></dict>'

defaults write com.apple.HIToolbox AppleEnabledInputSources -array "$AUSTRALIAN" "$CHAR_PALETTE" "$PRESS_AND_HOLD"
defaults write com.apple.inputsources AppleEnabledThirdPartyInputSources -array "$COLEMAK"
defaults write com.apple.HIToolbox AppleSelectedInputSources -array "$PRESS_AND_HOLD" "$COLEMAK"
defaults write com.apple.HIToolbox AppleCurrentKeyboardLayoutInputSourceID -string "io.github.colemakmods.keyboardlayout.colemakdh.colemakdhansi"

###### Keyboard shortcuts

hotkey() {
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" "$2"
}
hotkey_off() {
  hotkey "$1" '<dict><key>enabled</key><false/></dict>'
}
hotkey_keys() { # id enabled(true|false) ascii keycode modifiers
  hotkey "$1" "<dict><key>enabled</key><$2/><key>value</key><dict><key>parameters</key><array><integer>$3</integer><integer>$4</integer><integer>$5</integer></array><key>type</key><string>standard</string></dict></dict>"
}

# accessibility zoom / contrast shortcuts off
for id in 15 16 17 18 19 20 21 22 23 24 25 26; do hotkey_off "$id"; done
# select previous input source: option+esc
hotkey_keys 60 true 65535 53 524288
# select next input source: off
hotkey_keys 61 false 32 49 786432
# spotlight (cmd+space) and finder search window: off, launcher replaces them
hotkey_keys 64 false 32 49 1048576
hotkey_keys 65 false 32 49 1572864
# mission control: move left/right a space
for id in 79 80 81 82; do hotkey "$id" '<dict><key>enabled</key><true/></dict>'; done
hotkey_keys 164 false 65535 65535 0
hotkey 176 '<dict><key>enabled</key><false/><key>value</key><dict><key>type</key><string>SAE1.0</string></dict></dict>'
hotkey_keys 260 false 65535 53 1048576

###### General

defaults write -g AppleShowAllExtensions -bool true
defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false
# liquid glass: clear
defaults write -g NSGlassTintAmount -float 0
defaults write -g shouldShowRSVPDataDetectors -bool false
defaults write -g com.apple.sound.beep.sound -string "/System/Library/Sounds/Hero.aiff"
defaults write -g com.apple.sound.beep.feedback -int 1
defaults write com.apple.AdLib allowApplePersonalizedAdvertising -bool false
# airdrop: no one
defaults write com.apple.sharingd DiscoverableMode -string "Off"
# hide spotlight from the menu bar
defaults -currentHost write com.apple.Spotlight MenuItemHidden -int 1

###### Trackpad and mouse

defaults write -g com.apple.trackpad.scaling -float 2.5
defaults write -g com.apple.mouse.scaling -float 2
defaults write com.apple.AppleMultitouchMouse MouseButtonMode -string "TwoButton"
defaults write com.apple.driver.AppleBluetoothMultitouch.mouse MouseButtonMode -string "TwoButton"

###### Dock

defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.2
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock showAppExposeGestureEnabled -bool true

dock_app() {
  if [[ -d "$1" ]]; then
    defaults write com.apple.dock persistent-apps -array-add "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$1</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>"
  else
    echo "dock: skipping $1 (not installed)"
  fi
}
dock_folder() { # path arrangement(1 name, 2 date added) showas(0 auto, 2 grid)
  defaults write com.apple.dock persistent-others -array-add "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$1</string><key>_CFURLStringType</key><integer>0</integer></dict><key>file-type</key><integer>2</integer><key>arrangement</key><integer>$2</integer><key>displayas</key><integer>1</integer><key>showas</key><integer>$3</integer></dict><key>tile-type</key><string>directory-tile</string></dict>"
}

defaults write com.apple.dock persistent-apps -array
dock_app "/Applications/Microsoft Outlook.app"
dock_app "/Applications/Microsoft Teams.app"
dock_app "/Applications/Notion.app"
dock_app "/Applications/Beeper Desktop.app"
dock_app "/Applications/Slack.app"
dock_app "/Applications/Helium.app"
dock_app "/Applications/Firefox.app"
dock_app "/Applications/kitty.app"
dock_app "/Applications/ChatGPT.app"

defaults write com.apple.dock persistent-others -array
dock_folder "/Applications/" 1 0
dock_folder "$HOME/Downloads/" 2 2

###### Finder

defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder DisableAllAnimations -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
# list view, search the current folder, new windows open home
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder NewWindowTargetPath -string "file://$HOME/"
# no .DS_Store on network and USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

###### Screenshots

defaults write com.apple.screencapture location -string "$HOME/Downloads"
defaults write com.apple.screencapture location-screenshot -string "$HOME/Downloads"
defaults write com.apple.screencapture location-screenrecording -string "$HOME/Downloads"

###### Window management

defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager StageManagerHideWidgets -bool true
defaults write com.apple.WindowManager HideDesktop -bool true
defaults write com.apple.WindowManager AutoHide -bool true

###### Apply

/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
for app in Dock Finder SystemUIServer; do killall "$app" 2>/dev/null || true; done

echo "Done. Log out and back in for keyboard and input source changes."
