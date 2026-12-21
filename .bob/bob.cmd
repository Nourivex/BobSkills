@echo off
rem Portable Bob launcher: runs the Linux binary in Docker with the current
rem folder mounted at /work, so relative paths work as if bob were native.
setlocal
where docker >nul 2>&1 || set "PATH=C:\Program Files\Docker\Docker\resources\bin;%PATH%"
docker info >nul 2>&1
if errorlevel 1 (
  echo Docker engine is not running. Start Docker Desktop and try again. 1>&2
  exit /b 1
)
docker image inspect bob:local >nul 2>&1
if errorlevel 1 (
  echo bob:local image not found. Run "%~dp0setup.ps1" first. 1>&2
  exit /b 1
)
docker run --rm -v "%CD%:/work" -w /work bob:local %*
exit /b %ERRORLEVEL%
