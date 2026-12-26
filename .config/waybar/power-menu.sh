#!/usr/bin/env bash

choice=$(printf '%s\n' \
    "Suspend" \
    "Logout" \
    "Reboot" \
    "Shutdown" \
    "Cancel" |
    fuzzel --dmenu --prompt="Power  › ")

confirm() {
    result=$(printf '%s\n' "No" "Yes" |
        fuzzel --dmenu --prompt="$1  › ")
    [[ "$result" == "Yes" ]]
}

case "$choice" in
    "Suspend")
        hyprlock &
        sleep 1
        systemctl suspend
        ;;
    "Logout")
        if confirm "Log out of Hyprland?"; then
            hyprctl dispatch exit
        fi
        ;;
    "Reboot")
        if confirm "Are you sure you want to reboot?"; then
            systemctl reboot
        fi
        ;;
    "Shutdown")
        if confirm "Are you sure you want to shut down?"; then
            systemctl poweroff
        fi
        ;;
esac
