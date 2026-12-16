# UniDesk Lab — Run-book

> Isolated WSL lab. Deliberately vulnerable. Never expose to the internet.

## Start the lab (inside Ubuntu WSL)

```bash
cd "/mnt/c/Users/a2law/Desktop/PT Project"
bash scripts/setup.sh web        # Apache + PHP + MySQL + DB + deploy (localhost)
bash scripts/setup.sh services   # weak FTP/SSH + MySQL bind + www-data->root (security-sensitive)
```

Redeploy after editing the app:

```bash
bash scripts/deploy.sh
```

Target address (run in Ubuntu): `hostname -I`. From Kali, attack that IP.

## Stop the lab

```bash
bash scripts/stop.sh                 # stop all lab services AND disable auto-start on boot
bash scripts/stop.sh --keep-enabled  # stop now, but let them start again on next boot
```

Or kill the whole WSL VM from **Windows** (PowerShell/cmd), no login needed:

```powershell
wsl --shutdown
```

## User model (important)

- The WSL **default user is `root`** — open Ubuntu (`wsl -d Ubuntu`) and you land as root with full control, no `sudo` needed. Admin the box from here.
- `labuser` / `labuser123` is the **deliberately weak, unprivileged** SSH foothold (Task 9). It is *not* an admin and cannot `sudo` — that is by design. Do not run admin commands as `labuser`; if you get `sudo: ... I'm afraid I can't do that`, you are in the labuser shell — `exit` and reopen as the default (root) user.

## Seed accounts (lab-only)

Roster: **10 students, 5 professors, 2 chairs** (17 users). Login is by **email**; passwords are stored with **reversible AES encryption** (`HEX(AES_ENCRYPT(pw, key))`), key hardcoded in `unidesk/config/secret.php` (`UNIDESK_PW_KEY`) — decryptable, not merely crackable.

| Role | Email (login) | Password |
|---|---|---|
| student | student1@unidesk.local | Password1 |
| student | student2@unidesk.local | summer2024 |
| student | student3@unidesk.local | autumn2024 |
| student | student4@unidesk.local | winter2024 |
| student | student5@unidesk.local | spring2024 |
| student | student6@unidesk.local | hunter2 |
| student | student7@unidesk.local | autumn2023 |
| student | student8@unidesk.local | football |
| student | student9@unidesk.local | letmein |
| student | student10@unidesk.local | trustno1 |
| professor | prof@unidesk.local | Teach!123 |
| professor | prof2@unidesk.local | Grade!2024 |
| professor | prof3@unidesk.local | Research99 |
| professor | prof4@unidesk.local | Tenure2023 |
| professor | prof5@unidesk.local | Lectures1 |
| chair | chair@unidesk.local | chairboss |
| chair | chair2@unidesk.local | deanlist22 |

The two **confidential** inquiries (student2, student4) are the IDOR targets.

## Open ports (after `services`)

| Port | Service | Weakness |
|---|---|---|
| 80 | Apache / UniDesk | web vulns below |
| 21 | vsftpd | anonymous login → `/srv/ftp/backup` (projects + DB dump) |
| 22 | OpenSSH | weak password: `labuser` / `labuser123` |
| 3306 | MySQL | app creds in source; root password in `/var/backups/db_root_note.txt` |

## Planted vulnerabilities → methodology stage

| Page / service | Vulnerability | Stage | Quick exploit |
|---|---|---|---|
| `login.php` | SQL injection (naive `or`/`--` filter) | Web Proxies / Web Fundamentals | filter-evading login `uid=' \|\| 1=1#` (any password); UNION for data extraction / sqlmap with tamper |
| `config/secret.php` + `users.password` | Reversible password encryption (key in source) | Post-exploitation / loot | dump hex passwords via SQLi, read the key from `config/secret.php` (via shell), then `SELECT AES_DECRYPT(UNHEX(password),'un1desk-l3gacy-aes-key') FROM users;` |
| `submit_project.php` | File upload (`.php*` blacklist + Content-Type check) | Payloads & Shell | upload `shell.phtml` with spoofed `Content-Type: application/pdf`, browse `/unidesk/uploads/projects/shell.phtml?c=id` |
| `view_inquiry.php` | IDOR (ids base64-tokenized) | Web Proxies | base64-encode another id into `?ref=` (e.g. `MQ==` for 1) to read others' confidential inquiries |
| `inquiry_portal.php` | Stored XSS (`<script>` filter) | Web Proxies | submit an inquiry whose subject is `<img src=x onerror=alert(1)>`; fires in the staff dashboard |
| `chair_dashboard.php` | Command injection (metachar blacklist) | Web Proxies | System Tools host field with a newline: `127.0.0.1` + newline + `id` |
| FTP (21) | Anonymous login | Attacking Common Services | `ftp anonymous@<target>` → `backup/` |
| SSH (22) | Weak password | Attacking Common Services | `ssh labuser@<target>` / `labuser123` |
| host | www-data → root | Linux Privilege Escalation | as www-data: write `BACKUP_CMD` into `/etc/unidesk/sysdiag.conf`, then `sudo /usr/local/bin/sysdiag.sh` |

## Information-gathering hints (planted)

- `backup_admin_portal.php` is an unlinked legacy page with no hint — discover it by directory brute-forcing (`gobuster`/`ffuf` with a PHP extension list).
- `/var/backups/db_root_note.txt` holds the MySQL root password.
- `unidesk/config/secret.php` holds `UNIDESK_PW_KEY` — the AES key that decrypts every stored user password.
