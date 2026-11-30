#!/bin/bash
# Hover effect only; state/display updates live in aerospace_controller.sh.

source "$CONFIG_DIR/colours.sh"

FOCUSED_WORKSPACE=$(aerospace list-workspaces --focused --format "%{workspace}")
[ "$1" = "$FOCUSED_WORKSPACE" ] && exit 0

case "$SENDER" in
  mouse.entered)
    sketchybar --set "$NAME" background.drawing=on background.color="$HOVER_BG" \
      label.color="$FOCUS_FG" icon.color="$FOCUS_FG"
    ;;
  mouse.exited)
    sketchybar --set "$NAME" background.drawing=off background.color="$BAR_COLOR" \
      label.color="$ACCENT_COLOR" icon.color="$ACCENT_COLOR"
    ;;
esac
