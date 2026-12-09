#!/usr/bin/env bash
# Prepare a downloaded video as a wallpaper: ./convert.sh IN.mp4 ~/.wallpapers/day.mp4 [mbps] [keep-every-nth-frame]
# Defaults: 12 Mbps HEVC, keep every 2nd frame (60fps -> 30fps; pass 1 for 30fps sources).
set -euo pipefail
cd "$(dirname "$0")"
cache="$HOME/.cache/wallpaper"
mkdir -p -m 700 "$cache"
bin="$cache/wallconv"
[[ "$bin" -nt wallconv.swift ]] || swiftc -O wallconv.swift -o "$bin"
"$bin" "$@"
