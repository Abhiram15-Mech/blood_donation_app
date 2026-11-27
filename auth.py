import functools
import hashlib
import hmac
import json
import logging
import os
import secrets
import threading
import time
from datetime import datetime, timedelta, timezone
from urllib.parse import quote

from bottle import abort, redirect, request, response

from database import get_connection

logger = logging.getLogger(__name__)

SESSION_COOKIE = "lifedrop_session"
CSRF_FIELD = "csrf_token"
HASH_PREFIX = "pbkdf2_sha256"
PBKDF2_ITERATIONS = 120000
SESSION_IDLE_MINUTES = int(os.environ.get("LIFEDROP_SESSION_IDLE_MINUTES", "120"))
SESSION_MAX_HOURS = int(os.environ.get("LIFEDROP_SESSION_MAX_HOURS", "12"))
MAX_FAILED_LOGINS = int(os.environ.get("LIFEDROP_MAX_FAILED_LOGINS", "8"))
LOGIN_LOCKOUT_SECONDS = int(os.environ.get("LIFEDROP_LOGIN_LOCKOUT_SECONDS", "900"))

_failed_logins = {}
_failed_logins_lock = threading.Lock()


def _now():
    return datetime.now(timezone.utc)


def _iso(moment=None):
    return (moment or _now()).isoformat(timespec="seconds")


def _parse(value):
    if not value:
        return None
    try:
        moment = datetime.fromisoformat(str(value))
    except (TypeError, ValueError):
        return None
    if moment.tzinfo is None:
        moment = moment.replace(tzinfo=timezone.utc)
    return moment


def hash_password(password):
    salt = secrets.token_hex(16)
    digest = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), salt.encode("utf-8"), PBKDF2_ITERATIONS
    ).hex()
    return "%s$%d$%s$%s" % (HASH_PREFIX, PBKDF2_ITERATIONS, salt, digest)


def verify_password(password, stored):
    if not stored or not isinstance(password, str):
        return False
    try:
        parts = stored.split("$")
        if len(parts) == 4 and parts[0] == HASH_PREFIX:
            iterations = int(parts[1])
            salt, expected = parts[2], parts[3]
            actual = hashlib.pbkdf2_hmac(
                "sha256", password.encode("utf-8"), salt.encode("utf-8"), iterations
            ).hex()
            return hmac.compare_digest(actual, expected)
        if len(parts) == 2:
            salt, expected = parts
            actual = hashlib.pbkdf2_hmac(
                "sha256", password.encode("utf-8"), salt.encode("utf-8"), PBKDF2_ITERATIONS
            ).hex()
            return hmac.compare_digest(actual, expected)
        return hmac.compare_digest(
            hashlib.sha256(password.encode("utf-8")).hexdigest(), stored
        )
    except (ValueError, TypeError):
        return False


def needs_rehash(stored):
    return not str(stored or "").startswith(HASH_PREFIX + "$")


def _cookie_secure():
    scheme = request.environ.get("wsgi.url_scheme", "http")
    return scheme == "https" or os.environ.get("LIFEDROP_COOKIE_SECURE") == "1"


def _set_session_cookie(session_id):
    response.set_cookie(
        SESSION_COOKIE,
        session_id,
        path="/",
        httponly=True,
        samesite="Lax",
        secure=_cookie_secure(),
        max_age=SESSION_MAX_HOURS * 3600,
    )


