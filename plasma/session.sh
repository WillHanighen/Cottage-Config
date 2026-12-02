plasma_bus=()
for candidate in qdbus6 qdbus-qt6 /usr/lib/qt6/bin/qdbus /usr/lib64/qt6/bin/qdbus qdbus; do
    if command -v "$candidate" >/dev/null; then
        plasma_bus=("$candidate" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript)
        break
    fi
done
if (( ! ${#plasma_bus[@]} )); then
    printf 'Install the Qt D-Bus command-line tool before applying Cottage Config.\n' >&2
    exit 1
fi
if ! "${plasma_bus[@]}" 'print("ready")' | grep -qx ready; then
    printf 'Run this script as your desktop user from a running Plasma session.\n' >&2
    exit 1
fi

plasma_pid() {
    "${plasma_bus[0]}" org.freedesktop.DBus /org/freedesktop/DBus \
        org.freedesktop.DBus.GetConnectionUnixProcessID org.kde.plasmashell
}

restart_plasma() {
    if command -v systemctl >/dev/null && systemctl --user is-active --quiet plasma-plasmashell.service; then
        systemctl --user restart plasma-plasmashell.service
    else
        local old_pid new_pid attempt
        old_pid=$(plasma_pid)
        nohup plasmashell --replace >"$state_dir/plasmashell.log" 2>&1 </dev/null &
        for ((attempt = 0; attempt < 50; attempt++)); do
            if new_pid=$(plasma_pid 2>/dev/null) && [[ "$new_pid" != "$old_pid" ]] &&
                "${plasma_bus[@]}" 'print("ready")' 2>/dev/null | grep -qx ready; then
                return 0
            fi
            sleep .2
        done
        printf 'Plasma Shell did not come back after restart. See %s/plasmashell.log.\n' "$state_dir" >&2
        return 1
    fi
}
