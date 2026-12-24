param(
    [switch]$Fast,
    [switch]$Offline,
    [switch]$KeepRunning,
    [string]$VmName = "BlueFire-Builder",
    [int]$SshPort = 2222
)

$ErrorActionPreference = "Stop"

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$VBoxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$KeyPath = Join-Path "E:\OS\VM\$VmName" "id_ed25519"
$OutDir = Join-Path $RepoDir "out"

if (-not (Test-Path $VBoxManage)) {
    throw "VirtualBox VBoxManage not found at $VBoxManage"
}
if (-not (Test-Path $KeyPath)) {
    throw "Builder SSH key not found at $KeyPath. Run the BlueFire-Builder installer first."
}

$vmInfo = & $VBoxManage showvminfo $VmName --machinereadable 2>$null
if ($LASTEXITCODE -ne 0) {
    throw "VirtualBox VM '$VmName' does not exist."
}

$startedHere = $false
$running = & $VBoxManage list runningvms
if ($running -notmatch "`"$([regex]::Escape($VmName))`"") {
    Write-Host ">>> Starting $VmName (headless)..." -ForegroundColor Cyan
    & $VBoxManage startvm $VmName --type headless
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    $startedHere = $true
}

$sshOpts = @(
    "-i", $KeyPath,
    "-p", "$SshPort",
    "-o", "StrictHostKeyChecking=no",
    "-o", "UserKnownHostsFile=/dev/null",
    "-o", "LogLevel=ERROR",
    "-o", "ConnectTimeout=5"
)

Write-Host ">>> Waiting for SSH on 127.0.0.1:$SshPort..." -ForegroundColor Cyan
$ready = $false
for ($i = 0; $i -lt 45; $i++) {
    & ssh @sshOpts "root@127.0.0.1" "echo READY" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $ready = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $ready) {
    throw "Timed out waiting for SSH on $VmName (port $SshPort)."
}

Write-Host ">>> Syncing local repository E:\OS\bluefire-os- into $VmName..." -ForegroundColor Cyan
& ssh @sshOpts "root@127.0.0.1" "rm -rf /opt/bluefire-src && mkdir -p /opt/bluefire-src /opt/bluefire-out"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Push-Location $RepoDir
try {
    $tarItems = Get-ChildItem -Force | Where-Object {
        $_.Name -notin @("out", "work", "pkg-cache", ".git")
    } | ForEach-Object { $_.Name }
    & tar -cf - @tarItems | & ssh @sshOpts "root@127.0.0.1" "tar -xf - -C /opt/bluefire-src"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

$fastVal = if ($Fast) { "1" } else { "0" }
$offlineVal = if ($Offline) { "1" } else { "0" }

Write-Host ">>> Building Blue Fire OS ISO locally inside $VmName (Fast=$fastVal, Offline=$offlineVal)..." -ForegroundColor Cyan
$remoteBuild = @"
set -euo pipefail
export BLUEFIRE_REPO_DIR=/opt/bluefire-src
export BLUEFIRE_PROFILE_DIR=/tmp/bluefire-profile
export BLUEFIRE_WORK_DIR=/tmp/work
export BLUEFIRE_BUILD_LOGS=/tmp/build-logs
export BLUEFIRE_REPO_CACHE=/opt/bluefire-repo-cache
export BLUEFIRE_OFFLINE=$offlineVal
export BLUEFIRE_FAST=$fastVal
export BLUEFIRE_PKG_CACHE=/var/cache/pacman/pkg

cd /opt/bluefire-src
chmod +x scripts/prepare-profile.sh build-local.sh archiso/airootfs/usr/local/bin/bluefire-*
bash scripts/prepare-profile.sh

if [ "$offlineVal" = "1" ]; then
  shopt -s nullglob
  pkgs=(/var/cache/pacman/pkg/*.pkg.tar.*)
  valid=()
  for p in "`${pkgs[@]}"; do
    case "`$p" in *.sig) continue ;; *) valid+=("`$p") ;; esac
  done
  if [ "`${#valid[@]}" -eq 0 ]; then
    echo "Error: no cached packages in /var/cache/pacman/pkg for offline build" >&2
    exit 1
  fi
  db=/var/cache/pacman/pkg/bluefire-offline.db.tar.gz
  if [ ! -f "`$db" ] || [ -n "`$(find /var/cache/pacman/pkg -maxdepth 1 -name '*.pkg.tar.*' ! -name '*.sig' -newer "`$db" -print -quit)" ]; then
    rm -f /var/cache/pacman/pkg/bluefire-offline.db* /var/cache/pacman/pkg/bluefire-offline.files*
    repo-add -n -R "`$db" "`${valid[@]}"
  fi
  cat > /tmp/bluefire-profile/pacman.conf <<'PAC_EOF'
[options]
HoldPkg     = pacman glibc
Architecture = x86_64
CacheDir    = /var/cache/pacman/pkg/
CheckSpace
ParallelDownloads = 5
SigLevel    = Optional TrustAll
LocalFileSigLevel = Optional

[bluefire-offline]
SigLevel = Optional TrustAll
Server = file:///var/cache/pacman/pkg
PAC_EOF
fi

rm -rf /opt/bluefire-out/*
mkarchiso -v -w /tmp/work -o /opt/bluefire-out /tmp/bluefire-profile
rm -rf /tmp/work
(
  cd /opt/bluefire-out
  for f in *.iso; do
    sha256sum "`$f" > "`${f}.sha256"
  done
)
ls -lh /opt/bluefire-out
"@ -replace "`r`n", "`n"

$remoteBuild | & ssh @sshOpts "root@127.0.0.1" "bash -s"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
Write-Host ">>> Copying built ISO + SHA256 to $OutDir..." -ForegroundColor Cyan
& scp -i $KeyPath -P "$SshPort" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR "root@127.0.0.1:/opt/bluefire-out/*" "$OutDir\"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($startedHere -and -not $KeepRunning) {
    Write-Host ">>> Shutting down $VmName cleanly..." -ForegroundColor Cyan
    & ssh @sshOpts "root@127.0.0.1" "systemctl poweroff" 2>$null | Out-Null
    Start-Sleep -Seconds 4
}

$iso = Get-ChildItem $OutDir -Filter "bluefire-os-*.iso" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($iso) {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host " Local Build Complete (Zero GitHub): $($iso.FullName)" -ForegroundColor Green
    Write-Host " Size: $([math]::Round($iso.Length / 1GB, 2)) GB" -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green
}
