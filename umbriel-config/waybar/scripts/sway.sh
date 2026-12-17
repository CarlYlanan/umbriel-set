#!/bin/bash

# Directory containing your wallpapers
WALLPAPER_DIR="$HOME/Pictures/git/Desktop-Config/wallpapers/"

# Kill any existing swaybg processes to free up memory
killall swaybg

# Select random images for each monitor
BG_HDMI=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.webp" \) | shuf -n 1)
BG_DP2=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.webp" \) | shuf -n 1)
BG_DP1=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.webp" \) | shuf -n 1)

# Launch swaybg for each specific output (using 'fill' mode)
swaybg -o HDMI-A-1 -i "$BG_HDMI" -m fill &
swaybg -o DP-2 -i "$BG_DP2" -m fill &
swaybg -o DP-1 -i "$BG_DP1" -m fill &
