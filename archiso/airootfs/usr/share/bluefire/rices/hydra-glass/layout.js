var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var topGlass = new Panel;
topGlass.location = "top";
topGlass.floating = true;
topGlass.lengthMode = "fill";
topGlass.alignment = "center";
topGlass.hiding = "none";
topGlass.height = 36;

topGlass.addWidget("org.kde.plasma.kickoff");
topGlass.addWidget("org.kde.plasma.pager");
var spL = topGlass.addWidget("org.kde.plasma.panelspacer");
spL.currentConfigGroup = ["General"];
spL.writeConfig("expanding", true);
topGlass.addWidget("org.kde.plasma.mediacontroller");
topGlass.addWidget("org.kde.plasma.digitalclock");
if ("__USE_GLASSY_MONITOR__" === "true") {
    topGlass.addWidget("org.muddyblack.glassySystemMonitor");
} else {
    topGlass.addWidget("org.kde.plasma.systemmonitor.cpu");
}
var spR = topGlass.addWidget("org.kde.plasma.panelspacer");
spR.currentConfigGroup = ["General"];
spR.writeConfig("expanding", true);
topGlass.addWidget("org.kde.plasma.systemtray");

var bottomDock = new Panel;
bottomDock.location = "bottom";
bottomDock.floating = true;
bottomDock.lengthMode = "fit";
bottomDock.alignment = "center";
bottomDock.hiding = "none";
bottomDock.height = 54;

bottomDock.addWidget("org.kde.plasma.kickerdash");
var dockTasks = bottomDock.addWidget("org.kde.plasma.icontasks");
dockTasks.currentConfigGroup = ["General"];
dockTasks.writeConfig("fill", false);
bottomDock.addWidget("org.kde.plasma.showdesktop");

var allDesktops = desktops();
for (var j = 0; j < allDesktops.length; j++) {
    var d = allDesktops[j];
    d.wallpaperPlugin = "org.kde.slideshow";
    d.currentConfigGroup = ["Wallpaper", "org.kde.slideshow", "General"];
    d.writeConfig("SlidePaths", ["/usr/share/wallpapers/BlueFire"]);
    d.writeConfig("SlideInterval", 180);
    d.writeConfig("SlideshowMode", 0);
}
