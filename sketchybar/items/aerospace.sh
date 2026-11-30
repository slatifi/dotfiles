#!/bin/bash

source "$CONFIG_DIR/plugins/monitor_map.sh"
build_monitor_map

aerospace list-workspaces --all --format '%{workspace} %{monitor-appkit-nsscreen-screens-id}' |
while read -r sid aero_monitor; do
  monitor=$(sb_display "$aero_monitor")

  sketchybar --add item space."$sid" left \
    --subscribe space."$sid" mouse.entered mouse.exited \
    --set space."$sid" \
    display="$monitor" \
    padding_right=5 \
    icon="$sid" \
    label.padding_right=7 \
    icon.padding_left=7 \
    icon.padding_right=4 \
    background.drawing=on \
    label.font="sketchybar-app-font:Regular:16.0" \
    background.color="$FOCUS_BG" \
    icon.color="$FOCUS_FG" \
    label.color="$FOCUS_FG" \
    background.corner_radius=5 \
    background.height=25 \
    label.drawing=on \
    click_script="aerospace workspace $sid" \
    script="$CONFIG_DIR/plugins/aerospace.sh $sid"
done

sketchybar --add item aerospace_controller left \
  --set aerospace_controller drawing=off updates=on \
  script="$CONFIG_DIR/plugins/aerospace_controller.sh" \
  --subscribe aerospace_controller aerospace_workspace_change front_app_switched display_change system_woke
