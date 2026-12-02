#!/usr/bin/env bash
set -euo pipefail

profile_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/cottage-plasma
target="$data_dir/plasma/wallpapers/local.cottage.fjord"
source "$profile_dir/session.sh"
mkdir -p -- "$state_dir"
backup=$(mktemp -d "$state_dir/wallpaper.XXXXXXXX")
if [[ -f "$config_dir/plasma-org.kde.plasma.desktop-appletsrc" ]]; then
    install -m 600 -- "$config_dir/plasma-org.kde.plasma.desktop-appletsrc" "$backup/"
fi
printf 'Wallpaper backup: %s\n' "$backup"
install -D -m 644 -- "$profile_dir/fjord/metadata.json" "$target/metadata.json"
install -D -m 644 -- "$profile_dir/fjord/contents/ui/main.qml" "$target/contents/ui/main.qml"

result=$("${plasma_bus[@]}" '
    for (const desktop of desktops()) {
        if (desktop.screen < 0) continue;
        desktop.wallpaperPlugin = "local.cottage.fjord";
        print(JSON.stringify({screen: desktop.screen, wallpaper: desktop.wallpaperPlugin}));
    }
')
printf '%s\n' "$result"
[[ "$result" == *'"wallpaper":"local.cottage.fjord"'* ]]
