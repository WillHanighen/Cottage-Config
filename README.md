# Cottage Config

<p align="center">
  <img src="./assets/desktop%20(launcher).png" alt="Desktop with the launcher open" width="44%"> <img src="./assets/desktop.png" alt="Desktop with the launcher closed" width="44%">
</p>

A Nord-inspired Plasma 6 setup with frosted panels, a centered top-bar clock, a floating dock that hides when covered, and a separate desktop clock widget. The dock shows up to three window dots per app. The desktop clock supports custom time and date formats, including ordinal dates, plus size, spacing, outline, and backdrop controls.

## Apply the Plasma profile

Run the profile as your desktop user from an active Plasma 6 session. Install Plasma Desktop and Workspace, the Breeze Dark color scheme, Breeze icons and cursors, the Qt D-Bus command-line tool, KConfig tools, and Python 3. Package names vary by distribution. The profile was developed on Plasma 6.8.3 with Wayland.

1. On Arch and Arch-based distributions, install the profile dependencies if needed.

   ```sh
   sudo pacman -S --needed plasma-desktop plasma-workspace breeze breeze-icons breeze-cursors \
     qt6-tools kconfig python
   ```

2. From the repository root, run the profile as your desktop user.

   ```sh
   bash plasma/apply.sh
   ```

The script reuses a bottom task manager and its pinned apps when available. It adds a bottom dock or top bar where needed. The tray uses Plasma's normal ordering and keeps your visibility settings, with Steam set to show when running. On fresh layouts, Plasma handles battery visibility through the tray.

The profile uses Breeze icons and cursors by default and picks up Tela Dark and Capitaine Light from your desktop's data directories. Install Kvantum with KvAdaptaDark for the Qt app theme, Breeze GTK for the GTK theme, and Noto Sans for the clock font. Ghostty styling applies when Ghostty or its configuration is present. The script restarts Plasma Shell, so the panels disappear briefly. Reopen running apps if their appearance has yet to refresh.

Right-click **Cottage Desktop Clock** to change its format or appearance. New clocks start about 15% down the screen. The script keeps the position of an existing clock. The three-dot indicator uses Plasma's task-manager internals, so a Plasma update may affect it.

## Install an animated wallpaper

The theme script leaves wallpaper selection to the separate wallpaper scripts. To install and apply the included **Fjord at Dusk** wallpaper, run:

```sh
bash plasma/apply-wallpaper.sh
```

To build **Calm River** from your local copy of Steam Workshop item `1201340849`, install `python-numpy`, `python-pillow`, and `lz4`. Pass the directory containing `scene.pkg` to the script.

```sh
bash plasma/apply-calm-river.sh /path/to/steamapps/workshop/content/431960/1201340849
```

Omit the path to search the default native and Flatpak Steam libraries. Pass the path for a custom library. The script extracts the original artwork and bakes a small water animation for Plasma. Workshop files and generated textures stay local. [Calm River on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=1201340849)

## Restore your settings

Each apply script prints the path of its backup under `${XDG_STATE_HOME:-$HOME/.local/state}/cottage-plasma`. The wallpaper scripts back up the desktop layout file. The profile script also backs up existing Plasma, GTK, Ghostty, and Kvantum configuration files.

To restore the panel and wallpaper layout from a backup, stop Plasma Shell, copy back the saved layout files, and start it again. The example uses a systemd-managed Plasma session. Set `backup` to the directory printed during apply.

```sh
backup=/path/to/backup
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
systemctl --user stop plasma-plasmashell.service
cp -- "$backup/plasma-org.kde.plasma.desktop-appletsrc" "$config_dir/"
if [ -f "$backup/plasmashellrc" ]; then
  cp -- "$backup/plasmashellrc" "$config_dir/"
fi
systemctl --user start plasma-plasmashell.service
```

For a full theme rollback, restore the other backed-up files and reselect your preferred GTK theme, accent, icons, and cursor if needed. Generated themes and widgets are installed in your user data directory.

## Credits

The theme builds on installed KDE Breeze and Kvantum KvAdaptaDark assets. Calm River's artwork comes from the local Workshop project. Those upstream assets retain their respective terms.

## AI Disclosure

AI was relied on for this project's development.
I don't really know what I am doing when ricing DEs, so instead, used an agent to complete the work. Changes were manualy verified to be working, and to my personal taste.
