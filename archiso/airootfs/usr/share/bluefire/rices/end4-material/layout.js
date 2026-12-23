var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var topPill = new Panel;
topPill.location = "top";
topPill.floating = true;
topPill.lengthMode = "fit";
topPill.alignment = "center";
topPill.hiding = "none";
topPill.height = 36;

topPill.addWidget("org.kde.plasma.pager");
topPill.addWidget("org.kde.plasma.mediacontroller");
topPill.addWidget("org.kde.plasma.digitalclock");
topPill.addWidget("org.kde.plasma.systemmonitor.cpu");
topPill.addWidget("org.kde.plasma.systemtray");

var bottomOverview = new Panel;
bottomOverview.location = "bottom";
bottomOverview.floating = true;
bottomOverview.lengthMode = "fit";
bottomOverview.alignment = "center";
bottomOverview.hiding = "none";
bottomOverview.height = 54;

bottomOverview.addWidget("org.kde.plasma.kickerdash");
var dockTasks = bottomOverview.addWidget("org.kde.plasma.icontasks");
dockTasks.currentConfigGroup = ["General"];
dockTasks.writeConfig("fill", false);
bottomOverview.addWidget("org.kde.plasma.showdesktop");
