#!/bin/bash

source "$CONFIG_DIR/colours.sh"
source "$CONFIG_DIR/plugins/monitor_map.sh"
source "$CONFIG_DIR/plugins/icon_map_fn.sh" "" >/dev/null

STATE_DIR="${TMPDIR:-/tmp}"
TOKEN_FILE="$STATE_DIR/sketchybar_aerospace_token"
LAST_FOCUSED_FILE="$STATE_DIR/sketchybar_aerospace_focused"

# Latest event wins: a run superseded before it applies is dropped.
token="$$.$RANDOM"
echo "$token" > "$TOKEN_FILE"

case "$SENDER" in
  display_change | system_woke) build_monitor_map ;;
esac
[ -s "$MONITOR_MAP_FILE" ] || build_monitor_map
monitor_map=$(cat "$MONITOR_MAP_FILE")

focused=$(aerospace list-workspaces --focused --format '%{workspace}')
workspaces=$(aerospace list-workspaces --all --format '%{workspace} %{monitor-appkit-nsscreen-screens-id}')
windows=$(aerospace list-windows --all --format '%{workspace}|%{app-name}')

args=()
while read -r ws aero_monitor; do
  [ -z "$ws" ] && continue

  display="$aero_monitor"
  while read -r a b; do
    [ "$a" = "$aero_monitor" ] && display="$b" && break
  done <<< "$monitor_map"

  label=""
  while IFS='|' read -r win_ws app; do
    if [ "$win_ws" = "$ws" ]; then
      icon_map "$app"
      label+="$icon_result  "
    fi
  done <<< "$windows"

  if [ "$ws" = "$focused" ]; then
    args+=(--set "space.$ws" display="$display" drawing=on label="$label"
      background.drawing=on background.color="$FOCUS_BG"
      label.color="$FOCUS_FG" icon.color="$FOCUS_FG")
  elif [ -n "$label" ]; then
    args+=(--set "space.$ws" display="$display" drawing=on label="$label"
      background.drawing=off background.color="$BAR_COLOR"
      label.color="$ACCENT_COLOR" icon.color="$ACCENT_COLOR")
  else
    args+=(--set "space.$ws" display="$display" drawing=off)
  fi
done <<< "$workspaces"

[ "$(cat "$TOKEN_FILE")" = "$token" ] || exit 0

sketchybar "${args[@]}"

if [ "$focused" != "$(cat "$LAST_FOCUSED_FILE" 2>/dev/null)" ]; then
  echo "$focused" > "$LAST_FOCUSED_FILE"
  sketchybar --animate sin 10 --set "space.$focused" y_offset=10 y_offset=0
fi
