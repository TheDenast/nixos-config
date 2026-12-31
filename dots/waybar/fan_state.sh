#!/usr/bin/env bash

STATE_FILE="/tmp/fan_state"

if [ -f "$STATE_FILE" ]; then
    sudo -n ectool autofanctrl && rm "$STATE_FILE"
else
    sudo -n ectool fanduty 100 && touch "$STATE_FILE"
fi

# Refresh the icon right away ("signal": 8 in the custom/fan module)
pkill -RTMIN+8 waybar
