// Reuse the stock task manager so existing launcher pins carry over.
const prefix = "org.kde.plasma.";
const bottomPanels = panels().filter(panel => panel.location === "bottom" && panel.screen >= 0);
const candidates = bottomPanels.filter(panel => panel.widgets(prefix + "icontasks").length);
const dock = candidates.find(panel => panel.screen === 0) || candidates[0];
if (!dock) {
    throw new Error("Add an Icons-only Task Manager to a bottom panel before applying Cottage Config.");
}
const topPanels = panels().filter(panel => panel.location === "top" && panel.screen === dock.screen);
const existingTop = topPanels.find(panel => panel.widgets(prefix + "digitalclock").length) || topPanels[0];
const top = existingTop || new Panel;
if (!existingTop) {
    top.screen = dock.screen;
    top.location = "top";
}

function ensureWidget(panel, name) {
    return panel.widgets(prefix + name)[0] || panel.addWidget(prefix + name);
}

ensureWidget(dock, "kickoff");
const dots = top.widgets("local.cottage.workspace-dots")[0] || top.addWidget("local.cottage.workspace-dots");
if (!dots || dots.type !== "local.cottage.workspace-dots") {
    throw new Error("Workspace Dots could not be loaded.");
}
if (!existingTop) {
    for (const name of ["digitalclock", "systemtray"]) {
        const widget = dock.widgets(prefix + name)[0];
        if (widget) top.addWidget(widget);
    }
    for (const name of ["pager", "showdesktop"]) {
        for (const widget of dock.widgets(prefix + name)) widget.remove();
    }
}
const clock = ensureWidget(top, "digitalclock");
const tray = ensureWidget(top, "systemtray");
const battery = ensureWidget(top, "battery");
battery.currentConfigGroup = ["General"];
battery.writeConfig("showPercentage", true);
for (const name of ["kickoff", "pager", "colorpicker", "cameraindicator"]) {
    for (const widget of top.widgets(prefix + name)) widget.remove();
}
const spacers = top.widgets(prefix + "panelspacer");
while (spacers.length < 2) {
    spacers.push(top.addWidget(prefix + "panelspacer"));
}
const left = [dots, spacers[0], clock, spacers[1]];
const knownIds = new Set([...left, tray, battery].map(widget => widget.id));
const remaining = top.widgets().filter(widget => !knownIds.has(widget.id)).sort((a, b) => a.index - b.index);
[...left, ...remaining, battery, tray].reverse().forEach(widget => { widget.index = 0; });

tray.currentConfigGroup = ["General"];
const enabled = String(tray.readConfig("extraItems", "")).split(",")
    .filter(id => id && id !== prefix + "battery");
const shown = ["networkmanagement", "volume"].map(name => prefix + name)
    .concat(["mullvad-vpn", "Mullvad VPN", "discord", "Discord", "ROG Control Center"]);
const attention = [prefix + "cameraindicator", prefix + "notifications"];
// A newly added tray may not yet have filled in its default applet list.
if (enabled.length) tray.writeConfig("extraItems", enabled.join(","));
const overflow = enabled.concat(["steam", "Cachy-Update"]).filter(id => !shown.includes(id) && !attention.includes(id));
tray.writeConfig("showAllItems", false);
tray.writeConfig("shownItems", shown.join(","));
tray.writeConfig("hiddenItems", overflow.join(","));

top.floating = false;
top.height = 32;
top.lengthMode = "fill";
top.hiding = "none";
top.opacity = "translucent";

dock.floating = true;
dock.height = 46;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "dodgewindows";
dock.opacity = "translucent";
if (!dock.widgets("local.cottage.dock-window-count").length) {
    dock.addWidget("local.cottage.dock-window-count");
}

const desktopClock = "local.cottage.desktop-clock";
for (const desktop of desktops()) {
    if (desktop.screen < 0 || desktop.widgets(desktopClock).length) continue;
    const screen = screenGeometry(desktop.screen);
    const width = Math.min(390, screen.width);
    const height = 122;
    desktop.addWidget(desktopClock, (screen.width - width) / 2,
        screen.height * 0.15 - height / 2, width, height);
}

for (const panel of [top, dock]) {
    print(JSON.stringify({
        edge: panel.location, height: panel.height, visibility: panel.hiding,
        opacity: panel.opacity, length: panel.lengthMode, floating: panel.floating,
        widgets: panel.widgets().sort((a, b) => a.index - b.index).map(widget => widget.type),
    }));
}
