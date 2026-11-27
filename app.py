import json
import logging
import os
import re
import sqlite3
from datetime import datetime
from pathlib import Path

from bottle import Bottle, abort, redirect, request, response, static_file, template

from auth import (
    CSRF_FIELD,
    add_flash,
    admin_required,
    clear_login_failures,
    csrf_protected,
    csrf_token,
    current_user,
    destroy_session,
    establish_session,
    login_is_locked,
    login_required,
    needs_rehash,
    pop_flashes,
    record_failed_login,
    safe_next,
    verify_password,
    _wants_json,
    cleanup_sessions,
)
from database import (
    AVAILABILITY_STATUSES,
    BLOOD_GROUPS,
    REQUEST_STATUSES,
    create_tables,
    get_connection,
    seed_sample_data,
)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s [lifedrop] %(message)s",
)
logger = logging.getLogger(__name__)

app = Bottle()
BASE_DIR = Path(__file__).resolve().parent
GENDERS = ["Prefer not to say", "Male", "Female", "Other"]
EMERGENCY_LEVELS = ["Normal", "Urgent", "Emergency"]


def render(page, **kwargs):
    import bottle

    context = common_context()
    context.update(kwargs)
    old_path = bottle.TEMPLATE_PATH[:]
    bottle.TEMPLATE_PATH.insert(0, str(BASE_DIR / "views"))
    try:
        return template(page, **context)
    finally:
        bottle.TEMPLATE_PATH[:] = old_path


def common_context():
    user = current_user()
    path = request.path
    if path == "/":
        active = "home"
    elif path.startswith("/find"):
        active = "find"
    elif path.startswith("/donate") or path.startswith("/donor-profile"):
        active = "donate"
    elif path.startswith("/blood-banks"):
        active = "banks"
    elif path.startswith("/blood-availability"):
        active = "availability"
    elif path.startswith("/admin"):
        active = "admin"
    elif path.startswith(("/dashboard", "/profile", "/my-requests", "/donation-history")):
        active = "dashboard"
    else:
        active = ""

    notices = {
        "registered": "Registration complete. You can sign in now.",
        "logged_out": "You have been signed out securely.",
        "created": "Your request was submitted successfully.",
        "updated": "Your changes were saved.",
    }
    flashes = pop_flashes()
    for key, message in notices.items():
        if request.query.get(key):
            flashes.append({"message": message, "category": "success"})
            break

    if user:
        response.headers["Cache-Control"] = "no-store, max-age=0"

    return {
        "user_id": user["id"] if user else None,
        "current_user": dict(user) if user else None,
        "is_admin": bool(user and user.get("role") == "admin"),
        "csrf_token": csrf_token(),
        "flashes": flashes,
        "blood_groups": BLOOD_GROUPS,
        "availability_statuses": AVAILABILITY_STATUSES,
        "request_statuses": REQUEST_STATUSES,
        "active": active,
    }


def form_value(name):
    return request.forms.get(name, "").strip()


def query_value(name):
    return request.query.get(name, "").strip()


def form_values(*names):
    return {name: request.forms.get(name, "") for name in names}


def valid_email(email):
    return bool(email) and len(email) <= 254 and bool(
        re.match(r"^[^@\s]+@[^@\s]+\.[^@\s]+$", email)
    )


def valid_date(value):
    if not value:
        return True
    try:
        datetime.strptime(value, "%Y-%m-%d")
        return True
    except ValueError:
        return False


def valid_phone(value):
    return not value or bool(re.fullmatch(r"[+\d][\d\s()-]{6,18}", value))


def as_int(value, default=0, minimum=None, maximum=None):
    try:
        number = int(value)
    except (TypeError, ValueError):
        return default
    if minimum is not None:
        number = max(minimum, number)
    if maximum is not None:
        number = min(maximum, number)
    return number


def error_page(status, title, message):
    response.status = status
    if _wants_json():
        response.content_type = "application/json"
        return json.dumps({"error": status, "message": message})
    try:
        return render("error", status=status, error_title=title, error_message=message)
    except Exception:
        logger.exception("Failed to render error page")
        response.content_type = "text/html; charset=utf-8"
        return (
            "<!doctype html><title>LifeDrop</title><main style='font-family:sans-serif;"
            "max-width:600px;margin:80px auto;text-align:center'>"
            "<h1>%s</h1><p>%s</p><a href='/'>Return home</a></main>" % (status, message)
        )


