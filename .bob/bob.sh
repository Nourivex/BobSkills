#!/bin/sh
# Portable Bob launcher for Git Bash / MSYS. Usage: .bob/bob.sh spec
exec docker run --rm -v "$(pwd -W 2>/dev/null || pwd):/work" -w /work bob:local "$@"
