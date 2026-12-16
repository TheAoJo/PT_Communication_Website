# UniDesk — Deliberately Vulnerable University Portal

UniDesk is a small university help-desk / project-submission web app (flat PHP + MySQL + Apache) built as a **hands-on penetration-testing lab**. It plants eight realistic vulnerabilities across the web app and the host so students can practice a full attack chain: recon → web exploitation → shell → Linux privilege escalation.

> [!WARNING]
> **This software is intentionally insecure.** It ships with weak credentials, a SQL-injectable login, an unrestricted file upload (RCE), and a `www-data → root` backdoor. Run it **only inside an isolated WSL VM**. **Never** deploy it to a public server, a shared network, or the internet. All credentials in this repo are lab-only placeholders, not real secrets.

## Environment

- **Target:** Ubuntu on WSL2 — runs the app, the database, and the weak host services.
- **Attacker:** Kali on WSL2 — same Windows host, attacks the target's IP.

## Quick start

Run inside **Ubuntu WSL** (the default user is `root`, so no `sudo` needed):

```bash
cd "/mnt/c/Users/a2law/Desktop/PT Project"

bash scripts/setup.sh web        # Apache + PHP + MySQL + schema/seed + deploy
bash scripts/setup.sh services   # weak FTP/SSH, MySQL bind, www-data->root (security-sensitive)
```

The app serves at `http://localhost/unidesk/`. Find the target IP with `hostname -I`, then attack it from Kali.

Redeploy after editing the app:

```bash
bash scripts/deploy.sh
```

### Stop the lab

```bash
bash scripts/stop.sh                 # stop all services and disable auto-start
bash scripts/stop.sh --keep-enabled  # stop now, allow restart on next boot
```

Or kill the whole VM from **Windows** (no login needed):

```powershell
wsl --shutdown
```

## Seed logins (lab-only)

Login is by **email**; passwords are stored with **reversible AES encryption** and the key is hardcoded in source (`unidesk/config/secret.php`), so every stored password is decryptable by design.

| Role | Email | Password |
|---|---|---|
| student | `student1@unidesk.local` | `Password1` |
| student | `student2@unidesk.local` | `summer2024` |
| professor | `prof@unidesk.local` | `Teach!123` |
| chair | `chair@unidesk.local` | `chairboss` |

The weak SSH foothold is `labuser` / `labuser123` (unprivileged by design).

## Planted vulnerabilities

| Where | Vulnerability | Stage |
|---|---|---|
| `login.php` | SQL injection — naive `or`/`--` filter, bypass with `' \|\| 1=1#` | Web fundamentals |
| `config/secret.php` + `users.password` | Reversible password encryption (AES key hardcoded in source) | Post-exploitation / loot |
| `submit_project.php` | File upload — `.php*` blacklist + Content-Type check, bypass with `.phtml` + spoofed MIME → RCE | Payloads & shells |
| `view_inquiry.php` | IDOR — ids base64-tokenized (`?ref=`), still no authz check | Web proxies |
| `inquiry_portal.php` | Stored XSS — `<script>` filter, bypass with event handlers (`<img onerror>`) | Web proxies |
| `chair_dashboard.php` | Command injection — metachar blacklist, bypass with newline | Web proxies |
| FTP :21 | Anonymous login → backup dir | Attacking common services |
| SSH :22 | Weak password | Attacking common services |
| host | `www-data → root` via writable config + NOPASSWD sudo | Linux privilege escalation |

Full exploitation steps, open ports, and the planted info-gathering hints are in **[`docs/RUNBOOK.md`](docs/RUNBOOK.md)**.

## Repository layout

```
unidesk/      the vulnerable PHP app (pages, config, includes, assets, uploads)
db/           schema.sql + seed.sql
scripts/      setup.sh, deploy.sh, stop.sh, reseed.sh, sysdiag.sh, verify_*.sh
docs/         RUNBOOK.md (operator guide + full vulnerability map)
```

## Verification

```bash
bash scripts/verify_web.sh       # web vulnerabilities
bash scripts/verify_services.sh  # host services + privesc
```

The lab is verified end-to-end (22/22 probes passing), with every planted vulnerability confirmed exploitable and every legitimate feature working.
