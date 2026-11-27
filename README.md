# LifeDrop — Blood Donation & Blood Bank Management

A beginner-friendly web application built with Python 3, Bottle, SQLite3, HTML, CSS and vanilla JavaScript.

## Features

- Secure registration and login with PBKDF2 password hashing
- Server-side sessions, session expiry, session regeneration and CSRF protection
- Role-based access control: `admin` and `user`
- Donor registration and profile management
- Donor search with privacy protection
- Blood bank search and live inventory
- Blood request workflow and request history
- Donation history (own records only)
- Redesigned user and admin dashboards with real database statistics
- Responsive layout, micro-animations and reduced-motion support
- JSON API endpoints

## Ubuntu / Linux setup

```bash
sudo apt update
sudo apt install python3 python3-pip python3-venv sqlite3

cd blood_donation_app
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

## Configuration

All configuration is optional for local development and read from environment variables:

| Variable | Purpose |
| --- | --- |
| `LIFEDROP_ADMIN_EMAIL` | Administrator email (default: `admin@lifedrop.local`) |
| `LIFEDROP_ADMIN_PASSWORD` | Administrator password. Set this before first run in any shared/production deployment. If omitted, a random one-time password is written to `admin_bootstrap.txt` (mode 0600, Git-ignored) and should be deleted after use. |
| `LIFEDROP_DEMO_PASSWORD` | Password for the two local sample users (default: `password123`) |
| `LIFEDROP_SESSION_IDLE_MINUTES` | Idle session timeout (default: `120`) |
| `LIFEDROP_SESSION_MAX_HOURS` | Absolute session lifetime (default: `12`) |
| `LIFEDROP_MAX_FAILED_LOGINS` | Failed sign-in attempts before lockout (default: `8`) |
| `LIFEDROP_LOGIN_LOCKOUT_SECONDS` | Lockout window in seconds (default: `900`) |
| `LIFEDROP_COOKIE_SECURE` | Set to `1` to force Secure cookies when testing HTTPS behind a proxy |
| `LIFEDROP_HOST`, `LIFEDROP_PORT` | Bind address and port (defaults: `localhost`, `8080`) |
| `LIFEDROP_DEBUG` | Set to `1` only for local debugging. Debug/reloader is off by default. |

Example:

```bash
export LIFEDROP_ADMIN_EMAIL="admin@example.com"
export LIFEDROP_ADMIN_PASSWORD="choose-a-long-unique-password"
python3 app.py
```

Open <http://localhost:8080>.

## Local sample accounts

These accounts exist only to make the demo usable on a developer machine. Change `LIFEDROP_DEMO_PASSWORD` for any shared installation.

- `arun@example.local` — O+ donor, Visakhapatnam
- `priya@example.local` — A+ donor, Vijayawada

The administrator password is **never** documented. Set `LIFEDROP_ADMIN_PASSWORD` yourself; otherwise a random password is written once to the Git-ignored `admin_bootstrap.txt` file. The existing SQLite records are preserved. A `blood_donation.db.bak` backup is created automatically before the first schema migration.

## Database

The database file `blood_donation.db` is generated/updated automatically and is not committed. Existing local records are preserved by the schema migration that adds the `role` and `sessions` structures. The generated backup `blood_donation.db.bak` is also ignored by Git.

Inspect it with:

```bash
sqlite3 blood_donation.db
.tables
.schema users
SELECT id, email, role FROM users;
.quit
```

## Main routes

- `/` — homepage with live database statistics
- `/register`, `/login`, `/logout`
- `/dashboard`, `/profile`, `/my-requests`, `/donation-history`
- `/donate`, `/donor-profile`
- `/find-blood`, `/find-donors`, `/blood-banks`, `/blood-availability`
- `/request-blood`
- `/admin`, `/admin/users`, `/admin/donors`, `/admin/donations`, `/admin/blood-banks`, `/admin/inventory`, `/admin/requests`
- `/about`, `/contact`

## JSON API

- `/api/blood-availability`
- `/api/donors`
- `/api/blood-banks`

```bash
curl http://localhost:8080/api/blood-availability
```

## Testing checklist

1. Register a new user and confirm the success notification.
2. Try duplicate email registration and mismatched passwords.
3. Log in with correct and incorrect credentials.
4. Open `/dashboard` while signed out.
5. Open `/admin` as a normal user (expected: HTTP 403).
6. Open `/admin` as the configured administrator.
7. Submit a blood request and check `/my-requests`.
8. Update your own profile and donor profile.
9. Confirm donor contact details are hidden while signed out.
10. Submit a form without its CSRF token (expected: HTTP 403).
11. Log out, then press the browser back button on a protected page.
12. Reuse an old session cookie (expected: redirected to sign-in).

## Important

This is an educational application. Real blood availability, donor eligibility, medical decisions and emergency coordination must always be handled by qualified healthcare professionals and authorized blood banks.
