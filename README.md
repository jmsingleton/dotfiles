# Dotfiles

Arch Linux + Hyprland desktop with Rose Pine Moon theming throughout.

## Stack

| Layer | Tool |
|-------|------|
| OS | Arch Linux (BTRFS, systemd-boot) |
| Window Manager | Hyprland |
| Bar | Waybar |
| Terminal | Ghostty |
| Shell | Fish |
| Editor | Helix |
| Launcher | Rofi |
| Notifications | Dunst |
| Lock Screen | Hyprlock |
| Idle | Hypridle |
| Login | SDDM (sugar-dark) |
| Wallpaper | Hyprpaper + mpvpaper (day/night) |
| Logout | wlogout |

## CLI Tools

| Command | Tool | Replaces |
|---------|------|----------|
| `ls` | eza | ls |
| `cat` | bat | cat |
| `cd`/`z` | zoxide | cd |
| `du` | dust | du |
| `lg` | lazygit | git TUI |
| `hx` | helix | vim/nano |
| `btop` | btop | htop |
| `rg` | ripgrep | grep |
| `fd` | fd | find |
| `fzf` | fzf | — |
| `tldr` | tldr | man |

## Keybindings

### Apps
| Keys | Action |
|------|--------|
| `Super + Q` | Terminal (Ghostty) |
| `Super + B` | Browser (Firefox) |
| `Super + R` | App launcher (Rofi) |
| `Super + E` | File manager (Dolphin) |
| `Super + Escape` | Lock screen |
| `Super + G` | Clipboard history |

### Windows
| Keys | Action |
|------|--------|
| `Super + H/J/K/L` | Move focus (vim keys) |
| `Super + Shift + H/J/K/L` | Move window |
| `Super + Ctrl + H/J/K/L` | Resize window |
| `Super + C` | Close window |
| `Super + V` | Toggle floating |
| `Super + F` | Fullscreen |
| `Super + T` | Toggle split |
| `Super + 1-0` | Switch workspace |
| `Super + Shift + 1-0` | Move window to workspace |
| `Super + S` | Scratchpad |

### Screenshots & Recording
| Keys | Action |
|------|--------|
| `Print` | Select area to clipboard |
| `Shift + Print` | Full screen to clipboard |
| `Super + Print` | Select area to file |
| `Super + Shift + Print` | Full screen to file |
| `Super + Alt + Print` | Select area + annotate (swappy) |
| `Super + F9` | Start/stop screen recording |
| `Super + F10` | Stop recording |

### Fish Abbreviations
| Abbr | Expands to |
|------|------------|
| `gs` | `git status` |
| `gd` | `git diff` |
| `gl` | `git log --oneline -20` |
| `gp` | `git push` |
| `gc` | `git commit` |
| `ga` | `git add` |
| `gco` | `git checkout` |
| `gb` | `git branch` |
| `pacs` | `sudo pacman -S` |
| `pacr` | `sudo pacman -Rns` |
| `pacq` | `pacman -Qs` |
| `cct` | Start Claude Code in tmux |

## macOS (AeroSpace)

Same layout as Hyprland with **`Alt` in place of `Super`**. Windows tile
automatically; small utility apps (System Settings, Calculator, Zoom…) float.

| Keys | Action |
|------|--------|
| `Alt + Q / B / E / R` | Ghostty / Chrome / Finder / Raycast |
| `Alt + G` | Clipboard history (Raycast) |
| `Alt + Escape` | Sleep display (locks) |
| `Alt + H/J/K/L` | Move focus |
| `Alt + Shift + H/J/K/L` | Move window |
| `Ctrl + Alt + H/J/K/L` | Resize (Caps Lock = Ctrl) |
| `Alt + C` | Close window |
| `Alt + V` | Toggle floating |
| `Alt + F` | Fullscreen |
| `Alt + T` | Flip split direction (side-by-side ⇄ stacked) |
| `Alt + ,` | Accordion layout (windows overlap, one visible) |
| `Alt + Shift + R` | Even out window sizes |
| `Alt + 1-0` | Switch workspace |
| `Alt + Shift + 1-0` | Move window to workspace |
| `Alt + Tab` | Previous workspace |
| `Alt + Shift + Tab` | Move workspace to other monitor |
| `Alt + S` / `Alt + Shift + S` | Toggle scratchpad / send window there |
| `Alt + Shift + ;` then `R` | Reset a tangled layout |
| `Alt + Shift + ;` then `Esc` | Reload config |
| `Alt + Shift + ;` then `Alt + Shift + H/J/K/L` | Nest window with neighbour (make a split) |

