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
topBar.height = 30;
topBar.addWidget("org.kde.plasma.kickerdash");
topBar.addWidget("org.kde.plasma.appmenu");
var sp = topBar.addWidget("org.kde.plasma.panelspacer");
sp.currentConfigGroup = ["General"];
sp.writeConfig("expanding", true);
topBar.addWidget("org.kde.plasma.systemtray");
topBar.addWidget("org.kde.plasma.digitalclock");

var dock = new Panel;
dock.location = "bottom";
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "none";
dock.height = 54;
dock.addWidget("org.kde.plasma.kickerdash");
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("fill", false);
dock.addWidget("org.kde.plasma.marginsseparator");
dock.addWidget("org.kde.plasma.showdesktop");
