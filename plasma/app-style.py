#!/usr/bin/env python3
"""Install the charcoal palette and update the selected applications."""

import configparser
import copy
import gzip
import json
import re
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
breeze = Path("/usr/share/plasma/desktoptheme/breeze-dark")


def nord_palette(colors):
    for old, new in {
        "41,44,48": "46,52,64", "32,35,38": "34,43,55", "20,22,24": "27,35,46",
        "29,153,243": "143,188,187", "61,174,233": "69,103,127", "30,87,116": "59,82,100",
        "39,44,49": "46,52,64", "32,36,40": "34,43,55", "29,31,34": "37,46,58",
    }.items():
        colors = re.sub(rf"(?m)(?<=\=){old}$", new, colors)
    return colors.replace("Name=Breeze Dark", "Name=Cottage Nord Smoke").replace("ColorScheme=BreezeDark", "ColorScheme=CottageNordSmoke")


write(theme / "colors", nord_palette((breeze / "colors").read_text()))
scheme = Path("/usr/share/color-schemes/BreezeDark.colors")
write(data_dir / "color-schemes/CottageNordSmoke.colors", nord_palette(scheme.read_text()))
write(theme / "plasmarc", (breeze / "plasmarc").read_text())
write(theme / "metadata.json", json.dumps({
    "KPlugin": {"Id": "cottage-nord-smoke", "Name": "Cottage Nord Smoke", "Version": "1.0",
                "Description": "Nord-inspired smoked panels and popups"},
    "X-Plasma-API": "5.0",
}, indent=2) + "\n")
default_theme = breeze.with_name("default")
for asset, original, opacity in (
    ("widgets/panel-background", "0.85", "0.50"),
    ("dialogs/background", "0.85", "0.62"),
    ("widgets/background", "0.8", "0.60"),
    ("widgets/tooltip", "0.85", "0.64"),
):
    with gzip.open(default_theme / f"translucent/{asset}.svgz", "rt") as upstream:
        svg = upstream.read().replace(f"opacity:{original};fill:currentColor", f"opacity:{opacity};fill:currentColor")
    write(theme / f"{asset}.svg", svg)
    write(theme / f"translucent/{asset}.svg", svg)

svg_namespace = "http://www.w3.org/2000/svg"
ET.register_namespace("", svg_namespace)
with gzip.open(default_theme / "widgets/tasks.svgz", "rt") as upstream:
    tasks = ET.fromstring(upstream.read())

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
group_marker = next(group for group in tasks if group.get("id") == "group-expander-bottom")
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

kvantum = config_dir / "Kvantum"
source = Path("/usr/share/Kvantum/KvAdaptaDark")
palette = {
    "#263238": "#2e3440", "#29353b": "#202a36", "#2d3a41": "#303d4c",
    "#2d393f": "#374654", "#314047": "#435566", "#1e282d": "#1b2530",
    "#00bcd4": "#8fbcbb",
}
for extension in ("svg", "kvconfig"):
    style = (source / f"KvAdaptaDark.{extension}").read_text()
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
apps["CottageSmoke"] = "dolphin,kate"
buffer = StringIO()
settings.write(buffer, space_around_delimiters=False)
write(mapping, buffer.getvalue())

ghostty = config_dir / "ghostty/config.ghostty"
if not ghostty.exists() and (ghostty.parent / "config").exists():
    ghostty = ghostty.parent / "config"
terminal = ghostty.read_text() if ghostty.exists() else ""
for key, value in {"background": "#202a36", "background-opacity": "0.74", "background-blur": "true"}.items():
    line = f"{key} = {value}"
    terminal, count = re.subn(rf"(?m)^\s*{key}\s*=.*$", line, terminal)
    if not count:
        terminal = terminal.rstrip() + "\n" + line + "\n"
write(ghostty, terminal.lstrip("\n"))