@app.route("/static/<filepath:path>")
def server_static(filepath):
    return static_file(filepath, root=str(BASE_DIR / "static"))


@app.get("/")
def home():
    conn = get_connection()
    try:
        stats = {
            "donors": conn.execute("SELECT COUNT(*) FROM donors").fetchone()[0],
            "groups": conn.execute(
                "SELECT COUNT(DISTINCT blood_group) FROM blood_inventory WHERE units > 0"
            ).fetchone()[0],
            "banks": conn.execute("SELECT COUNT(*) FROM blood_banks").fetchone()[0],
            "donations": conn.execute(
                "SELECT COUNT(*) FROM donations WHERE status='Completed'"
            ).fetchone()[0],
            "requests": conn.execute("SELECT COUNT(*) FROM blood_requests").fetchone()[0],
            "units": conn.execute(
                "SELECT COALESCE(SUM(units),0) FROM blood_inventory"
            ).fetchone()[0],
        }
    finally:
        conn.close()
    return render("index", stats=stats)


@app.get("/register")
def register_page():
    return render("register", error=None, values={})


@app.post("/register")
@csrf_protected
def register():
    values = form_values(
        "full_name", "email", "phone", "gender", "date_of_birth", "city", "state"
    )
    password = request.forms.get("password", "")
    confirm = request.forms.get("confirm_password", "")
    values["email"] = values["email"].strip().lower()
    for key in ("full_name", "email", "city", "state"):
        values[key] = values[key].strip()

    if not all(values[key] for key in ("full_name", "email", "city", "state")):
        error = "Please fill in all required fields."
    elif not valid_email(values["email"]):
        error = "Please enter a valid email address."
    elif not valid_phone(values["phone"]):
        error = "Please enter a valid phone number."
    elif not valid_date(values["date_of_birth"]):
        error = "Please enter a valid date of birth."
    elif values["gender"] and values["gender"] not in GENDERS:
        error = "Please select a valid gender."
    elif password != confirm:
        error = "Passwords do not match."
    elif len(password) < 6:
        error = "Password must contain at least 6 characters."
    else:
        from auth import hash_password

        conn = get_connection()
        try:
            duplicate = conn.execute(
                "SELECT id FROM users WHERE LOWER(email)=?", (values["email"],)
            ).fetchone()
            if duplicate:
                error = "An account with this email already exists."
            else:
                conn.execute(
                    "INSERT INTO users (full_name,email,phone,password_hash,gender,"
                    "date_of_birth,city,state,role,created_at) VALUES (?,?,?,?,?,?,?,?,?,?)",
                    (
                        values["full_name"],
                        values["email"],
                        values["phone"],
                        hash_password(password),
                        values["gender"] or GENDERS[0],
                        values["date_of_birth"] or None,
                        values["city"],
                        values["state"],
                        "user",
                        datetime.now().isoformat(timespec="seconds"),
                    ),
                )
                conn.commit()
                error = None
        except sqlite3.IntegrityError:
            error = "An account with this email already exists."
        except Exception:
            logger.exception("Registration failed")
            error = "We could not create your account. Please try again."
        finally:
            conn.close()

    if error:
        return render("register", error=error, values=values)
    add_flash("Your account is ready. Welcome to LifeDrop!")
    redirect("/login?registered=1")


@app.get("/login")
def login_page():
    message = None
    if request.query.get("registered"):
        message = "Registration successful. Please log in."
    return render(
        "login",
        error=None,
        message=message,
        next_url=safe_next(request.query.get("next"), "/dashboard"),
        values={},
    )


@app.post("/login")
@csrf_protected
def login():
    email = form_value("email").lower()
    password = request.forms.get("password", "")
    next_url = safe_next(form_value("next"), "/dashboard")
    values = {"email": email}

    if not email or not password:
        return render("login", error="Enter your email and password.", message=None,
                      next_url=next_url, values=values)

    if login_is_locked(email):
        response.status = 429
        return render(
            "login",
            error="Too many sign-in attempts. Please wait a few minutes and try again.",
            message=None,
            next_url=next_url,
            values=values,
        )

    conn = get_connection()
    try:
        user_row = conn.execute("SELECT * FROM users WHERE LOWER(email)=?", (email,)).fetchone()
        user = dict(user_row) if user_row else None
        if user and user.get("role") not in ("admin", "user"):
            user["role"] = "user"
        if not user or not verify_password(password, user["password_hash"]):
            record_failed_login(email)
            return render("login", error="Invalid email or password.", message=None,
                          next_url=next_url, values=values)
        if needs_rehash(user["password_hash"]):
            from auth import hash_password

            new_hash = hash_password(password)
            conn.execute("UPDATE users SET password_hash=? WHERE id=?",
                         (new_hash, user["id"]))
            conn.commit()
            user["password_hash"] = new_hash
    finally:
        conn.close()

    clear_login_failures(email)
    establish_session(user)
    add_flash("Welcome back, %s!" % user["full_name"].split()[0])
    redirect(next_url)


