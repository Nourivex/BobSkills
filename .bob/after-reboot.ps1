# Jalankan setelah Windows restart: siapkan WSL, nyalakan Docker, build Bob.
# Usage (PowerShell):  .\.bob\after-reboot.ps1
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$docker = 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'

function Wait-Engine([int]$seconds) {
    $deadline = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $deadline) {
        & $docker info *> $null
        if ($LASTEXITCODE -eq 0) { return $true }
        Start-Sleep -Seconds 3
    }
    return $false
}

Write-Host '== 1/4 WSL =='
& wsl.exe --version *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host 'WSL belum terpasang; menjalankan wsl --install --no-distribution (minta UAC)...'
    $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command',
        'wsl.exe --install --no-distribution --web-download; Read-Host "Tekan Enter untuk menutup"'
    )
    Write-Host "installer exit: $($p.ExitCode)"
}
& wsl.exe --version 2>&1 | ForEach-Object { Write-Host $_ }
if ($LASTEXITCODE -ne 0) { Write-Host 'WSL masih belum siap. Restart sekali lagi lalu jalankan skrip ini.'; exit 1 }

Write-Host '== 2/4 Docker Desktop =='
if (-not (Get-Process 'Docker Desktop' -ErrorAction SilentlyContinue)) {
    Start-Process 'C:\Program Files\Docker\Docker\Docker Desktop.exe'
}
if (-not (Wait-Engine 240)) {
    Write-Host 'Engine Docker belum hidup. Buka Docker Desktop, pastikan tidak ada dialog yang perlu diklik, lalu jalankan ulang.'
    exit 1
}
& $docker version --format 'docker {{.Server.Version}} ({{.Server.Os}})' | Write-Host

Write-Host '== 3/4 Build image Bob =='
& (Join-Path $here 'setup.ps1')
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host '== 4/4 Uji cepat =='
& (Join-Path $here 'bob.cmd') version | Write-Host
