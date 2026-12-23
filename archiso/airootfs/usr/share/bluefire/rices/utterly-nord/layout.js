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
topBar.height = 34;

topBar.addWidget("org.kde.plasma.kickoff");
topBar.addWidget("org.kde.plasma.pager");
var spL = topBar.addWidget("org.kde.plasma.panelspacer");
spL.currentConfigGroup = ["General"];
spL.writeConfig("expanding", true);
topBar.addWidget("org.kde.plasma.digitalclock");
var spR = topBar.addWidget("org.kde.plasma.panelspacer");
spR.currentConfigGroup = ["General"];
spR.writeConfig("expanding", true);
topBar.addWidget("org.kde.plasma.systemmonitor.cpu");
topBar.addWidget("org.kde.plasma.systemtray");

var dock = new Panel;
dock.location = "bottom";
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "none";
dock.height = 50;

var dockTasks = dock.addWidget("org.kde.plasma.icontasks");
dockTasks.currentConfigGroup = ["General"];
dockTasks.writeConfig("fill", false);
dock.addWidget("org.kde.plasma.showdesktop");
