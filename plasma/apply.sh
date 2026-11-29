#!/usr/bin/env bash
set -euo pipefail

profile_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/cottage-plasma
mkdir -p -- "$state_dir"
backup=$(mktemp -d "$state_dir/backup.XXXXXXXX")
for name in plasmashellrc plasma-org.kde.plasma.desktop-appletsrc plasmarc \
    kdeglobals kcminputrc ghostty/config.ghostty ghostty/config Kvantum/kvantum.kvconfig \
    gtk-3.0/settings.ini gtk-4.0/settings.ini gtk-3.0/colors.css gtk-4.0/colors.css; do
    if [[ -f "$config_dir/$name" ]]; then
        install -D -m 600 -- "$config_dir/$name" "$backup/$name"
    fi
done
printf 'Plasma backup: %s\n' "$backup"

install -D -m 644 "$profile_dir/workspace-dots/metadata.json" \
    "$data_dir/plasma/plasmoids/local.cottage.workspace-dots/metadata.json"
install -D -m 644 "$profile_dir/workspace-dots/contents/ui/main.qml" \
    "$data_dir/plasma/plasmoids/local.cottage.workspace-dots/contents/ui/main.qml"
install -D -m 644 "$profile_dir/dock-window-count/metadata.json" \
    "$data_dir/plasma/plasmoids/local.cottage.dock-window-count/metadata.json"
install -D -m 644 "$profile_dir/dock-window-count/contents/ui/main.qml" \
    "$data_dir/plasma/plasmoids/local.cottage.dock-window-count/contents/ui/main.qml"
clock_dir="$data_dir/plasma/plasmoids/local.cottage.desktop-clock"
for file in "$profile_dir/desktop-clock/metadata.json" "$profile_dir"/desktop-clock/contents/{config,ui}/*; do
    install -D -m 644 "$file" "$clock_dir/${file#"$profile_dir/desktop-clock/"}"
done

result=$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(<"$profile_dir/panels.js")")
printf '%s\n' "$result"
if [[ "$result" != *'"edge":"top"'* || "$result" != *'"edge":"bottom"'* ]]; then
    printf 'Plasma did not report both updated panels.\n' >&2
    exit 1
fi
python3 "$profile_dir/app-style.py" "$config_dir" "$data_dir"
icons=breeze-dark
if [[ -f "$data_dir/icons/Tela-dark/index.theme" && -d "$data_dir/icons/Tela/scalable" ]]; then
    icons=Tela-dark
fi
cursor=breeze_cursors
if [[ -f /usr/share/icons/capitaine-cursors-light/index.theme ]]; then
    cursor=capitaine-cursors-light
fi
kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme "$icons"
kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum-dark
plasma-apply-colorscheme CottageNordSmoke
plasma-apply-cursortheme "$cursor"
qdbus6 org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme Breeze-Dark
for gtk in gtk-3.0 gtk-4.0; do
    kwriteconfig6 --file "$config_dir/$gtk/settings.ini" --group Settings --key gtk-icon-theme-name "$icons"
    kwriteconfig6 --file "$config_dir/$gtk/settings.ini" --group Settings --key gtk-cursor-theme-name "$cursor"
done
gsettings set org.gnome.desktop.interface icon-theme "$icons"
gsettings set org.gnome.desktop.interface cursor-theme "$cursor"
gsettings set org.gnome.desktop.interface gtk-theme Breeze-Dark
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
if gsettings list-keys org.gnome.desktop.interface | grep -qx accent-color; then
    gsettings set org.gnome.desktop.interface accent-color teal
fi
plasma-apply-desktoptheme cottage-nord-smoke
systemctl --user restart plasma-plasmashell.service
