#!/usr/bin/env bash
set -euo pipefail

profile_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
workshop=${1:-"$HOME/.local/share/Steam/steamapps/workshop/content/431960/1201340849"}
data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/cottage-plasma
target="$data_dir/plasma/wallpapers/local.cottage.calm-river"

mkdir -p -- "$state_dir"
backup=$(mktemp -d "$state_dir/calm-river.XXXXXXXX")
install -m 600 -- "$config_dir/plasma-org.kde.plasma.desktop-appletsrc" "$backup/"
printf 'Wallpaper backup: %s\n' "$backup"
python3 "$profile_dir/calm-river/bake.py" "$workshop" "$target/contents/ui"
install -D -m 644 -- "$profile_dir/calm-river/metadata.json" "$target/metadata.json"
install -D -m 644 -- "$profile_dir/calm-river/contents/ui/main.qml" "$target/contents/ui/main.qml"

shell_pid=$(systemctl --user show plasma-plasmashell.service --property=MainPID --value)
result=$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
    for (const desktop of desktops()) {
        if (desktop.screen < 0) continue;
        desktop.wallpaperPlugin = "local.cottage.calm-river";
        print(JSON.stringify({screen: desktop.screen, wallpaper: desktop.wallpaperPlugin}));
    }
')
printf '%s\n' "$result"
[[ "$result" == *'"wallpaper":"local.cottage.calm-river"'* ]]

# The Workshop renderer can stay active after changing wallpaper providers.
if [[ -r "/proc/$shell_pid/maps" ]] && grep -q 'libWallpaperEngineKde\.so' "/proc/$shell_pid/maps"; then
    systemctl --user restart plasma-plasmashell.service
fi