@app.get("/logout")
def logout():
    destroy_session()
    redirect("/?logged_out=1")


@app.post("/logout")
@csrf_protected
def logout_post():
    destroy_session()
    redirect("/?logged_out=1")


@app.get("/dashboard")
@login_required
def dashboard():
    user = current_user()
    conn = get_connection()
    try:
        donor = conn.execute("SELECT * FROM donors WHERE user_id=?", (user["id"],)).fetchone()
        requests = conn.execute(
            "SELECT * FROM blood_requests WHERE user_id=? ORDER BY id DESC LIMIT 5",
            (user["id"],),
        ).fetchall()
        request_count = conn.execute(
            "SELECT COUNT(*) FROM blood_requests WHERE user_id=?", (user["id"],)
        ).fetchone()[0]
        pending_count = conn.execute(
            "SELECT COUNT(*) FROM blood_requests WHERE user_id=? AND status='Pending'",
            (user["id"],),
        ).fetchone()[0]
        donations = conn.execute(
            "SELECT d.*, b.name AS bank_name FROM donations d "
            "JOIN donors dn ON dn.id=d.donor_id "
            "JOIN blood_banks b ON b.id=d.blood_bank_id "
            "WHERE dn.user_id=? ORDER BY d.donation_date DESC LIMIT 5",
            (user["id"],),
        ).fetchall()
        donation_count = conn.execute(
            "SELECT COUNT(*) FROM donations d JOIN donors dn ON dn.id=d.donor_id "
            "WHERE dn.user_id=?",
            (user["id"],),
        ).fetchone()[0]
    finally:
        conn.close()
    return render(
        "dashboard",
        user=user,
        donor=donor,
        requests=requests,
        donations=donations,
        request_count=request_count,
        pending_count=pending_count,
        donation_count=donation_count,
    )


@app.get("/profile")
@login_required
def profile_page():
    user = current_user()
    values = {key: user.get(key) or "" for key in
              ("full_name", "phone", "gender", "date_of_birth", "city", "state")}
    values["email"] = user["email"]
    return render("profile", user=user, values=values, error=None)


@app.post("/profile")
@login_required
@csrf_protected
def profile_update():
    user = current_user()
    values = form_values(
        "full_name", "phone", "gender", "date_of_birth", "city", "state", "email"
    )
    if not all(values[key] for key in ("full_name", "city", "state")):
        error = "Name, city and state are required."
    elif not valid_phone(values["phone"]):
        error = "Please enter a valid phone number."
    elif not valid_date(values["date_of_birth"]):
        error = "Please enter a valid date of birth."
    elif values["gender"] and values["gender"] not in GENDERS:
        error = "Please select a valid gender."
    else:
        conn = get_connection()
        try:
            conn.execute(
                "UPDATE users SET full_name=?,phone=?,gender=?,date_of_birth=?,city=?,state=? "
                "WHERE id=?",
                (
                    values["full_name"], values["phone"], values["gender"] or GENDERS[0],
                    values["date_of_birth"] or None, values["city"], values["state"],
                    user["id"],
                ),
            )
            conn.commit()
            error = None
        except Exception:
            logger.exception("Profile update failed")
            error = "We could not save your profile. Please try again."
        finally:
            conn.close()

    if error:
        return render("profile", user=user, values=values, error=error)
    add_flash("Your profile has been updated.")
    redirect("/profile?updated=1")


