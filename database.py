import os
import secrets
import shutil
import sqlite3
from datetime import datetime
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "blood_donation.db"

BLOOD_GROUPS = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"]
AVAILABILITY_STATUSES = ["Available", "Not Available"]
REQUEST_STATUSES = ["Pending", "Approved", "Fulfilled", "Rejected"]


def get_connection():
    conn = sqlite3.connect(DB_PATH, timeout=10)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    conn.execute("PRAGMA busy_timeout = 5000")
    return conn


def _column_exists(cur, table, column):
    return any(row[1] == column for row in cur.execute("PRAGMA table_info(%s)" % table))


def backup_database():
    backup = DB_PATH.with_name(DB_PATH.name + ".bak")
    if DB_PATH.exists() and not backup.exists():
        shutil.copy2(DB_PATH, backup)
    return backup


def migrate_schema():
    conn = get_connection()
    cur = conn.cursor()
    try:
        if not _column_exists(cur, "users", "role"):
            backup_database()
            cur.execute("ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'user'")
        admin_email = os.environ.get("LIFEDROP_ADMIN_EMAIL", "admin@lifedrop.local").strip().lower()
        cur.execute("UPDATE users SET role='admin' WHERE LOWER(email)=?", (admin_email,))
        cur.execute("UPDATE users SET role='user' WHERE role IS NULL OR role=''")
        conn.commit()
    finally:
        conn.close()


def create_tables():
    conn = get_connection()
    cur = conn.cursor()
    cur.executescript("""
    CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        phone TEXT,
        password_hash TEXT NOT NULL,
        gender TEXT,
        date_of_birth TEXT,
        city TEXT,
        state TEXT,
        role TEXT NOT NULL DEFAULT 'user',
        created_at TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS donors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        blood_group TEXT NOT NULL,
        gender TEXT,
        date_of_birth TEXT,
        phone TEXT,
        email TEXT,
        city TEXT,
        state TEXT,
        address TEXT,
        last_donation_date TEXT,
        availability_status TEXT DEFAULT 'Available',
        created_at TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE SET NULL
    );

    CREATE TABLE IF NOT EXISTS blood_banks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        registration_number TEXT,
        contact_person TEXT,
        phone TEXT,
        email TEXT,
        address TEXT,
        city TEXT,
        state TEXT,
        pincode TEXT,
        created_at TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS blood_inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        blood_bank_id INTEGER NOT NULL,
        blood_group TEXT NOT NULL,
        units INTEGER DEFAULT 0,
        last_updated TEXT NOT NULL,
        UNIQUE(blood_bank_id, blood_group),
        FOREIGN KEY(blood_bank_id) REFERENCES blood_banks(id) ON DELETE CASCADE
    );

    CREATE TABLE IF NOT EXISTS blood_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        patient_name TEXT NOT NULL,
        blood_group TEXT NOT NULL,
        units_required INTEGER NOT NULL,
        hospital_name TEXT,
        hospital_address TEXT,
        city TEXT,
        state TEXT,
        contact_number TEXT,
        required_date TEXT,
        emergency_level TEXT DEFAULT 'Normal',
        additional_information TEXT,
        status TEXT DEFAULT 'Pending',
        created_at TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE SET NULL
    );

    CREATE TABLE IF NOT EXISTS donations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        donor_id INTEGER NOT NULL,
        blood_bank_id INTEGER NOT NULL,
        donation_date TEXT NOT NULL,
        blood_group TEXT NOT NULL,
        units_donated INTEGER NOT NULL,
        status TEXT DEFAULT 'Completed',
        FOREIGN KEY(donor_id) REFERENCES donors(id) ON DELETE CASCADE,
        FOREIGN KEY(blood_bank_id) REFERENCES blood_banks(id) ON DELETE CASCADE
    );

    CREATE TABLE IF NOT EXISTS sessions (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        csrf_token TEXT NOT NULL,
        created_at TEXT NOT NULL,
        last_seen TEXT NOT NULL,
        flashes TEXT NOT NULL DEFAULT '[]',
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    CREATE INDEX IF NOT EXISTS idx_sessions_user ON sessions(user_id);
    CREATE INDEX IF NOT EXISTS idx_donors_user ON donors(user_id);
    CREATE INDEX IF NOT EXISTS idx_requests_user ON blood_requests(user_id);
    """)
    conn.commit()
    conn.close()
    migrate_schema()