def get_session(create=True):
    if request.environ.get("lifedrop.session_checked"):
        session = request.environ.get("lifedrop.session")
        if session or not create:
            return session

    session_id = request.get_cookie(SESSION_COOKIE)
    session = None
    now = _now()

    if session_id:
        conn = get_connection()
        try:
            row = conn.execute("SELECT * FROM sessions WHERE id=?", (session_id,)).fetchone()
            if row:
                created, last_seen = _parse(row["created_at"]), _parse(row["last_seen"])
                expired = (
                    not created
                    or not last_seen
                    or now - last_seen > timedelta(minutes=SESSION_IDLE_MINUTES)
                    or now - created > timedelta(hours=SESSION_MAX_HOURS)
                )
                if expired:
                    conn.execute("DELETE FROM sessions WHERE id=?", (session_id,))
                    conn.commit()
                else:
                    conn.execute("UPDATE sessions SET last_seen=? WHERE id=?", (_iso(now), session_id))
                    conn.commit()
                    row = conn.execute("SELECT * FROM sessions WHERE id=?", (session_id,)).fetchone()
                    session = dict(row)
        finally:
            conn.close()

    if session is None and create:
        session_id = secrets.token_urlsafe(32)
        csrf = secrets.token_urlsafe(32)
        conn = get_connection()
        try:
            conn.execute(
                "INSERT INTO sessions(id,user_id,csrf_token,created_at,last_seen,flashes) "
                "VALUES(?,?,?,?,?,?)",
                (session_id, None, csrf, _iso(now), _iso(now), "[]"),
            )
            conn.commit()
        finally:
            conn.close()
        session = {
            "id": session_id,
            "user_id": None,
            "csrf_token": csrf,
            "flashes": "[]",
        }
        _set_session_cookie(session_id)

    request.environ["lifedrop.session_checked"] = True
    request.environ["lifedrop.session"] = session
    return session


def csrf_token():
    session = get_session(create=True)
    return session["csrf_token"] if session else ""


def valid_csrf(token):
    session = get_session(create=False)
    if not session or not token or not isinstance(token, str):
        return False
    return hmac.compare_digest(token, session["csrf_token"])


def csrf_protected(handler):
    @functools.wraps(handler)
    def wrapped(*args, **kwargs):
        token = (
            request.forms.get(CSRF_FIELD)
            or request.headers.get("X-CSRF-Token")
            or (request.json or {}).get(CSRF_FIELD)
        )
        if not valid_csrf(token):
            logger.warning("Rejected request with invalid CSRF token on %s", request.path)
            abort(403, "Your session expired. Please refresh the page and try again.")
        return handler(*args, **kwargs)

    return wrapped


def current_user():
    if "lifedrop.user" in request.environ:
        return request.environ["lifedrop.user"]
    session = get_session(create=False)
    if not session or not session["user_id"]:
        request.environ["lifedrop.user"] = None
        return None
    conn = get_connection()
    try:
        row = conn.execute("SELECT * FROM users WHERE id=?", (session["user_id"],)).fetchone()
    finally:
        conn.close()
    user = dict(row) if row else None
    if user is None:
        request.environ["lifedrop.session"] = None
    else:
        user.pop("password_hash", None)
    request.environ["lifedrop.user"] = user
    return user


def get_current_user():
    return current_user()


def current_user_id():
    user = current_user()
    return user["id"] if user else None


def _wants_json():
    if request.path.startswith("/api/"):
        return True
    accept = request.headers.get("Accept", "")
    return "application/json" in accept or "text/javascript" in accept


def safe_next(value, default="/dashboard"):
    if not value or not isinstance(value, str):
        return default
    if not value.startswith("/") or value.startswith("//") or "\\" in value:
        return default
    if value.startswith("/api/") or value.startswith("/static/"):
        return default
    return value


def _reject_unauthenticated():
    if _wants_json():
        abort(401, "Authentication required.")
    target = request.path
    if request.query_string:
        target += "?" + request.query_string
    redirect("/login?next=" + quote(target, safe=""))


def login_required(handler):
    @functools.wraps(handler)
    def wrapped(*args, **kwargs):
        if not current_user():
            return _reject_unauthenticated()
        response.headers["Cache-Control"] = "no-store, max-age=0"
        return handler(*args, **kwargs)

    return wrapped


def admin_required(handler):
    @functools.wraps(handler)
    @login_required
    def wrapped(*args, **kwargs):
        user = current_user()
        if not user or user.get("role") != "admin":
            abort(403, "You do not have permission to access this area.")
        return handler(*args, **kwargs)

    return wrapped