@app.get("/donate")
@login_required
def donate_page():
    user = current_user()
    conn = get_connection()
    try:
        donor = conn.execute("SELECT * FROM donors WHERE user_id=?", (user["id"],)).fetchone()
    finally:
        conn.close()
    source = dict(donor) if donor else user
    values = {
        key: source.get(key) or ""
        for key in (
            "blood_group", "gender", "date_of_birth", "phone", "email",
            "city", "state", "address", "last_donation_date", "availability_status",
        )
    }
    if not values["availability_status"]:
        values["availability_status"] = "Available"
    return render("donor_register", user=user, error=None, values=values, donor=donor)


@app.post("/donate")
@login_required
@csrf_protected
def donate():
    user = current_user()
    fields = (
        "blood_group", "gender", "date_of_birth", "phone", "email",
        "city", "state", "address", "last_donation_date", "availability_status",
    )
    values = form_values(*fields)
    error = None
    if values["blood_group"] not in BLOOD_GROUPS:
        error = "Please select a valid blood group."
    elif values["availability_status"] not in AVAILABILITY_STATUSES:
        error = "Please select a valid availability status."
    elif not valid_phone(values["phone"]):
        error = "Please enter a valid phone number."
    elif not valid_date(values["date_of_birth"]) or not valid_date(values["last_donation_date"]):
        error = "Please enter valid dates."

    if error:
        return render("donor_register", user=user, error=error, values=values, donor=None)

    conn = get_connection()
    try:
        existing = conn.execute("SELECT id FROM donors WHERE user_id=?", (user["id"],)).fetchone()
        record = tuple(values[key] or None for key in fields)
        if existing:
            conn.execute(
                "UPDATE donors SET blood_group=?,gender=?,date_of_birth=?,phone=?,email=?,"
                "city=?,state=?,address=?,last_donation_date=?,availability_status=? "
                "WHERE user_id=?",
                (*record, user["id"]),
            )
        else:
            conn.execute(
                "INSERT INTO donors (user_id,blood_group,gender,date_of_birth,phone,email,"
                "city,state,address,last_donation_date,availability_status,created_at) "
                "VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
                (user["id"], *record, datetime.now().isoformat(timespec="seconds")),
            )
        conn.commit()
    except Exception:
        logger.exception("Donor profile save failed")
        return render("donor_register", user=user, error="We could not save your donor profile.",
                      values=values, donor=None)
    finally:
        conn.close()
    add_flash("Your donor profile has been saved.")
    redirect("/donor-profile?updated=1")


@app.get("/donor-profile")
@login_required
def donor_profile():
    user = current_user()
    conn = get_connection()
    try:
        donor = conn.execute("SELECT * FROM donors WHERE user_id=?", (user["id"],)).fetchone()
        donations = conn.execute(
            "SELECT d.*, b.name AS bank_name FROM donations d "
            "JOIN donors dn ON dn.id=d.donor_id "
            "JOIN blood_banks b ON b.id=d.blood_bank_id "
            "WHERE dn.user_id=? ORDER BY d.donation_date DESC LIMIT 5",
            (user["id"],),
        ).fetchall()
    finally:
        conn.close()
    return render("donor_profile", user=user, donor=donor, donations=donations)


@app.get("/find-blood")
def find_blood():
    return render("find_blood", donors=[], searched=False, filters={}, can_contact=False)


@app.get("/find-donors")
def find_donors():
    filters = {
        "blood_group": query_value("blood_group"),
        "city": query_value("city"),
        "state": query_value("state"),
    }
    sql = (
        "SELECT donors.*, users.full_name FROM donors "
        "LEFT JOIN users ON users.id=donors.user_id "
        "WHERE donors.availability_status='Available'"
    )
    params = []
    if filters["blood_group"] in BLOOD_GROUPS:
        sql += " AND donors.blood_group=?"
        params.append(filters["blood_group"])
    if filters["city"]:
        sql += " AND LOWER(donors.city)=LOWER(?)"
        params.append(filters["city"])
    if filters["state"]:
        sql += " AND LOWER(donors.state)=LOWER(?)"
        params.append(filters["state"])
    sql += " ORDER BY donors.city, users.full_name"

    conn = get_connection()
    try:
        donors = conn.execute(sql, params).fetchall()
    finally:
        conn.close()
    return render(
        "find_blood",
        donors=donors,
        searched=True,
        filters=filters,
        can_contact=bool(current_user()),
    )


