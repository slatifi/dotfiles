#!/bin/bash

sketchybar --add item shifter left \
           --set shifter drawing=off updates=on update_freq=300 \
                         script="$PLUGIN_DIR/shift.sh" \
           --subscribe shifter system_woke