def seed_sample_data():
    from auth import hash_password, verify_password

    conn = get_connection()
    cur = conn.cursor()
    now = datetime.now().isoformat(timespec="seconds")
    admin_email = os.environ.get("LIFEDROP_ADMIN_EMAIL", "admin@lifedrop.local").strip().lower()
    admin_password = os.environ.get("LIFEDROP_ADMIN_PASSWORD", "")

    cur.execute("SELECT id, password_hash FROM users WHERE LOWER(email)=?", (admin_email,))
    admin = cur.fetchone()
    if not admin:
        if not admin_password:
            admin_password = secrets.token_urlsafe(18)
            bootstrap = BASE_DIR / "admin_bootstrap.txt"
            bootstrap.write_text(
                "Administrator email: %s\nPassword: %s\n" % (admin_email, admin_password),
                encoding="utf-8",
            )
            try:
                bootstrap.chmod(0o600)
            except OSError:
                pass
            print(
                "[LifeDrop] No LIFEDROP_ADMIN_PASSWORD was set. Generated one-time "
                "administrator credentials in admin_bootstrap.txt (delete after use).",
                flush=True,
            )
        cur.execute("""
            INSERT INTO users
            (full_name,email,phone,password_hash,gender,date_of_birth,city,state,role,created_at)
            VALUES (?,?,?,?,?,?,?,?,?,?)
        """, ("LifeDrop Admin", admin_email, "", hash_password(admin_password), "Other",
              "1995-01-01", "Visakhapatnam", "Andhra Pradesh", "admin", now))
    else:
        cur.execute("UPDATE users SET role='admin' WHERE id=?", (admin["id"],))
        if admin_password and not verify_password(admin_password, admin["password_hash"]):
            cur.execute("UPDATE users SET password_hash=? WHERE id=?",
                        (hash_password(admin_password), admin["id"]))

    demo_password = os.environ.get("LIFEDROP_DEMO_PASSWORD", "password123")
    sample_users = [
        ("Arun Kumar", "arun@example.local", "9000000001", "Male", "2000-04-12", "Visakhapatnam", "Andhra Pradesh"),
        ("Priya Rao", "priya@example.local", "9000000002", "Female", "1999-08-20", "Vijayawada", "Andhra Pradesh"),
    ]
    for name, email, phone, gender, dob, city, state in sample_users:
        cur.execute("SELECT id FROM users WHERE email=?", (email,))
        if not cur.fetchone():
            cur.execute("""
                INSERT INTO users
                (full_name,email,phone,password_hash,gender,date_of_birth,city,state,role,created_at)
                VALUES (?,?,?,?,?,?,?,?,?,?)
            """, (name, email, phone, hash_password(demo_password), gender, dob,
                  city, state, "user", now))

    banks = [
        ("City Care Blood Bank", "BB-VSK-001", "Dr. S. Rao", "9000000010",
         "citycare@example.local", "12 Health Avenue", "Visakhapatnam", "Andhra Pradesh", "530016"),
        ("Helping Hands Blood Centre", "BB-VJA-002", "Dr. P. Devi", "9000000020",
         "helpinghands@example.local", "45 Care Road", "Vijayawada", "Andhra Pradesh", "520010"),
    ]
    for bank in banks:
        cur.execute("SELECT id FROM blood_banks WHERE registration_number=?", (bank[1],))
        if not cur.fetchone():
            cur.execute("""
                INSERT INTO blood_banks
                (name,registration_number,contact_person,phone,email,address,city,state,pincode,created_at)
                VALUES (?,?,?,?,?,?,?,?,?,?)
            """, (*bank, now))

    cur.execute("SELECT id FROM blood_banks WHERE registration_number='BB-VSK-001'")
    vsk = cur.fetchone()["id"]
    cur.execute("SELECT id FROM blood_banks WHERE registration_number='BB-VJA-002'")
    vja = cur.fetchone()["id"]

    inventory = {
        vsk: {"A+": 10, "A-": 5, "B+": 8, "B-": 3, "AB+": 4, "AB-": 2, "O+": 15, "O-": 6},
        vja: {"A+": 6, "A-": 2, "B+": 12, "B-": 4, "AB+": 3, "AB-": 1, "O+": 9, "O-": 3},
    }
    for bank_id, groups in inventory.items():
        for group, units in groups.items():
            cur.execute("""
                INSERT INTO blood_inventory
                (blood_bank_id,blood_group,units,last_updated)
                VALUES (?,?,?,?)
                ON CONFLICT(blood_bank_id,blood_group)
                DO UPDATE SET units=excluded.units,last_updated=excluded.last_updated
            """, (bank_id, group, units, now))

    cur.execute("SELECT id FROM users WHERE email='arun@example.local'")
    arun_id = cur.fetchone()["id"]
    cur.execute("SELECT id FROM users WHERE email='priya@example.local'")
    priya_id = cur.fetchone()["id"]

    donors = [
        (arun_id, "O+", "Male", "2000-04-12", "9000000001", "arun@example.local",
         "Visakhapatnam", "Andhra Pradesh", "Demo Street 1", "2026-06-10", "Available"),
        (priya_id, "A+", "Female", "1999-08-20", "9000000002", "priya@example.local",
         "Vijayawada", "Andhra Pradesh", "Demo Street 2", "2026-05-15", "Available"),
    ]
    for donor in donors:
        cur.execute("SELECT id FROM donors WHERE user_id=?", (donor[0],))
        if not cur.fetchone():
            cur.execute("""
                INSERT INTO donors
                (user_id,blood_group,gender,date_of_birth,phone,email,city,state,address,
                 last_donation_date,availability_status,created_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?)
            """, (*donor, now))

    conn.commit()
    conn.close()


if __name__ == "__main__":
    create_tables()
    seed_sample_data()
    print(f"Database ready: {DB_PATH}")
