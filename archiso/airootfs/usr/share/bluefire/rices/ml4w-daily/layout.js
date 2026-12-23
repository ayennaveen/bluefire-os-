var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var topPanel = new Panel;
topPanel.location = "top";
topPanel.floating = true;
topPanel.lengthMode = "fill";
topPanel.alignment = "center";
topPanel.hiding = "none";
topPanel.height = 34;

topPanel.addWidget("org.kde.plasma.kickoff");
topPanel.addWidget("org.kde.plasma.pager");
var spL = topPanel.addWidget("org.kde.plasma.panelspacer");
spL.currentConfigGroup = ["General"];
spL.writeConfig("expanding", true);
topPanel.addWidget("org.kde.plasma.digitalclock");
var spR = topPanel.addWidget("org.kde.plasma.panelspacer");
spR.currentConfigGroup = ["General"];
spR.writeConfig("expanding", true);
topPanel.addWidget("org.kde.plasma.mediacontroller");
topPanel.addWidget("org.kde.plasma.systemtray");

var sideBar = new Panel;
sideBar.location = "left";
sideBar.floating = true;
sideBar.lengthMode = "fit";
sideBar.alignment = "center";
sideBar.hiding = "none";
sideBar.height = 52;

sideBar.addWidget("org.kde.plasma.kickerdash");
var sideTasks = sideBar.addWidget("org.kde.plasma.icontasks");
sideTasks.currentConfigGroup = ["General"];
sideTasks.writeConfig("fill", false);
sideBar.addWidget("org.kde.plasma.showdesktop");

var allDesktops = desktops();
for (var j = 0; j < allDesktops.length; j++) {
    var d = allDesktops[j];
    d.wallpaperPlugin = "org.kde.slideshow";
    d.currentConfigGroup = ["Wallpaper", "org.kde.slideshow", "General"];
    d.writeConfig("SlidePaths", ["/usr/share/wallpapers/BlueFire"]);
    d.writeConfig("SlideInterval", 240);
    d.writeConfig("SlideshowMode", 0);
}
