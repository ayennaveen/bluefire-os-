var existing = panels();
for (var i = 0; i < existing.length; i++) { existing[i].remove(); }
var bar = new Panel;
bar.location = "top";
bar.floating = true;
bar.lengthMode = "fill";
bar.alignment = "center";
bar.hiding = "none";
bar.height = 34;
bar.addWidget("org.kde.plasma.kickoff");
bar.addWidget("org.kde.plasma.pager");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.digitalclock");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.systemtray");
