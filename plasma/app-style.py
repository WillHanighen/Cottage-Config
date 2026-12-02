#!/usr/bin/env python3
"""Install the charcoal palette and update the selected applications."""

import configparser
import copy
import gzip
import json
import os
import re
import shutil
import sys
import xml.etree.ElementTree as ET
from io import StringIO
from pathlib import Path


def write(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists() or path.read_text() != content:
        path.write_text(content)


config_dir, data_dir = map(Path, sys.argv[1:])
theme = data_dir / "plasma/desktoptheme/cottage-nord-smoke"
data_roots = [data_dir, *(
    Path(directory) for directory in (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":")
    if Path(directory).is_absolute()
)]


def find_data(relative_path):
    return next((root / relative_path for root in data_roots if (root / relative_path).is_file()), None)


def read_svg(relative_path):
    source = find_data(f"{relative_path}.svgz")
    if source:
        with gzip.open(source, "rt") as upstream:
            return upstream.read()
    source = find_data(f"{relative_path}.svg")
    return source.read_text() if source else None


def nord_palette(colors):
    for old, new in {
        "41,44,48": "46,52,64", "32,35,38": "34,43,55", "20,22,24": "27,35,46",
        "29,153,243": "143,188,187", "61,174,233": "69,103,127", "30,87,116": "59,82,100",
        "39,44,49": "46,52,64", "32,36,40": "34,43,55", "29,31,34": "37,46,58",
    }.items():
        colors = re.sub(rf"(?m)(?<=\=){old}$", new, colors)
    return colors.replace("Name=Breeze Dark", "Name=Cottage Nord Smoke").replace("ColorScheme=BreezeDark", "ColorScheme=CottageNordSmoke")


scheme = find_data("color-schemes/BreezeDark.colors")
if scheme is None:
    sys.exit("Install the Breeze Dark color scheme before applying Cottage Config.")
colors = find_data("plasma/desktoptheme/breeze-dark/colors") or scheme
write(theme / "colors", nord_palette(colors.read_text()))
write(data_dir / "color-schemes/CottageNordSmoke.colors", nord_palette(scheme.read_text()))
plasmarc = find_data("plasma/desktoptheme/breeze-dark/plasmarc")
if plasmarc:
    write(theme / "plasmarc", plasmarc.read_text())
write(theme / "metadata.json", json.dumps({
    "KPlugin": {"Id": "cottage-nord-smoke", "Name": "Cottage Nord Smoke", "Version": "1.0",
                "Description": "Nord-inspired smoked panels and popups"},
    "X-Plasma-API": "5.0",
}, indent=2) + "\n")
default_theme = "plasma/desktoptheme/default"
for asset, original, opacity in (
    ("widgets/panel-background", "0.85", "0.50"),
    ("dialogs/background", "0.85", "0.62"),
    ("widgets/background", "0.8", "0.60"),
    ("widgets/tooltip", "0.85", "0.64"),
):
    svg = read_svg(f"{default_theme}/translucent/{asset}")
    if svg is None:
        continue
    svg = svg.replace(f"opacity:{original};fill:currentColor", f"opacity:{opacity};fill:currentColor")
    write(theme / f"{asset}.svg", svg)
    write(theme / f"translucent/{asset}.svg", svg)

svg = read_svg(f"{default_theme}/widgets/tasks")
if svg is not None:
    svg_namespace = "http://www.w3.org/2000/svg"
    ET.register_namespace("", svg_namespace)
    tasks = ET.fromstring(svg)

    # Preserve the frame geometry while replacing its fill with a small bottom marker.
    states = {"normal": ("#a5bac4", "0.82", 3), "minimized": ("#a5bac4", "0.55", 3),
              "focus": ("#8fbcbb", "1", 5)}
    frame_parts = "left right top bottom topleft topright bottomleft bottomright center".split()
    for group in list(tasks):
        state, _, part = group.get("id", "").partition("-")
        if state not in states or part not in frame_parts:
            continue
        if part != "bottom":
            group.set("opacity", "0")
            continue
        color, opacity, marker_width = states[state]
        group.attrib.clear()
        group.set("id", f"{state}-bottom")
        del group[:]
        ET.SubElement(group, f"{{{svg_namespace}}}rect",
                      {"width": "26", "height": "3", "fill": "#000000", "fill-opacity": "0"})
        ET.SubElement(group, f"{{{svg_namespace}}}rect",
                      {"x": str((26 - marker_width) / 2), "width": str(marker_width), "height": "3",
                       "rx": "1.5", "fill": color, "opacity": opacity})
    ET.SubElement(tasks, f"{{{svg_namespace}}}rect",
                  {"id": "hint-stretch-borders", "width": "1", "height": "1", "fill-opacity": "0"})
    # Plasma draws this only for grouped tasks. Add one dot beside the activity marker.
    group_marker = next((group for group in tasks if group.get("id") == "group-expander-bottom"), None)
    if group_marker is not None:
        group_marker.attrib.clear()
        group_marker.set("id", "group-expander-bottom")
        del group_marker[:]
        ET.SubElement(group_marker, f"{{{svg_namespace}}}rect",
                      {"width": "22", "height": "3", "fill-opacity": "0"})
        ET.SubElement(group_marker, f"{{{svg_namespace}}}circle",
                      {"cx": "18", "cy": "1.5", "r": "1.5", "fill": "#a5bac4", "opacity": "0.82"})
        three_windows = copy.deepcopy(group_marker)
        three_windows.set("id", "group-expander-bottom-three")
        extra_dot = copy.deepcopy(three_windows[-1])
        extra_dot.set("cx", "4")
        three_windows.append(extra_dot)
        tasks.append(three_windows)
    write(theme / "widgets/tasks.svg", ET.tostring(tasks, encoding="unicode"))

kvantum_assets = {
    extension: find_data(f"Kvantum/KvAdaptaDark/KvAdaptaDark.{extension}")
    for extension in ("svg", "kvconfig")
}
if all(kvantum_assets.values()):
    kvantum = config_dir / "Kvantum"
    palette = {
        "#263238": "#2e3440", "#29353b": "#202a36", "#2d3a41": "#303d4c",
        "#2d393f": "#374654", "#314047": "#435566", "#1e282d": "#1b2530",
        "#00bcd4": "#8fbcbb",
    }
    for extension, source in kvantum_assets.items():
        style = source.read_text()
        for old, new in palette.items():
            style = style.replace(old, new)
        if extension == "kvconfig":
            for key in ("popup_blurring", "blur_translucent"):
                style = style.replace(f"{key}=false", f"{key}=true")
            style = style.replace("\n[GeneralColors]", "\nreduce_menu_opacity=24\n\n[GeneralColors]")
            glass = style.replace("translucent_windows=false", "translucent_windows=true")
            glass = glass.replace("blurring=false", "blurring=true")
            glass = glass.replace("transparent_dolphin_view=false", "transparent_dolphin_view=true")
            glass = glass.replace("reduce_window_opacity=0", "reduce_window_opacity=30")
        else:
            glass = style
        write(kvantum / "CottageSmoke" / f"CottageSmoke.{extension}", glass)
        write(kvantum / "CottageSmokeSolid" / f"CottageSmokeSolid.{extension}", style)

    mapping = kvantum / "kvantum.kvconfig"
    settings = configparser.ConfigParser(interpolation=None, strict=False)
    settings.optionxform = str
    settings.read(mapping)
    if not settings.has_section("General"):
        settings.add_section("General")
    settings["General"]["theme"] = "CottageSmokeSolid"
    if not settings.has_section("Applications"):
        settings.add_section("Applications")
    apps = settings["Applications"]
    for key, value in list(apps.items()):
        remaining = [app.strip() for app in value.split(",") if app.strip() and app.strip() not in {"dolphin", "kate"}]
        if remaining:
            apps[key] = ",".join(remaining)
        else:
            del apps[key]
    glass_apps = [apps.get("CottageSmoke"), "dolphin", "kate"]
    apps["CottageSmoke"] = ",".join(app for app in glass_apps if app)
    buffer = StringIO()
    settings.write(buffer, space_around_delimiters=False)
    write(mapping, buffer.getvalue())
    print("kvantum-dark")

ghostty = config_dir / "ghostty/config.ghostty"
if not ghostty.exists() and (ghostty.parent / "config").exists():
    ghostty = ghostty.parent / "config"
if ghostty.is_file() or shutil.which("ghostty"):
    terminal = ghostty.read_text() if ghostty.exists() else ""
    for key, value in {"background": "#202a36", "background-opacity": "0.74", "background-blur": "true"}.items():
        line = f"{key} = {value}"
        terminal, count = re.subn(rf"(?m)^\s*{key}\s*=.*$", line, terminal)
        if not count:
            terminal = terminal.rstrip() + "\n" + line + "\n"
    write(ghostty, terminal.lstrip("\n"))
