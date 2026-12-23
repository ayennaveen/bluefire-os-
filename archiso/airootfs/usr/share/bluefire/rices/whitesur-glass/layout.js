var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var menuBar = new Panel;
menuBar.location = "top";
menuBar.floating = false;
menuBar.lengthMode = "fill";
menuBar.alignment = "center";
menuBar.hiding = "none";
menuBar.height = 28;

menuBar.addWidget("org.kde.plasma.kickoff");
menuBar.addWidget("org.kde.plasma.appmenu");
var sp = menuBar.addWidget("org.kde.plasma.panelspacer");
sp.currentConfigGroup = ["General"];
sp.writeConfig("expanding", true);
menuBar.addWidget("org.kde.plasma.mediacontroller");
menuBar.addWidget("org.kde.plasma.systemtray");
menuBar.addWidget("org.kde.plasma.digitalclock");

var dock = new Panel;
dock.location = "bottom";
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "none";
dock.height = 56;

dock.addWidget("org.kde.plasma.kickerdash");
var dockTasks = dock.addWidget("org.kde.plasma.icontasks");
dockTasks.currentConfigGroup = ["General"];
dockTasks.writeConfig("fill", false);
dock.addWidget("org.kde.plasma.pager");
dock.addWidget("org.kde.plasma.showdesktop");
