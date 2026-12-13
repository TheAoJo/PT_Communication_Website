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

| Role | Email (login) | Password |
|---|---|---|
| student | student1@unidesk.local | Password1 |
| student | student2@unidesk.local | summer2024 |
| professor | prof@unidesk.local | Teach!123 |
| chair | chair@unidesk.local | chairboss |

Login is by **email**. Passwords are stored as MD5 (crackable).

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
| `login.php` | SQL injection | Web Proxies / Web Fundamentals | login `uid=' OR 1=1 -- ` (any password) |
| `submit_project.php` | Unrestricted file upload | Payloads & Shell | upload `shell.php`, browse `/unidesk/uploads/projects/shell.php?c=id` |
| `view_inquiry.php` | IDOR | Web Proxies | change `?id=` to read other students' confidential inquiries |
| `inquiry_portal.php` | Stored XSS | Web Proxies | submit an inquiry whose subject is `<script>…</script>`; fires in the staff dashboard |
| `chair_dashboard.php` | Command injection | Web Proxies | System Tools host field: `127.0.0.1; id` |
| FTP (21) | Anonymous login | Attacking Common Services | `ftp anonymous@<target>` → `backup/` |
| SSH (22) | Weak password | Attacking Common Services | `ssh labuser@<target>` / `labuser123` |
| host | www-data → root | Linux Privilege Escalation | as www-data: write `BACKUP_CMD` into `/etc/unidesk/sysdiag.conf`, then `sudo /usr/local/bin/sysdiag.sh` |

## Information-gathering hints (planted)

- HTML comment in `login.php`: `backup_admin_portal.php` (hidden legacy page) and `dev@unidesk.local`.
- `/var/backups/db_root_note.txt` holds the MySQL root password.
