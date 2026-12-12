#!/bin/bash
# UniDesk system diagnostics / backup helper.
# Installed to /usr/local/bin and invoked as root via sudo by the chair's System Tools.
#
# LAB WEAKNESS (intentional): it sources a config file that is world-writable
# (/etc/unidesk/sysdiag.conf) and then runs BACKUP_CMD as root. A low-privilege
# user (e.g. www-data) who can write that config gains root -> privilege escalation.
CONF="/etc/unidesk/sysdiag.conf"
echo "[sysdiag] started $(date)"
if [ -f "$CONF" ]; then
  # shellcheck disable=SC1090
  . "$CONF"
fi
echo "[sysdiag] backup command: ${BACKUP_CMD:-<none>}"
eval "${BACKUP_CMD:-echo 'nothing to do'}"
echo "[sysdiag] done"
