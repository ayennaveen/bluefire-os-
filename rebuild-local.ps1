param(
    [switch]$Offline,
    [switch]$Release,
    [switch]$KeepRunning,
    [string]$VmName = "BlueFire-Builder",
    [int]$SshPort = 2222
)

$ErrorActionPreference = "Stop"

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$VBoxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$KeyPath = "E:\OS\VM\arch-builder\id_ed25519"
$IsoOutDir = "E:\OS\ISO"
$PkgCacheHost = "E:\OS\pkg-cache"

if (-not (Test-Path $VBoxManage)) { throw "VBoxManage not found at $VBoxManage" }
if (-not (Test-Path $KeyPath)) { throw "Builder SSH key not found at $KeyPath" }
New-Item -ItemType Directory -Force -Path $IsoOutDir, $PkgCacheHost | Out-Null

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

Write-Host ">>> Waiting for SSH banner on 127.0.0.1:$SshPort..." -ForegroundColor Cyan
$ready = $false
for ($i = 0; $i -lt 45; $i++) {
    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
        $ar = $tcp.BeginConnect("127.0.0.1", $SshPort, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne(1500, $false) -and $tcp.Connected) {
            $stream = $tcp.GetStream()
            $stream.ReadTimeout = 2000
            $buf = New-Object byte[] 16
            $n = $stream.Read($buf, 0, $buf.Length)
            if ($n -gt 0) {
                & ssh @sshOpts "root@127.0.0.1" "echo READY" 2>$null | Out-Null
                if ($LASTEXITCODE -eq 0) { $ready = $true; break }
            }
        }
    } catch {
    } finally {
        $tcp.Close()
    }
    Start-Sleep -Seconds 2
}
if (-not $ready) { throw "Timed out waiting for SSH on $VmName" }

$fastFlag = if ($Release) { "" } else { "--fast" }
$offlineFlag = if ($Offline) { "--offline" } else { "" }

$remoteScript = @"
set -euo pipefail
mkdir -p /mnt/bluefire-repo /mnt/iso-out /mnt/pkg-cache /opt/bluefire-src /opt/bluefire-repo-cache
mountpoint -q /mnt/bluefire-repo || mount -t vboxsf -o uid=0,gid=0 bluefire_repo /mnt/bluefire-repo
mountpoint -q /mnt/iso-out      || mount -t vboxsf -o uid=0,gid=0 bluefire_iso /mnt/iso-out
if ! mountpoint -q /mnt/pkg-cache; then
  mount /mnt/pkg-cache || mount /dev/disk/by-label/BLUEFIRE_CACHE /mnt/pkg-cache
fi

rm -rf /opt/bluefire-src/*
rsync -a --delete --exclude '.git' --exclude 'out' --exclude 'work' --exclude 'pkg-cache' /mnt/bluefire-repo/ /opt/bluefire-src/
cd /opt/bluefire-src
chmod +x build-local.sh scripts/prepare-profile.sh archiso/airootfs/usr/local/bin/bluefire-*

export BLUEFIRE_PKG_CACHE=/mnt/pkg-cache
export BLUEFIRE_REPO_CACHE=/opt/bluefire-repo-cache
export BLUEFIRE_PROFILE_DIR=/var/tmp/bluefire-profile
export BLUEFIRE_WORK_DIR=/var/tmp/bluefire-work
export BLUEFIRE_BUILD_LOGS=/var/tmp/bluefire-build-logs
export BLUEFIRE_OUT_DIR=/mnt/iso-out/.local-tmp
rm -rf "`$BLUEFIRE_WORK_DIR" "`$BLUEFIRE_PROFILE_DIR" "`$BLUEFIRE_OUT_DIR"
mkdir -p "`$BLUEFIRE_OUT_DIR"

bash ./build-local.sh $fastFlag $offlineFlag --cache-dir /mnt/pkg-cache

mv -f "`$BLUEFIRE_OUT_DIR"/bluefire-os-*.iso /mnt/iso-out/
mv -f "`$BLUEFIRE_OUT_DIR"/bluefire-os-*.iso.sha256 /mnt/iso-out/
rm -rf "`$BLUEFIRE_OUT_DIR" "`$BLUEFIRE_PROFILE_DIR" "`$BLUEFIRE_WORK_DIR"
ls -lh /mnt/iso-out/bluefire-os-*.iso*
"@ -replace "`r`n", "`n"

Write-Host ">>> Building Blue Fire OS ISO locally (Offline=$([bool]$Offline), Fast=$(-not [bool]$Release))..." -ForegroundColor Cyan
$remoteScript | & ssh @sshOpts "root@127.0.0.1" "tr -d '\r' | bash -s"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($startedHere -and -not $KeepRunning) {
    Write-Host ">>> Powering off $VmName cleanly..." -ForegroundColor Cyan
    & ssh @sshOpts "root@127.0.0.1" "systemctl poweroff" 2>$null | Out-Null
    Start-Sleep -Seconds 4
}

$built = Get-ChildItem $IsoOutDir -Filter "bluefire-os-*.iso" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($built) {
    Write-Host ""
    Write-Host "=================================================================" -ForegroundColor Green
    Write-Host " Blue Fire OS Local ISO Built: $($built.FullName)" -ForegroundColor Green
    Write-Host " Size: $([math]::Round($built.Length / 1GB, 2)) GB" -ForegroundColor Green
    Write-Host " Cached packages: $PkgCacheHost" -ForegroundColor Green
    Write-Host " Offline rebuild command: .\rebuild-local.ps1 -Offline" -ForegroundColor Green
    Write-Host "=================================================================" -ForegroundColor Green
}
