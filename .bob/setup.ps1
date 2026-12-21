# Builds the portable Bob image and checks that it runs.
# Usage (PowerShell):  .\.bob\setup.ps1
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $here 'bob'

if (-not (Test-Path $src)) { throw "Missing binary: $src" }

# Make sure the copy still matches the release checksum.
$sums = Join-Path (Split-Path -Parent $here) 'bob\dist\SHA256SUMS'
if (Test-Path $sums) {
    $want = (Get-Content $sums | Select-Object -First 1).Split(' ')[0].ToLower()
    $got = (Get-FileHash $src -Algorithm SHA256).Hash.ToLower()
    if ($want -ne $got) { throw "SHA256 mismatch for $src (got $got, want $want)" }
    Write-Host "SHA256 ok: $got"
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    $dockerExe = 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'
    if (-not (Test-Path $dockerExe)) {
        throw 'docker not found. Install Docker Desktop and start it, then run this again.'
    }
    $env:Path = "$(Split-Path $dockerExe);$env:Path"
}
docker info *> $null
if ($LASTEXITCODE -ne 0) { throw 'Docker is installed but not running. Start Docker Desktop and run this again.' }

docker build -t bob:local $here
if ($LASTEXITCODE -ne 0) { throw 'docker build failed.' }

$v = (& (Join-Path $here 'bob.cmd') version | Out-String).Trim()
Write-Host "Installed: $v"
Write-Host "Use it with:  .\.bob\bob.cmd spec"