@app.get("/blood-banks")
def blood_banks():
    filters = {
        "blood_group": query_value("blood_group"),
        "city": query_value("city"),
        "state": query_value("state"),
    }
    group = filters["blood_group"] if filters["blood_group"] in BLOOD_GROUPS else ""
    sql = """
        SELECT b.*,
               COALESCE(SUM(CASE WHEN i.blood_group=? THEN i.units ELSE 0 END),0) AS requested_group_units,
               COALESCE(SUM(i.units),0) AS total_units
        FROM blood_banks b LEFT JOIN blood_inventory i ON b.id=i.blood_bank_id
        WHERE 1=1
    """
    params = [group]
    if filters["city"]:
        sql += " AND LOWER(b.city)=LOWER(?)"
        params.append(filters["city"])
    if filters["state"]:
        sql += " AND LOWER(b.state)=LOWER(?)"
        params.append(filters["state"])
    sql += " GROUP BY b.id ORDER BY b.city,b.name"

    conn = get_connection()
    try:
        banks = conn.execute(sql, params).fetchall()
    finally:
        conn.close()
    return render(
        "blood_banks",
        banks=banks,
        searched=bool(filters["city"] or filters["state"] or group),
        selected_group=group,
        filters=filters,
    )


@app.get("/blood-availability")
def blood_availability():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT blood_group, SUM(units) AS units FROM blood_inventory GROUP BY blood_group"
        ).fetchall()
        last_updated = conn.execute(
            "SELECT MAX(last_updated) FROM blood_inventory"
        ).fetchone()[0]
    finally:
        conn.close()
    availability = {row["blood_group"]: row["units"] for row in rows}
    return render("blood_availability", availability=availability, last_updated=last_updated)


@app.get("/request-blood")
@login_required
def request_blood_page():
    user = current_user()
    return render("request_blood", user=user, error=None, values={})


@app.post("/request-blood")
@login_required
@csrf_protected
def request_blood():
    user = current_user()
    fields = (
        "patient_name", "blood_group", "hospital_name", "hospital_address",
        "city", "state", "contact_number", "required_date", "emergency_level",
        "additional_information",
    )
    values = form_values(*fields)
    units = as_int(form_value("units_required"), 0, 0, 10000)
    values["units_required"] = str(units)
    emergency = values["emergency_level"] or "Normal"

    if not values["patient_name"]:
        error = "Please enter the patient name."
    elif values["blood_group"] not in BLOOD_GROUPS:
        error = "Please select a valid blood group."
    elif units <= 0:
        error = "Please enter a valid number of units."
    elif emergency not in EMERGENCY_LEVELS:
        error = "Please select a valid emergency level."
    elif not valid_phone(values["contact_number"]):
        error = "Please enter a valid contact number."
    elif not valid_date(values["required_date"]):
        error = "Please enter a valid required date."
    else:
        values["emergency_level"] = emergency
        conn = get_connection()
        try:
            conn.execute(
                "INSERT INTO blood_requests (user_id,patient_name,blood_group,units_required,"
                "hospital_name,hospital_address,city,state,contact_number,required_date,"
                "emergency_level,additional_information,status,created_at) "
                "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                (
                    user["id"], values["patient_name"], values["blood_group"], units,
                    values["hospital_name"], values["hospital_address"], values["city"],
                    values["state"], values["contact_number"], values["required_date"] or None,
                    emergency, values["additional_information"], "Pending",
                    datetime.now().isoformat(timespec="seconds"),
                ),
            )
            conn.commit()
            error = None
        except Exception:
            logger.exception("Blood request submission failed")
            error = "We could not submit your request. Please try again."
        finally:
            conn.close()

    if error:
        return render("request_blood", user=user, error=error, values=values)
    add_flash("Your blood request has been submitted for review.")
    redirect("/my-requests?created=1")


@app.get("/my-requests")
@login_required
def my_requests():
    user = current_user()
    conn = get_connection()
    try:
        requests = conn.execute(
            "SELECT * FROM blood_requests WHERE user_id=? ORDER BY id DESC", (user["id"],)
        ).fetchall()
    finally:
        conn.close()
    return render("my_requests", user=user, requests=requests)


@app.get("/donation-history")
@login_required
def donation_history():
    user = current_user()
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT d.*, b.name AS bank_name FROM donations d "
            "JOIN donors dn ON dn.id=d.donor_id "
            "JOIN blood_banks b ON b.id=d.blood_bank_id "
            "WHERE dn.user_id=? ORDER BY d.donation_date DESC",
            (user["id"],),
        ).fetchall()
    finally:
        conn.close()
    return render("donation_history", user=user, donations=rows)


