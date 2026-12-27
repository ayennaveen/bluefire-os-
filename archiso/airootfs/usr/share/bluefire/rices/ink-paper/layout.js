var existing = panels();
for (var i = 0; i < existing.length; i++) { existing[i].remove(); }
var bar = new Panel;
bar.location = "top";
bar.floating = false;
bar.lengthMode = "fill";
bar.alignment = "center";
bar.hiding = "none";
bar.height = 26;
bar.addWidget("org.kde.plasma.kickoff");
bar.addWidget("org.kde.plasma.pager");
bar.addWidget("org.kde.plasma.windowlist");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.systemtray");
bar.addWidget("org.kde.plasma.digitalclock");
