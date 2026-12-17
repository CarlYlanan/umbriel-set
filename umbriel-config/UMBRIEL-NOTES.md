# Umbriel config bundle

Run `./setup.sh` from this folder. It backs up existing files and deploys
`umbriel/`, `waybar/`, `rofi/`, `mako/`, `wlogout/`, `fastfetch/`, and
`pipewire/` into `~/.config/`, then installs the referenced `things/`,
`fastfetch_items/`, and `wallpapers/` folders under
`~/Pictures/git/Desktop-Config/` and fixes old hard-coded home paths.
It also creates `/mnt/2TB`, `/mnt/IHATEWINDOW`, and `/mnt/server`, adds their
fstab entries (skipping any that already exist), and runs `mount -a`.

## What's included

- `umbriel/config.toml` — Niri config converted to Umbriel (validated with `umbriel config validate`).
- `waybar/` — Waybar config using `umbriel/workspaces` and `umbriel/window`, plus the active scripts: `media-menu.sh`, `power-menu.sh` (Rofi), `rotate.sh` (toggles `DP-2` rotation in `umbriel/config.toml`), `sway.sh`, and `wallpaper-picker.sh`.
- `rofi/` — `config.rasi` plus the single power menu bound to `Ctrl+Alt+Delete` (`powermenu/type-5`, style-4, and the `images/i.jpg` used by that style). Logout uses `umbriel msg session-quit skip-confirmation`; lock uses `swaylock`.
- `mako/` — Mako notification config.
- `wlogout/` — wlogout layout/style with Umbriel logout action (wlogout itself is not installed).
- `fastfetch/` and `fastfetch_items/MikuChan.jpg` — fastfetch config and its referenced logo.
- `things/` — only the images referenced by `rofi/config.rasi` and `waybar/style.css`.
- `wallpapers/` — wallpapers used by the Waybar wallpaper scripts.
- `pipewire/` — PipeWire config drop-in.

The old `niri/` folder is no longer included.

## Notes

- Screenshot keybinds remain commented out in `umbriel/config.toml` until `grim`/`slurp` are installed.
- After first login, run `umbriel outputs` to confirm monitor connector names (`DP-1`, `DP-2`, `HDMI-A-1`).
- `wlogout` is not installed; install it if you want to use that layout instead of the Rofi power menu.
