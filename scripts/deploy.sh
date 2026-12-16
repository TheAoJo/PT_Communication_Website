#!/usr/bin/env bash
# Deploy the UniDesk source from the Windows project folder into the Apache docroot
# inside Ubuntu (WSL), and re-apply the intentional permissions.
set -uo pipefail

SRC="/mnt/c/Users/a2law/Desktop/PT Project/unidesk"
DST="/var/www/html/unidesk"

if [ ! -d "$SRC" ]; then echo "source not found: $SRC"; exit 1; fi

sudo rm -rf "$DST"
sudo mkdir -p "$DST"
sudo cp -a "$SRC"/. "$DST"/
sudo mkdir -p "$DST/uploads/projects"
# Intentional: world-writable uploads dir (file-upload / shell lab).
sudo chmod -R 0777 "$DST/uploads"
sudo chown -R www-data:www-data "$DST"

# Intentional (lab): make .phtml execute as PHP. The upload filter blacklists .php* but
# not .phtml, so this is the extension-bypass target for the file-upload exercise.
sudo bash -c 'cat > /etc/apache2/conf-available/unidesk-phtml.conf' <<'CONF'
<FilesMatch "\.phtml$">
    SetHandler application/x-httpd-php
</FilesMatch>
CONF
sudo a2enconf unidesk-phtml >/dev/null 2>&1 || true
sudo service apache2 reload 2>/dev/null || sudo systemctl reload apache2 2>/dev/null || true

echo "Deployed to $DST"
