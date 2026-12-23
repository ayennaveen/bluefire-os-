var existing = panels();
for (var i = 0; i < existing.length; i++) {
    existing[i].remove();
}

var pill = new Panel;
pill.location = "top";
pill.floating = true;
pill.lengthMode = "fit";
pill.alignment = "center";
pill.hiding = "none";
pill.height = 36;

pill.addWidget("org.kde.plasma.kickoff");
var pillTasks = pill.addWidget("org.kde.plasma.icontasks");
pillTasks.currentConfigGroup = ["General"];
pillTasks.writeConfig("fill", false);
pill.addWidget("org.kde.plasma.digitalclock");
pill.addWidget("org.kde.plasma.systemtray");
