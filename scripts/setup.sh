#!/usr/bin/env bash
# UniDesk lab provisioning for Ubuntu (WSL). Run INSIDE the Ubuntu distro.
#
#   bash setup.sh web        # part 1: Apache/PHP/MySQL + database + deploy  (localhost only)
#   bash setup.sh services   # part 2: weak FTP/SSH + MySQL bind + www-data->root  (SECURITY-SENSITIVE)
#   bash setup.sh all        # both
#
# WARNING: part 2 deliberately weakens this host's security (anonymous FTP, a weak
# SSH account, a passwordless sudo path to root). Only run on an isolated WSL lab,
# never on an internet-exposed machine.
set -uo pipefail

MODE="${1:-all}"
ROOT_DB_PW="R00tDBpass!"
APP_DB_PW="unidesk_pw"
SRC="/mnt/c/Users/a2law/Desktop/PT Project"

provision_web() {
  echo "== [web] installing stack =="
  sudo apt-get update -y
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
      apache2 php libapache2-mod-php php-mysql mysql-server rsync

  sudo service apache2 start
  sudo service mysql start

  echo "== [web] database =="
  sudo mysql <<SQL
CREATE DATABASE IF NOT EXISTS unidesk;
CREATE USER IF NOT EXISTS 'unidesk'@'%' IDENTIFIED BY '${APP_DB_PW}';
GRANT ALL PRIVILEGES ON unidesk.* TO 'unidesk'@'%';
FLUSH PRIVILEGES;
SQL
  # Load schema + seed only if the users table is empty (idempotent-ish).
  if ! sudo mysql -N -e "SELECT 1 FROM unidesk.users LIMIT 1" >/dev/null 2>&1; then
    sudo mysql unidesk < "$SRC/db/schema.sql"
    sudo mysql unidesk < "$SRC/db/seed.sql"
  fi

  bash "$SRC/scripts/deploy.sh"
  echo "== [web] ready: http://localhost/unidesk/ =="
}

provision_services() {
  echo "== [services] weak FTP/SSH + privesc (SECURITY-SENSITIVE) =="
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y vsftpd openssh-server mysql-client

  # ---- Anonymous FTP serving a backup copy of the projects + a DB dump ----
  sudo mkdir -p /srv/ftp/backup
  sudo cp -a /var/www/html/unidesk/uploads/projects/. /srv/ftp/backup/ 2>/dev/null || true
  sudo mysqldump unidesk 2>/dev/null | sudo tee /srv/ftp/backup/unidesk_db_backup.sql >/dev/null || true
  sudo bash -c 'cat > /etc/vsftpd.conf' <<'CONF'
listen=YES
anonymous_enable=YES
anon_root=/srv/ftp
no_anon_password=YES
local_enable=YES
write_enable=NO
dirmessage_enable=YES
CONF
  sudo service vsftpd restart || true

  # ---- Weak SSH account ----
  id labuser >/dev/null 2>&1 || sudo useradd -m -s /bin/bash labuser
  echo 'labuser:labuser123' | sudo chpasswd
  sudo sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
  sudo service ssh restart 2>/dev/null || sudo service sshd restart 2>/dev/null || true

  # ---- MySQL reachable on the WSL network ----
  CNF=/etc/mysql/mysql.conf.d/mysqld.cnf
  [ -f "$CNF" ] && sudo sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' "$CNF"
  sudo service mysql restart

  # ---- Privilege escalation: www-data -> root via sudo + world-writable config ----
  sudo install -m 0755 "$SRC/scripts/sysdiag.sh" /usr/local/bin/sysdiag.sh
  sudo mkdir -p /etc/unidesk
  sudo touch /etc/unidesk/sysdiag.conf
  sudo chmod 0666 /etc/unidesk/sysdiag.conf                 # intentional: www-data writable
  echo 'www-data ALL=(root) NOPASSWD: /usr/local/bin/sysdiag.sh' | sudo tee /etc/sudoers.d/unidesk >/dev/null
  sudo chmod 0440 /etc/sudoers.d/unidesk

  # ---- Reinforcing hint: DB root password left world-readable ----
  echo "mysql root password: ${ROOT_DB_PW}" | sudo tee /var/backups/db_root_note.txt >/dev/null
  sudo chmod 0644 /var/backups/db_root_note.txt

  echo "== [services] ready. Target address: $(hostname -I | awk '{print $1}') =="
}

case "$MODE" in
  web)      provision_web ;;
  services) provision_services ;;
  all)      provision_web; provision_services ;;
  *) echo "usage: $0 [web|services|all]"; exit 1 ;;
esac
