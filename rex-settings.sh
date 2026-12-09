#!/usr/bin/env bash
# Reapply Rex.app settings that live in the app rather than in ~/.config/rex.
# Needs Rex.app running with Remote Control on (Settings › Server › Client Info).
# Safe to re-run.  Pass --import-themes on a new Mac to import the Rose Pine
# theme files first (importing again would add duplicate themes).
set -euo pipefail

client=$(rex client ls | awk '$0 ~ / app / {print $NF; exit}')
[[ -n "$client" ]] || { echo "Rex.app isn't connected. Open it and try again."; exit 1; }

set_() { rex -C "$client" do "$@" >/dev/null && echo "  ✓ $1 ${2:-}" || echo "  ✗ $1 ${2:-}"; }

themes="$HOME/.config/rex/themes"
if [[ "${1:-}" == "--import-themes" ]]; then
    echo "Importing themes"
    set_ client.theme.import path="$themes/Rose Pine Dawn"
    set_ client.theme.import path="$themes/Rose Pine Moon"
fi

echo "Theme"
set_ client.setting.themes.dark.palette  value="Rose Pine Moon"
set_ client.setting.themes.light.palette value="Rose Pine Dawn"

echo "Interface"
set_ client.setting.interface.appearance.style value=glass
set_ client.setting.interface.appearance.tint  value=true
set_ client.setting.interface.app_icon.selection value=twilight
# Dim unfocused panes a little (reset first so re-running doesn't keep dimming)
set_ client.setting.interface.inactive_panes.content_opacity reset=true
set_ client.setting.interface.inactive_panes.content_opacity decrease=3

echo "Terminal"
set_ client.setting.terminal.typography.font value="JetBrainsMono Nerd Font"
set_ client.setting.terminal.cursor.shaders value=true
set_ client.setting.terminal.cursor.shader  value=frozen
set_ client.setting.terminal.selection.play_animation_on_copy value=true
set_ client.setting.terminal.selection.corners value=true
set_ client.setting.terminal.selection.copy_on_select value=true
set_ client.setting.terminal.scrolling.smooth value=true
set_ client.setting.terminal.keyboard.sequence_hints value=true

echo "Done."
