var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var pillDock = new Panel;
pillDock.location = "bottom";
pillDock.floating = true;
pillDock.lengthMode = "fit";
pillDock.alignment = "center";
pillDock.hiding = "none";
pillDock.height = 48;

pillDock.addWidget("org.kde.plasma.kickoff");
pillDock.addWidget("org.kde.plasma.pager");
var dockTasks = pillDock.addWidget("org.kde.plasma.icontasks");
dockTasks.currentConfigGroup = ["General"];
dockTasks.writeConfig("fill", false);
pillDock.addWidget("org.kde.plasma.marginsseparator");
pillDock.addWidget("org.kde.plasma.systemtray");
pillDock.addWidget("org.kde.plasma.digitalclock");
pillDock.addWidget("org.kde.plasma.showdesktop");
