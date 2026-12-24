var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var topBar = new Panel;
topBar.location = "top";
topBar.floating = false;
topBar.lengthMode = "fill";
topBar.alignment = "center";
topBar.hiding = "none";
topBar.height = 32;
topBar.addWidget("org.kde.plasma.kickerdash");
topBar.addWidget("org.kde.plasma.pager");
var tasks = topBar.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("fill", false);
var sp = topBar.addWidget("org.kde.plasma.panelspacer");
sp.currentConfigGroup = ["General"];
sp.writeConfig("expanding", true);
topBar.addWidget("org.kde.plasma.digitalclock");
topBar.addWidget("org.kde.plasma.systemtray");
topBar.addWidget("org.kde.plasma.showdesktop");
