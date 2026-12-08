#!/usr/bin/env bash

# --- CONFIGURATION ---
WALLPAPER_DIR="$HOME/Documents/wallpapers"
CACHE_FILE="$HOME/.cache/current_wallpaper"
ROFI_THEME="$HOME/.config/rofi/wallpaper.rasi"

# Ensure the wallpaper directory exists
if [ ! -d "$WALLPAPER_DIR" ]; then
    notify-send "Wallpaper Error" "Directory $WALLPAPER_DIR does not exist."
    exit 1
fi

# Get the current wallpaper filename from your cache file to pre-select it
CURRENT_WALL=""
if [ -f "$CACHE_FILE" ]; then
    # Handles both full paths and filenames inside ~/.cache/current_wallpaper
    CURRENT_WALL=$(basename "$(cat "$CACHE_FILE")")
fi

# Find images, pass the file path as the Rofi icon (for the preview), and find the active index
SELECTED_INDEX=0
INDEX=0
ROFI_LIST=""

while IFS= read -r img; do
    filename=$(basename "$img")
    
    # Check if this image matches your cached current wallpaper
    if [[ "$filename" == "$CURRENT_WALL" ]]; then
        SELECTED_INDEX=$INDEX
    fi
    
    # Format for Rofi: "Display Text\0icon\x1f/path/to/image"
    ROFI_LIST+="${filename}\0icon\x1f${img}\n"
    ((INDEX++))
done < <(find "$WALLPAPER_DIR" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort)

# Launch Rofi with the custom theme and pre-select the current wallpaper (-a and -selected-row)
CHOICE=$(echo -en "$ROFI_LIST" | rofi -dmenu -i -p "Wallpaper" \
    -theme "$ROFI_THEME" \
    -a "$SELECTED_INDEX" \
    -selected-row "$SELECTED_INDEX")

# Exit if nothing was chosen (e.g., pressed Esc)
[ -z "$CHOICE" ] && exit 0

FULL_PATH="$WALLPAPER_DIR/$CHOICE"

# --- APPLY WALLPAPER & UPDATE CACHE ---
# Update your cache file (saves full path; change to "$CHOICE" if you only want the filename)
echo "$FULL_PATH" > "$CACHE_FILE"

# Uncomment the command for whichever wallpaper backend you use:
swww img "$FULL_PATH" --transition-type any --transition-fps 60
# feh --bg-fill "$FULL_PATH"
# swaybg -i "$FULL_PATH" -m fill &
# hyprctl hyprpaper preload "$FULL_PATH" && hyprctl hyprpaper wallpaper ",$FULL_PATH"

notify-send "Wallpaper Changed" "$CHOICE" -i "$FULL_PATH"

# --- APPLY WALLPAPER & UPDATE CACHE ---
echo "$FULL_PATH" > "$CACHE_FILE"

pkill swaybg
swaybg -i "$FULL_PATH" -m fill &

notify-send "Wallpaper Changed" "$CHOICE" -i "$FULL_PATH"

