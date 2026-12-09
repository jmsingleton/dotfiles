#!/usr/bin/env bash
# Always-on Rex forwards from this Mac, as LaunchAgents (restart if they drop):
#   local.rex-tunnel-langfuse  localhost:3000 -> moonbloom's Langfuse
#   local.rex-agent-mediaserver  this Mac's SSH agent -> terminals in the mediaserver session
# Not moonbloom: Hermes runs unattended as the same account and could use the agent.
set -euo pipefail
REX="$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"

agent() { # label, shell command
  local plist="$HOME/Library/LaunchAgents/$1.plist"
  cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$1</string>
  <key>ProgramArguments</key><array><string>/bin/sh</string><string>-c</string><string>$2</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>30</integer>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/$1.log</string>
</dict></plist>
PLIST
  launchctl bootout "gui/$(id -u)/$1" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$plist"
  echo "loaded $1"
}

agent local.rex-tunnel-langfuse "exec '$REX' -S moonbloom forward new -L 127.0.0.1:3000:localhost:3000"
agent local.rex-agent-mediaserver "/usr/bin/ssh-add --apple-load-keychain -q; exec '$REX' -S mediaserver forward ssh-agent -s mediaserver"