def establish_session(user):
    previous = get_session(create=False)
    session_id = secrets.token_urlsafe(32)
    csrf = secrets.token_urlsafe(32)
    conn = get_connection()
    try:
        if previous:
            conn.execute("DELETE FROM sessions WHERE id=?", (previous["id"],))
        conn.execute(
            "INSERT INTO sessions(id,user_id,csrf_token,created_at,last_seen,flashes) "
            "VALUES(?,?,?,?,?,?)",
            (session_id, user["id"], csrf, _iso(), _iso(), "[]"),
        )
        conn.commit()
    finally:
        conn.close()
    session = {
        "id": session_id,
        "user_id": user["id"],
        "csrf_token": csrf,
        "flashes": "[]",
    }
    public_user = dict(user)
    public_user.pop("password_hash", None)
    request.environ["lifedrop.session_checked"] = True
    request.environ["lifedrop.session"] = session
    request.environ["lifedrop.user"] = public_user
    _set_session_cookie(session_id)
    return session


def destroy_session():
    session = get_session(create=False)
    if session:
        conn = get_connection()
        try:
            conn.execute("DELETE FROM sessions WHERE id=?", (session["id"],))
            conn.commit()
        finally:
            conn.close()
    response.delete_cookie(SESSION_COOKIE, path="/")
    request.environ["lifedrop.session_checked"] = True
    request.environ["lifedrop.session"] = None
    request.environ["lifedrop.user"] = None


def add_flash(message, category="success"):
    session = get_session(create=True)
    if not session:
        return
    try:
        flashes = json.loads(session.get("flashes") or "[]")
    except (TypeError, ValueError):
        flashes = []
    flashes.append({"message": message, "category": category})
    conn = get_connection()
    try:
        conn.execute("UPDATE sessions SET flashes=? WHERE id=?",
                     (json.dumps(flashes), session["id"]))
        conn.commit()
    finally:
        conn.close()
    session["flashes"] = json.dumps(flashes)


def pop_flashes():
    session = get_session(create=False)
    if not session:
        return []
    try:
        flashes = json.loads(session.get("flashes") or "[]")
    except (TypeError, ValueError):
        flashes = []
    if flashes:
        conn = get_connection()
        try:
            conn.execute("UPDATE sessions SET flashes='[]' WHERE id=?", (session["id"],))
            conn.commit()
        finally:
            conn.close()
        session["flashes"] = "[]"
    return flashes


def _client_key(email):
    address = request.environ.get("REMOTE_ADDR") or request.headers.get("X-Forwarded-For") or "local"
    return (address.split(",")[0].strip(), (email or "").strip().lower())


def login_is_locked(email):
    key = _client_key(email)
    now = time.monotonic()
    with _failed_logins_lock:
        attempts = [stamp for stamp in _failed_logins.get(key, []) if now - stamp < LOGIN_LOCKOUT_SECONDS]
        _failed_logins[key] = attempts
        return len(attempts) >= MAX_FAILED_LOGINS


def record_failed_login(email):
    key = _client_key(email)
    now = time.monotonic()
    with _failed_logins_lock:
        attempts = [stamp for stamp in _failed_logins.get(key, []) if now - stamp < LOGIN_LOCKOUT_SECONDS]
        attempts.append(now)
        _failed_logins[key] = attempts
        return max(0, MAX_FAILED_LOGINS - len(attempts))


def clear_login_failures(email):
    _failed_logins.pop(_client_key(email), None)


def cleanup_sessions():
    cutoff = _iso(_now() - timedelta(hours=SESSION_MAX_HOURS))
    conn = get_connection()
    try:
        conn.execute("DELETE FROM sessions WHERE last_seen < ? OR created_at < ?", (cutoff, cutoff))
        conn.commit()
    finally:
        conn.close()


def login_user(user):
    return establish_session(user)


def logout_user():
    destroy_session()


def require_login():
    if not current_user():
        return _reject_unauthenticated()
    return current_user_id()
