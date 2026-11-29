# Cottage Config

A Nord-inspired Plasma 6 setup with frosted panels, a centered top-bar clock, a floating dock that hides when covered, and a separate desktop clock widget. The dock shows up to three window dots per app. The desktop clock supports custom time and date formats, including ordinal dates, plus size, spacing, outline, and backdrop controls.

## Apply the Plasma profile

Run the profile from a Plasma 6 session on Arch or an Arch-based distribution. The stock bottom panel already has the required Icons-only Task Manager. If you removed that widget, add it to a bottom panel before running the profile. Setup was tested on Plasma 6.8.3 with Wayland.

1. Install the profile dependencies if needed.

   ```sh
   sudo pacman -S --needed plasma-desktop plasma-workspace breeze breeze-icons breeze-cursors \
     powerdevil qt6-tools kconfig \
     kde-gtk-config breeze-gtk kvantum glib2 gsettings-desktop-schemas python noto-fonts
   ```

2. From the repository root, run the profile as your desktop user.

   ```sh
   bash plasma/apply.sh
   ```

The script turns the bottom panel into a dock and keeps its pinned apps. It creates a top bar if needed, then installs the widgets and applies the Plasma, Qt, and GTK themes. It restarts Plasma Shell, so the panels disappear briefly. Reopen running apps if their appearance has not refreshed. The profile uses Breeze icons and pointers by default. It picks up Tela Dark and the light Capitaine pointer theme when it finds them in the expected locations.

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

Omit the path to use Steam's default user library. The script extracts the original artwork and bakes a small water animation for Plasma. Workshop files and generated textures stay local. [Calm River on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=1201340849)

## Restore your settings

Each apply script prints the path of its backup under `${XDG_STATE_HOME:-$HOME/.local/state}/cottage-plasma`. The wallpaper scripts back up the desktop layout file. The profile script also backs up existing Plasma, GTK, Ghostty, and Kvantum configuration files.

To restore the panel and wallpaper layout from a backup, stop Plasma Shell, copy back the saved layout files, and start it again. Set `backup` to the directory printed during apply.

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

## Local package audit

On a pacman-based system, `python laptop/audit-packages.py` prints a TSV inventory using package metadata and local signals such as Plasma activity and shell command names. It does not remove packages. Redirect the output to `laptop/package-inventory.tsv` to keep it in a Git-ignored file.

## Credits

The theme builds on installed KDE Breeze and Kvantum KvAdaptaDark assets. Calm River's artwork comes from the local Workshop project. Those upstream assets retain their respective terms.

## AI Disclosure

I don't really know what I am doing when ricing DEs, so instead, used an agent to complete the work. Changes were manualy verified to be working, and to my personal taste.