@app.get("/admin")
@admin_required
def admin():
    conn = get_connection()
    try:
        stats = {
            "users": conn.execute("SELECT COUNT(*) FROM users").fetchone()[0],
            "donors": conn.execute("SELECT COUNT(*) FROM donors").fetchone()[0],
            "banks": conn.execute("SELECT COUNT(*) FROM blood_banks").fetchone()[0],
            "requests": conn.execute("SELECT COUNT(*) FROM blood_requests").fetchone()[0],
            "pending": conn.execute(
                "SELECT COUNT(*) FROM blood_requests WHERE status='Pending'"
            ).fetchone()[0],
            "donations": conn.execute(
                "SELECT COUNT(*) FROM donations WHERE status='Completed'"
            ).fetchone()[0],
            "units": conn.execute(
                "SELECT COALESCE(SUM(units),0) FROM blood_inventory"
            ).fetchone()[0],
            "groups": conn.execute(
                "SELECT COUNT(DISTINCT blood_group) FROM blood_inventory WHERE units>0"
            ).fetchone()[0],
        }
        requests = conn.execute(
            "SELECT r.*, u.full_name AS requester FROM blood_requests r "
            "LEFT JOIN users u ON u.id=r.user_id ORDER BY r.id DESC LIMIT 20"
        ).fetchall()
        recent_users = conn.execute(
            "SELECT id,full_name,email,city,state,role,created_at FROM users "
            "ORDER BY id DESC LIMIT 5"
        ).fetchall()
        inventory_rows = conn.execute(
            "SELECT blood_group, SUM(units) AS units FROM blood_inventory GROUP BY blood_group"
        ).fetchall()
    finally:
        conn.close()
    inventory = {row["blood_group"]: row["units"] for row in inventory_rows}
    return render(
        "admin",
        stats=stats,
        requests=requests,
        recent_users=recent_users,
        inventory=inventory,
    )


@app.get("/admin/donors")
@admin_required
def admin_donors():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT d.*, u.full_name FROM donors d LEFT JOIN users u ON u.id=d.user_id "
            "ORDER BY d.id DESC"
        ).fetchall()
    finally:
        conn.close()
    return render("admin_donors", donors=rows)


@app.get("/admin/blood-banks")
@admin_required
def admin_banks():
    conn = get_connection()
    try:
        rows = conn.execute("SELECT * FROM blood_banks ORDER BY id DESC").fetchall()
    finally:
        conn.close()
    return render("admin_banks", banks=rows)


@app.get("/admin/inventory")
@admin_required
def admin_inventory():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT i.*, b.name AS bank_name FROM blood_inventory i "
            "JOIN blood_banks b ON b.id=i.blood_bank_id ORDER BY b.name,i.blood_group"
        ).fetchall()
        banks = conn.execute("SELECT * FROM blood_banks ORDER BY name").fetchall()
    finally:
        conn.close()
    return render("admin_inventory", inventory=rows, banks=banks)


@app.post("/admin/inventory/update")
@admin_required
@csrf_protected
def admin_inventory_update():
    bank_id = as_int(form_value("blood_bank_id"), 0)
    group = form_value("blood_group")
    units = as_int(form_value("units"), -1, 0, 1000000)
    conn = get_connection()
    try:
        bank = conn.execute("SELECT id FROM blood_banks WHERE id=?", (bank_id,)).fetchone()
        if not bank or group not in BLOOD_GROUPS or units < 0:
            add_flash("Please provide a valid bank, blood group and unit count.", "error")
        else:
            conn.execute(
                "INSERT INTO blood_inventory(blood_bank_id,blood_group,units,last_updated) "
                "VALUES(?,?,?,?) ON CONFLICT(blood_bank_id,blood_group) "
                "DO UPDATE SET units=excluded.units,last_updated=excluded.last_updated",
                (bank_id, group, units, datetime.now().isoformat(timespec="seconds")),
            )
            conn.commit()
            add_flash("Inventory updated for %s." % group)
    finally:
        conn.close()
    redirect("/admin/inventory")


@app.get("/admin/requests")
@admin_required
def admin_requests():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT r.*, u.full_name AS requester FROM blood_requests r "
            "LEFT JOIN users u ON u.id=r.user_id ORDER BY r.id DESC"
        ).fetchall()
    finally:
        conn.close()
    return render("admin_requests", requests=rows)


