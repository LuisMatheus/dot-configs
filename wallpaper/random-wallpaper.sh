#!/bin/bash
sleep 2
# Pick a random wallpaper from ~/.wallpapers
WALLPAPER=$(find ~/.wallpapers -type f | shuf -n 1)
# Change the wallpaper using hyprpaper's IPC reload command
hyprctl hyprpaper reload ,"$WALLPAPER"
