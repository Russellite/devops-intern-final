
#!/usr/bin/env bash

set -euo pipefail

echo "===================================="
echo "       SYSTEM INFORMATION"
echo "===================================="

echo "Current User: $(whoami)"
echo "Effective User ID: $(id -u)"
echo "Hostname: $(hostname)"
echo "Kernel Version: $(uname -r)"
echo "Current Date: $(date -Iseconds)"

echo
echo "---------- DISK USAGE ----------"
df -h

echo
echo "---------- MEMORY USAGE --------"
free -h

echo
echo "---------- DOCKER STATUS -------"

if command -v systemctl >/dev/null 2>&1; then
    docker_status=$(systemctl is-active docker 2>/dev/null || true)
    echo "Docker Daemon: ${docker_status:-unknown}"
else
    echo "Docker Daemon: systemctl unavailable"
fi

echo
echo "===================================="
echo "       SYSTEM CHECK COMPLETE"
echo "===================================="
