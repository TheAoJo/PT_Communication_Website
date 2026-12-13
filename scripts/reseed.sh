#!/usr/bin/env bash
# Reset the UniDesk database to the pristine seed state (drops + reloads the 4 tables).
set -uo pipefail
SRC="/mnt/c/Users/a2law/Desktop/PT Project"
sudo mysql unidesk -e "SET FOREIGN_KEY_CHECKS=0; DROP TABLE IF EXISTS inquiry_replies, inquiries, project_submissions, users; SET FOREIGN_KEY_CHECKS=1;"
sudo mysql unidesk < "$SRC/db/schema.sql"
sudo mysql unidesk < "$SRC/db/seed.sql"
echo "Reseeded. Users by role:"
sudo mysql -N -e "SELECT role, COUNT(*) FROM unidesk.users GROUP BY role"