Differences from Hyprland: new windows open beside the focused one rather than
dwindle-splitting it (use `Alt + T` / the nest keys to shape the layout); there
is no focus-follows-mouse, so the mouse jumps to the focused window instead.
Requires "Displays have separate Spaces" **off** (System Settings → Desktop &
Dock). Focus border: `brew install FelixKratz/formulae/borders`.

Monitors: workspaces 1–5 live on the external (HP) display, 6–10 on the laptop;
with the external unplugged, everything falls back to the laptop. AeroSpace hides
inactive workspaces in each display's bottom-right corner, so arrange displays
(System Settings → Displays) so no bottom-right corner touches another screen —
e.g. laptop centred below the external — or hidden windows peek through.

System settings (fast key repeat, slim auto-hiding Dock, no widgets/desktop
icons, Spaces config AeroSpace needs) live in `./macos-defaults.sh` — run it
once on a new Mac, then log out and back in.

Video wallpaper (day/night, like the Linux setup): `./wallpaper/install.sh` builds a
small native player that plays `~/.wallpapers/day.mp4` between sunrise and sunset
and `night.mp4` after, pausing when the screen is locked, asleep or covered. The
videos aren't in the repo; prepare a download with
`./wallpaper/convert.sh in.mp4 ~/.wallpapers/day.mp4` (HEVC, 30fps, no audio).
Rex.app settings that live in the app rather than `~/.config/rex` are reapplied
by `./rex-settings.sh` (add `--import-themes` on a new Mac).

## Backups

### Restic (file backup to NAS)
```bash
# Manual backup
~/dotfiles/backup/restic-backup.sh

# Check snapshots
restic -r /mnt/BigNAS/backups/restic --password-file ~/.config/restic/password snapshots

# Restore a file
restic -r /mnt/BigNAS/backups/restic --password-file ~/.config/restic/password restore latest --target /tmp/restore --include /path/to/file
```
Runs daily via systemd timer. Keeps 7 daily, 4 weekly, 6 monthly.

### Snapper (BTRFS snapshots)
```bash
# List snapshots
snapper -c root list
snapper -c home list

# Undo a bad change (between snapshot 1 and 2)
snapper -c root undochange 1..2

# Manual snapshot
snapper -c root create -d "before risky thing"
```
Automatic timeline snapshots: 5 hourly, 7 daily, 4 weekly. `snap-pac` takes before/after snapshots on every pacman transaction.

### Package list
```bash
# Save current package list
~/dotfiles/backup/save-packages.sh

# Restore on a fresh system
sudo pacman -S --needed - < ~/dotfiles/backup/packages-official.txt
yay -S --needed - < ~/dotfiles/backup/packages-aur.txt
```

## System Maintenance

Automated via systemd timers:
- **paccache** — cleans old package cache weekly (keeps 3 versions)
- **reflector** — updates pacman mirrors weekly (fastest US HTTPS mirrors)
- **snapper-timeline** — hourly BTRFS snapshots
- **snapper-cleanup** — prunes old snapshots per retention policy
- **restic-backup** — daily file backup to BigNAS

Check timers: `systemctl list-timers --all`

## Fresh Install

```bash
git clone https://github.com/jmsingleton/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
sudo pacman -S --needed - < backup/packages-official.txt
yay -S --needed - < backup/packages-aur.txt
```
