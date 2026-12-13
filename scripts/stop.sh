#!/usr/bin/env bash
# Stop the UniDesk lab: halt every service the lab exposes, and (by default)
# disable it from starting on the next boot so the vulnerable box never comes
# up on its own. Run INSIDE the Ubuntu distro, as root (wsl -u root) or any
# sudo-capable user.
#
#   bash stop.sh                  # stop the lab services now AND disable auto-start
#   bash stop.sh --keep-enabled   # stop now but leave them enabled to start on next boot
#
set -uo pipefail

# Run privileged whether we are root or a sudo user.
SUDO=""
if [ "$(id -u)" -ne 0 ]; then SUDO="sudo"; fi

SERVICES="apache2 mysql vsftpd ssh"

KEEP_ENABLED=0
[ "${1:-}" = "--keep-enabled" ] && KEEP_ENABLED=1

echo "== stopping lab services =="
for svc in $SERVICES; do
  if $SUDO systemctl stop "$svc" 2>/dev/null; then
    echo "  stopped $svc"
  else
    echo "  $svc not running"
  fi
done

if [ "$KEEP_ENABLED" -eq 0 ]; then
  echo "== disabling auto-start on boot =="
  for svc in $SERVICES; do
    $SUDO systemctl disable "$svc" 2>/dev/null && echo "  disabled $svc" || true
  done
  echo "Lab stopped and will NOT auto-start. Bring it back with scripts/setup.sh or 'systemctl start <svc>'."
else
  echo "Lab stopped (still enabled; will start on next boot)."
fi
