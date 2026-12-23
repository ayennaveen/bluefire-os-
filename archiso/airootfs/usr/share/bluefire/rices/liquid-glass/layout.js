var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var capsule = new Panel;
capsule.location = "bottom";
capsule.floating = true;
capsule.lengthMode = "fit";
capsule.alignment = "center";
capsule.hiding = "none";
capsule.height = 58;

capsule.addWidget("org.kde.plasma.kickerdash");
var capTasks = capsule.addWidget("org.kde.plasma.icontasks");
capTasks.currentConfigGroup = ["General"];
capTasks.writeConfig("fill", false);
capsule.addWidget("org.kde.plasma.marginsseparator");
capsule.addWidget("org.kde.plasma.mediacontroller");
capsule.addWidget("org.kde.plasma.systemtray");
capsule.addWidget("org.kde.plasma.digitalclock");
capsule.addWidget("org.kde.plasma.showdesktop");
