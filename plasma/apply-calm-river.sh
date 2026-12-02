#!/usr/bin/env bash
set -euo pipefail

profile_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/cottage-plasma
target="$data_dir/plasma/wallpapers/local.cottage.calm-river"
source "$profile_dir/session.sh"

workshop=${1:-}
if [[ -z "$workshop" ]]; then
    item=steamapps/workshop/content/431960/1201340849
    for steam_dir in "$data_dir/Steam" "$HOME/.local/share/Steam" "$HOME/.steam/steam" \
        "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"; do
        if [[ -d "$steam_dir/$item" ]]; then
            workshop="$steam_dir/$item"
            break
        fi
    done
    if [[ -z "$workshop" ]]; then
        printf 'Calm River was not found in the default Steam libraries. Pass the directory containing scene.pkg.\n' >&2
        exit 1
    fi
fi

mkdir -p -- "$state_dir"
backup=$(mktemp -d "$state_dir/calm-river.XXXXXXXX")
if [[ -f "$config_dir/plasma-org.kde.plasma.desktop-appletsrc" ]]; then
    install -m 600 -- "$config_dir/plasma-org.kde.plasma.desktop-appletsrc" "$backup/"
fi
printf 'Wallpaper backup: %s\n' "$backup"
python3 "$profile_dir/calm-river/bake.py" "$workshop" "$target/contents/ui"
install -D -m 644 -- "$profile_dir/calm-river/metadata.json" "$target/metadata.json"
install -D -m 644 -- "$profile_dir/calm-river/contents/ui/main.qml" "$target/contents/ui/main.qml"

result=$("${plasma_bus[@]}" '
    for (const desktop of desktops()) {
        if (desktop.screen < 0) continue;
        desktop.wallpaperPlugin = "local.cottage.calm-river";
        print(JSON.stringify({screen: desktop.screen, wallpaper: desktop.wallpaperPlugin}));
    }
')
printf '%s\n' "$result"
[[ "$result" == *'"wallpaper":"local.cottage.calm-river"'* ]]

# The Workshop renderer can stay active after changing wallpaper providers.
if shell_pid=$(plasma_pid 2>/dev/null) && grep -qs 'libWallpaperEngineKde\.so' "/proc/$shell_pid/maps"; then
    restart_plasma
fi
