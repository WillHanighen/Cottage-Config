#!/usr/bin/env bash
set -euo pipefail

profile_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/cottage-plasma
source "$profile_dir/session.sh"
for command in python3 kwriteconfig6 plasma-apply-colorscheme plasma-apply-cursortheme plasma-apply-desktoptheme; do
    if ! command -v "$command" >/dev/null; then
        printf 'Cottage Config requires %s.\n' "$command" >&2
        exit 1
    fi
done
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

style=$(python3 "$profile_dir/app-style.py" "$config_dir" "$data_dir")
result=$("${plasma_bus[@]}" "$(<"$profile_dir/panels.js")")
printf '%s\n' "$result"
if [[ "$result" != *'"edge":"top"'* || "$result" != *'"edge":"bottom"'* ]]; then
    printf 'Plasma did not report both updated panels.\n' >&2
    exit 1
fi
IFS=: read -r -a system_data <<< "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
icons=breeze-dark
cursor=breeze_cursors
gtk_theme=
for directory in "$data_dir" "${system_data[@]}" "$HOME/.local/share"; do
    if [[ -f "$directory/icons/Tela-dark/index.theme" ]]; then icons=Tela-dark; fi
    if [[ -f "$directory/icons/capitaine-cursors-light/index.theme" ]]; then cursor=capitaine-cursors-light; fi
    if [[ -d "$directory/themes/Breeze-Dark/gtk-3.0" ]]; then gtk_theme=Breeze-Dark; fi
done
if [[ -d "$HOME/.themes/Breeze-Dark/gtk-3.0" ]]; then gtk_theme=Breeze-Dark; fi
kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme "$icons"
if [[ -n "$style" ]]; then
    kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle "$style"
fi
plasma-apply-colorscheme CottageNordSmoke
plasma-apply-cursortheme "$cursor"
if [[ -n "$gtk_theme" ]]; then
    "${plasma_bus[0]}" org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme "$gtk_theme" 2>/dev/null || true
fi
for gtk in gtk-3.0 gtk-4.0; do
    kwriteconfig6 --file "$config_dir/$gtk/settings.ini" --group Settings --key gtk-icon-theme-name "$icons"
    kwriteconfig6 --file "$config_dir/$gtk/settings.ini" --group Settings --key gtk-cursor-theme-name "$cursor"
    if [[ -n "$gtk_theme" ]]; then
        kwriteconfig6 --file "$config_dir/$gtk/settings.ini" --group Settings --key gtk-theme-name "$gtk_theme"
    fi
done
if command -v gsettings >/dev/null && keys=$(gsettings list-keys org.gnome.desktop.interface 2>/dev/null); then
    for setting in "icon-theme=$icons" "cursor-theme=$cursor" "gtk-theme=$gtk_theme" \
        "color-scheme=prefer-dark" "accent-color=teal"; do
        key=${setting%%=*}
        value=${setting#*=}
        if [[ -n "$value" ]] && grep -Fxq "$key" <<< "$keys"; then
            gsettings set org.gnome.desktop.interface "$key" "$value" || true
        fi
    done
fi
plasma-apply-desktoptheme cottage-nord-smoke
restart_plasma
