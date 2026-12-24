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
island.addWidget("org.kde.plasma.systemtray");
island.addWidget("org.kde.plasma.showdesktop");
