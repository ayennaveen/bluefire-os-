var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var taskbar = new Panel;
taskbar.location = "bottom";
taskbar.floating = false;
taskbar.lengthMode = "fill";
taskbar.alignment = "center";
taskbar.hiding = "none";
taskbar.height = 44;

taskbar.addWidget("org.kde.plasma.kickoff");
taskbar.addWidget("org.kde.plasma.pager");
var tasks = taskbar.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("fill", true);
taskbar.addWidget("org.kde.plasma.marginsseparator");
taskbar.addWidget("org.kde.plasma.systemtray");
taskbar.addWidget("org.kde.plasma.digitalclock");
taskbar.addWidget("org.kde.plasma.showdesktop");
