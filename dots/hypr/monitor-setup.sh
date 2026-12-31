#!/usr/bin/env bash

get_monitor_name() {
  hyprctl monitors -j | jq -r '.[] | select((.model | type == "string" and contains($search)) or (.description | type == "string" and contains($search))) | .name' --arg search "$1"
}

# Get monitor names based on partial matches
hp_monitor=$(get_monitor_name "HP")
dell_monitor=$(get_monitor_name "DELL")
laptop_monitor=$(get_monitor_name "BOE")
home_monitor=$(get_monitor_name "LG")

# Check if we're at work (both monitors present)
if [[ -n "$hp_monitor" && -n "$dell_monitor" ]]; then
  echo "at work"
  hyprctl eval "hl.monitor({ output = \"${dell_monitor}\", mode = \"1920x1080@60\", position = \"0x0\", scale = 1 })"
  hyprctl eval "hl.monitor({ output = \"${hp_monitor}\", mode = \"1600x900@60\", position = \"1920x0\", scale = 1, transform = 3 })"
  hyprctl eval "hl.monitor({ output = \"${laptop_monitor}\", mode = \"2880x1920@120\", position = \"0x1080\", scale = 2 })"
elif [[ -n "$home_monitor" ]]; then
  echo "at home"
  hyprctl eval "hl.monitor({ output = \"${home_monitor}\", mode = \"2560x1440@144\", position = \"0x0\", scale = 1 })"
  hyprctl eval "hl.monitor({ output = \"${laptop_monitor}\", disabled = true })"
else
  echo "standalone"
  hyprctl eval "hl.monitor({ output = \"${laptop_monitor}\", mode = \"2880x1920@120\", position = \"0x0\", scale = 2 })"
fi
