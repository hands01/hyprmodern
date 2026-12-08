#!/usr/bin/env bash

# 1. Fetch notification history cleanly (handles both .data and .content schemas)
options=$(dunstctl history 2>/dev/null | jq -r '
  .data[0][]? |
  "[\(.appname.data // .appname.content // "App")] \(.summary.data // .summary.content // ""): \(.body.data // .body.content // "" | gsub("\n"; " "))"
')

if [ -z "$options" ]; then
    rofi -e "No notifications found." -show-icons false -theme "$HOME/.config/rofi/noti.rasi" -theme-str 'textbox { text-color: #ffffff; }'
    exit 0
fi

# 2. Add the clear action cleanly
menu_content="Clear All History\n$options"

# 3. Call Rofi with icon scanning disabled for instant startup
chosen=$(printf "%b" "$menu_content" | rofi -dmenu -p "Notifications" -i -show-icons false -theme "$HOME/.config/rofi/noti.rasi")

# 4. Handle choices
if [ "$chosen" = "Clear All History" ]; then
    dunstctl history-clear
elif [ -n "$chosen" ]; then
    rofi -e "$chosen" -show-icons false -theme "$HOME/.config/rofi/noti.rasi" -theme-str 'textbox { text-color: #ffffff; }'
fi

