var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var island = new Panel;
island.location = "top";
island.floating = true;
island.lengthMode = "fit";
island.alignment = "center";
island.hiding = "none";
island.height = 42;

island.addWidget("org.kde.plasma.kickerdash");
island.addWidget("org.kde.plasma.pager");
island.addWidget("org.kde.plasma.mediacontroller");
island.addWidget("org.kde.plasma.digitalclock");
island.addWidget("org.kde.plasma.systemmonitor.cpu");
island.addWidget("org.kde.plasma.systemmonitor.memory");
island.addWidget("org.kde.plasma.systemtray");

var allDesktops = desktops();
for (var j = 0; j < allDesktops.length; j++) {
    var d = allDesktops[j];
    d.wallpaperPlugin = "org.kde.slideshow";
    d.currentConfigGroup = ["Wallpaper", "org.kde.slideshow", "General"];
    d.writeConfig("SlidePaths", ["/usr/share/wallpapers/BlueFire"]);
    d.writeConfig("SlideInterval", 240);
    d.writeConfig("SlideshowMode", 0);
}