@app.post("/admin/requests/status")
@admin_required
@csrf_protected
def admin_request_status():
    request_id = as_int(form_value("request_id"), 0)
    status = form_value("status")
    if request_id <= 0 or status not in REQUEST_STATUSES:
        add_flash("Invalid request update.", "error")
    else:
        conn = get_connection()
        try:
            result = conn.execute(
                "UPDATE blood_requests SET status=? WHERE id=?", (status, request_id)
            )
            conn.commit()
            add_flash("Request status updated." if result.rowcount else "Request not found.",
                      "success" if result.rowcount else "error")
        finally:
            conn.close()
    redirect("/admin/requests")


@app.get("/admin/users")
@admin_required
def admin_users():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT id,full_name,email,city,state,role,created_at FROM users ORDER BY id DESC"
        ).fetchall()
    finally:
        conn.close()
    return render("admin_users", users=rows)


@app.get("/admin/donations")
@admin_required
def admin_donations():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT d.*, b.name AS bank_name, u.full_name AS donor_name "
            "FROM donations d JOIN donors dn ON dn.id=d.donor_id "
            "JOIN blood_banks b ON b.id=d.blood_bank_id "
            "LEFT JOIN users u ON u.id=dn.user_id ORDER BY d.donation_date DESC"
        ).fetchall()
    finally:
        conn.close()
    return render("admin_donations", donations=rows)


@app.get("/about")
def about():
    return render("about")


@app.get("/contact")
def contact():
    return render("contact")


@app.get("/api/blood-availability")
def api_availability():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT blood_group, SUM(units) AS units FROM blood_inventory "
            "GROUP BY blood_group ORDER BY blood_group"
        ).fetchall()
    finally:
        conn.close()
    response.content_type = "application/json"
    response.headers["Cache-Control"] = "no-store"
    return json.dumps([dict(row) for row in rows])


@app.get("/api/donors")
def api_donors():
    group = query_value("blood_group")
    city = query_value("city")
    sql = (
        "SELECT donors.id, users.full_name, donors.blood_group, donors.city, donors.state, "
        "donors.availability_status FROM donors LEFT JOIN users ON users.id=donors.user_id "
        "WHERE donors.availability_status='Available'"
    )
    params = []
    if group in BLOOD_GROUPS:
        sql += " AND donors.blood_group=?"
        params.append(group)
    if city:
        sql += " AND LOWER(donors.city)=LOWER(?)"
        params.append(city)
    conn = get_connection()
    try:
        rows = conn.execute(sql, params).fetchall()
    finally:
        conn.close()
    response.content_type = "application/json"
    response.headers["Cache-Control"] = "no-store"
    return json.dumps([dict(row) for row in rows])


@app.get("/api/blood-banks")
def api_banks():
    conn = get_connection()
    try:
        rows = conn.execute(
            "SELECT id,name,city,state,phone,email FROM blood_banks ORDER BY name"
        ).fetchall()
    finally:
        conn.close()
    response.content_type = "application/json"
    response.headers["Cache-Control"] = "no-store"
    return json.dumps([dict(row) for row in rows])


@app.error(401)
def error_401(error):
    return error_page(401, "Sign in required", "Please sign in to continue.")


@app.error(403)
def error_403(error):
    message = error.body.decode() if isinstance(error.body, bytes) else str(error.body or "")
    return error_page(403, "Access denied",
                      message or "You do not have permission to access this page.")


@app.error(404)
def error_404(error):
    return error_page(404, "Page not found", "The page you are looking for does not exist.")


@app.error(500)
def error_500(error):
    logger.error("Unhandled server error: %s", getattr(error, "exception", error))
    return error_page(500, "Something went wrong",
                      "Please try again later. The issue has been logged.")


def initialize():
    create_tables()
    seed_sample_data()
    cleanup_sessions()


if __name__ == "__main__":
    initialize()
    host = os.environ.get("LIFEDROP_HOST", "localhost")
    port = int(os.environ.get("LIFEDROP_PORT", "8080"))
    debug = os.environ.get("LIFEDROP_DEBUG", "0").lower() in ("1", "true", "yes")
    print("LifeDrop running at http://%s:%s" % (host, port))
    app.run(host=host, port=port, debug=debug, reloader=debug)
