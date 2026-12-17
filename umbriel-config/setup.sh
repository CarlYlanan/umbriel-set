#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_ROOT="$HOME/.config"
ASSET_ROOT="$HOME/Pictures/git/Desktop-Config"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

# Map source folder in this bundle -> target destination in ~/.config
declare -A CONFIG_MAP=(
    ["umbriel"]="$CONFIG_ROOT/umbriel"
    ["waybar"]="$CONFIG_ROOT/waybar"
    ["mako"]="$CONFIG_ROOT/mako"
    ["fastfetch"]="$CONFIG_ROOT/fastfetch"
    ["rofi"]="$CONFIG_ROOT/rofi"
    ["wlogout"]="$CONFIG_ROOT/wlogout"
    ["pipewire"]="$CONFIG_ROOT/pipewire"
)

# Asset folders are referenced by configs/scripts via ~/Pictures/git/Desktop-Config
declare -A ASSET_MAP=(
    ["fastfetch_items"]="$ASSET_ROOT/fastfetch_items"
    ["things"]="$ASSET_ROOT/things"
    ["wallpapers"]="$ASSET_ROOT/wallpapers"
)

deploy_dir() {
    local src="$1"
    local dest="$2"

    if [ ! -d "$src" ]; then
        echo "Skipping $src (source path not found in bundle)"
        return
    fi

    mkdir -p "$dest"

    for item in "$src"/*; do
        [ -e "$item" ] || continue
        local filename target_path
        filename=$(basename "$item")
        target_path="$dest/$filename"

        if [ -e "$target_path" ] || [ -L "$target_path" ]; then
            echo "Backing up: $target_path -> ${target_path}.bak_${TIMESTAMP}"
            mv "$target_path" "${target_path}.bak_${TIMESTAMP}"
        fi

        echo "Deploying: $item -> $dest/"
        cp -a "$item" "$dest/"
    done
}

rewrite_home_paths() {
    local file="$1"
    [ -f "$file" ] || return 0
    sed -i \
        -e "s|/home/carly/|$HOME/|g" \
        -e "s|/home/cylanan/|$HOME/|g" \
        "$file"
}

setup_mounts() {
    declare -A FSTAB_ENTRIES=(
        ["/mnt/2TB"]="UUID=2695-88E0  /mnt/2TB  exfat  defaults,uid=1000,gid=1000,umask=000  0  0"
        ["/mnt/IHATEWINDOW"]="UUID=A386-5F74  /mnt/IHATEWINDOW  vfat  defaults,uid=1000,gid=1000,umask=000  0  0"
        ["/mnt/server"]="//192.168.31.15/storage  /mnt/server  cifs  credentials=/etc/samba/credentials,uid=1000,gid=1000,_netdev,nofail,x-systemd.automount  0  0"
    )

    echo "Setting up mounts..."
    for mountpoint in "${!FSTAB_ENTRIES[@]}"; do
        sudo mkdir -p "$mountpoint"

        if awk -v mp="$mountpoint" '$2 == mp { found = 1 } END { exit !found }' /etc/fstab; then
            echo "fstab entry already exists for $mountpoint, skipping."
            continue
        fi

        echo "Adding fstab entry for $mountpoint"
        # Ensure fstab ends with a newline before appending.
        [ -s /etc/fstab ] && [ "$(tail -c 1 /etc/fstab)" != "" ] && echo | sudo tee -a /etc/fstab >/dev/null
        printf '%s\n' "${FSTAB_ENTRIES[$mountpoint]}" | sudo tee -a /etc/fstab >/dev/null
    done

    if [ ! -f /etc/samba/credentials ]; then
        echo "Note: /etc/samba/credentials not found; /mnt/server will not mount until it exists."
    fi

    if sudo mount -a; then
        echo "Mounted all fstab entries."
    else
        echo "Warning: mount -a reported errors; check the mount points manually."
    fi
}

if command -v umbriel >/dev/null 2>&1; then
    echo "Validating Umbriel configuration..."
    umbriel config validate -c "$SCRIPT_DIR/umbriel/config.toml"
fi

echo "Deploying configurations to $CONFIG_ROOT..."
for name in "${!CONFIG_MAP[@]}"; do
    deploy_dir "$SCRIPT_DIR/$name" "${CONFIG_MAP[$name]}"
done

echo "Deploying referenced assets to $ASSET_ROOT..."
for name in "${!ASSET_MAP[@]}"; do
    deploy_dir "$SCRIPT_DIR/$name" "${ASSET_MAP[$name]}"
done

# Replace old hard-coded usernames in the deployed files with the current home.
rewrite_home_paths "$CONFIG_ROOT/umbriel/config.toml"
rewrite_home_paths "$CONFIG_ROOT/fastfetch/config.jsonc"
rewrite_home_paths "$CONFIG_ROOT/rofi/config.rasi"
rewrite_home_paths "$CONFIG_ROOT/waybar/style.css"
rewrite_home_paths "$CONFIG_ROOT/waybar/scripts/wallpaper-picker.sh"

chmod +x \
    "$CONFIG_ROOT/waybar/waybar.sh" \
    "$CONFIG_ROOT/waybar/scripts/"*.sh \
    "$CONFIG_ROOT/rofi/powermenu/type-5/powermenu.sh" 2>/dev/null || true

setup_mounts

if ! command -v wlogout >/dev/null 2>&1; then
    echo "Note: wlogout is not installed; its config was still deployed to $CONFIG_ROOT/wlogout."
fi

echo "Umbriel dotfiles setup complete! Log out and choose an Umbriel session."
