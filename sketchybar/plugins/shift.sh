#!/bin/bash

BASE_PAD=10
STATE="${TMPDIR:-/tmp}/sketchybar_shift_step"

# Loop of offsets; each step moves at most 1px so the nudge is barely visible
XS=(0 1 2 1 0 -1 -2 -1)
YS=(0 0 1 1 2 2 1 1)

PREV=$(cat "$STATE" 2>/dev/null || echo 0)
STEP=$(( (PREV + 1) % ${#XS[@]} ))
echo "$STEP" > "$STATE"

sketchybar --animate sin 15 \
           --bar padding_left=$((BASE_PAD + XS[STEP])) \
                 padding_right=$((BASE_PAD - XS[STEP])) \
                 y_offset=${YS[STEP]}
