var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var topBar = new Panel;
topBar.location = "top";
topBar.floating = true;
topBar.lengthMode = "fill";
topBar.alignment = "center";
topBar.hiding = "none";
topBar.height = 36;

topBar.addWidget("org.kde.plasma.kickerdash");
topBar.addWidget("org.kde.plasma.pager");
var spL = topBar.addWidget("org.kde.plasma.panelspacer");
spL.currentConfigGroup = ["General"];
spL.writeConfig("expanding", true);

// Centered Dynamic Island cluster (uses Nothing Island widget if present)
if ("__USE_NOTHING_ISLAND__" === "true") {
    topBar.addWidget("org.omar.nothingisland");
} else {
    topBar.addWidget("org.kde.plasma.mediacontroller");
    topBar.addWidget("org.kde.plasma.digitalclock");
    topBar.addWidget("org.kde.plasma.systemmonitor.cpu");
}

var spR = topBar.addWidget("org.kde.plasma.panelspacer");
spR.currentConfigGroup = ["General"];
spR.writeConfig("expanding", true);
topBar.addWidget("org.kde.plasma.systemtray");

var dock = new Panel;
dock.location = "bottom";
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "none";
dock.height = 54;

dock.addWidget("org.kde.plasma.kickoff");
var dockTasks = dock.addWidget("org.kde.plasma.icontasks");
dockTasks.currentConfigGroup = ["General"];
dockTasks.writeConfig("fill", false);
dock.addWidget("org.kde.plasma.showdesktop");

var allDesktops = desktops();
for (var j = 0; j < allDesktops.length; j++) {
    var d = allDesktops[j];
    d.wallpaperPlugin = "org.kde.slideshow";
    d.currentConfigGroup = ["Wallpaper", "org.kde.slideshow", "General"];
    d.writeConfig("SlidePaths", ["/usr/share/wallpapers/BlueFire"]);
    d.writeConfig("SlideInterval", 180);
    d.writeConfig("SlideshowMode", 0);
}
