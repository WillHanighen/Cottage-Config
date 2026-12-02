// Reuse the stock task manager so existing launcher pins carry over.
const prefix = "org.kde.plasma.";
if (!screenCount || !screenGeometry(0)?.width) {
    throw new Error("Plasma has no active screen for the panels.");
}
const bottomPanels = panels().filter(panel => panel.location === "bottom" && panel.screen >= 0);
const taskManager = panel => panel.widgets(prefix + "icontasks")[0] || panel.widgets(prefix + "taskmanager")[0];
const existingDock = bottomPanels.find(panel => panel.screen === 0 && taskManager(panel))
    || bottomPanels.find(taskManager)
    || bottomPanels.find(panel => panel.screen === 0)
    || bottomPanels[0];
const dock = existingDock || new Panel;
if (!existingDock) dock.location = "bottom";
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
if (!taskManager(dock)) ensureWidget(dock, "icontasks");
const dots = top.widgets("local.cottage.workspace-dots")[0] || top.addWidget("local.cottage.workspace-dots");
if (!dots || dots.type !== "local.cottage.workspace-dots") {
    throw new Error("Workspace Dots could not be loaded.");
}
for (const name of ["digitalclock", "systemtray"]) {
    if (top.widgets(prefix + name).length) continue;
    const widget = dock.widgets(prefix + name)[0];
    if (widget) top.addWidget(widget);
}
const clock = ensureWidget(top, "digitalclock");
const tray = ensureWidget(top, "systemtray");
const battery = top.widgets(prefix + "battery");
const spacers = top.widgets(prefix + "panelspacer");
while (spacers.length < 2) {
    spacers.push(top.addWidget(prefix + "panelspacer"));
}
const left = [dots, spacers[0], clock, spacers[1]];
const knownIds = new Set([...left, tray, ...battery].map(widget => widget.id));
const remaining = top.widgets().filter(widget => !knownIds.has(widget.id)).sort((a, b) => a.index - b.index);
[...left, ...remaining, ...battery, tray].reverse().forEach(widget => { widget.index = 0; });

tray.currentConfigGroup = ["General"];
const shown = String(tray.readConfig("shownItems", "")).split(",").filter(Boolean);
const hidden = String(tray.readConfig("hiddenItems", "")).split(",").filter(Boolean);
if (!shown.includes("steam")) tray.writeConfig("shownItems", [...shown, "steam"].join(","));
if (hidden.includes("steam")) tray.writeConfig("hiddenItems", hidden.filter(id => id !== "steam").join(","));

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
if (dock.widgets(prefix + "icontasks").length && !dock.widgets("local.cottage.dock-window-count").length) {
    dock.addWidget("local.cottage.dock-window-count");
}

const desktopClock = "local.cottage.desktop-clock";
for (const desktop of desktops()) {
    if (desktop.screen < 0 || desktop.widgets(desktopClock).length) continue;
    const screen = screenGeometry(desktop.screen);
    const width = Math.min(390, screen.width);
    const height = Math.min(122, screen.height);
    desktop.addWidget(desktopClock, (screen.width - width) / 2,
        Math.max(0, screen.height * 0.15 - height / 2), width, height);
}

for (const panel of [top, dock]) {
    print(JSON.stringify({
        edge: panel.location, height: panel.height, visibility: panel.hiding,
        opacity: panel.opacity, length: panel.lengthMode, floating: panel.floating,
        widgets: panel.widgets().sort((a, b) => a.index - b.index).map(widget => widget.type),
    }));
}
