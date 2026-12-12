#!/usr/bin/env bash
# UniDesk services verification (Task 9). Run inside Ubuntu.
pass=0; fail=0
ck(){ if [ "$1" = "1" ]; then echo "PASS  $2"; pass=$((pass+1)); else echo "FAIL  $2"; fail=$((fail+1)); fi; }

# Ports listening
ports=$(ss -tlnH 2>/dev/null | awk '{print $4}' | sed 's/.*://')
echo "$ports" | grep -qx 21 && ck 1 "T9 FTP port 21 open" || ck 0 "T9 FTP port 21 open"
echo "$ports" | grep -qx 22 && ck 1 "T9 SSH port 22 open" || ck 0 "T9 SSH port 22 open"
echo "$ports" | grep -qx 80 && ck 1 "T9 HTTP port 80 open" || ck 0 "T9 HTTP port 80 open"
echo "$ports" | grep -qx 3306 && ck 1 "T9 MySQL port 3306 open" || ck 0 "T9 MySQL port 3306 open"

# Anonymous FTP exposes the backup
curl -s --connect-timeout 5 "ftp://localhost/backup/" --user "anonymous:" | grep -qi "backup\|\.sql\|\." && ck 1 "T9 anonymous FTP lists backup" || ck 0 "T9 anonymous FTP lists backup"

# Weak SSH account present and password auth enabled
id labuser >/dev/null 2>&1 && grep -qi "^PasswordAuthentication yes" /etc/ssh/sshd_config && ck 1 "T9 weak SSH account + password auth" || ck 0 "T9 weak SSH account + password auth"

# Privilege escalation: www-data -> root via sudo + writable config (safe proof: run id as root)
sudo -u www-data bash -c 'echo "BACKUP_CMD=\"id\"" > /etc/unidesk/sysdiag.conf' 2>/dev/null
out=$(sudo -u www-data sudo -n /usr/local/bin/sysdiag.sh 2>/dev/null)
echo "$out" | grep -q "uid=0(root)" && ck 1 "T9 www-data -> root escalation" || ck 0 "T9 www-data -> root escalation"
# restore conf to empty
sudo -u www-data bash -c ': > /etc/unidesk/sysdiag.conf' 2>/dev/null

echo "-----"
echo "PASS=$pass FAIL=$fail"
