#!/bin/bash
# Maps AeroSpace monitor ids (NSScreen index) to SketchyBar display arrangement-ids.
# Both orderings differ on multi-monitor setups, so match them via CGDirectDisplayID.

MONITOR_MAP_FILE="${TMPDIR:-/tmp}/sketchybar_monitor_map"

build_monitor_map() {
  local nsscreens sb_displays tmp
  nsscreens=$(osascript -l JavaScript -e '
    ObjC.import("AppKit");
    const s = $.NSScreen.screens, out = [];
    for (let i = 0; i < s.count; i++)
      out.push((i + 1) + " " + ObjC.unwrap(s.objectAtIndex(i).deviceDescription.objectForKey("NSScreenNumber")));
    out.join("\n");')
  sb_displays=$(sketchybar --query displays | jq -r '.[] | "\(.DirectDisplayID) \(."arrangement-id")"')

  tmp=$(mktemp)
  awk 'NR==FNR { arr[$1] = $2; next } ($2 in arr) { print $1, arr[$2] }' \
    <(echo "$sb_displays") <(echo "$nsscreens") > "$tmp"
  mv "$tmp" "$MONITOR_MAP_FILE"
}

# Usage: sb_display <aerospace nsscreen id>
sb_display() {
  [ -s "$MONITOR_MAP_FILE" ] || build_monitor_map
  local d
  d=$(awk -v m="$1" '$1 == m { print $2 }' "$MONITOR_MAP_FILE")
  echo "${d:-${1:-1}}"
}

# Usage: workspace_monitor <workspace>  -> AeroSpace nsscreen id of the workspace's monitor
workspace_monitor() {
  aerospace list-workspaces --all --format '%{workspace} %{monitor-appkit-nsscreen-screens-id}' |
    awk -v ws="$1" '$1 == ws { print $2 }'
}
