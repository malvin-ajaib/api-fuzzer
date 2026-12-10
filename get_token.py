#!/usr/bin/env python3
"""Log in to the Ajaib gateway and keep a fresh access token for CATS.

Same flow as qa-test-automation (tests/api/collections/auth/auth.ts):
  1. POST /api/v8/login/                 {email, password, platform} -> pin_token
  2. POST /api/v4/users/me/pin/validate  {pin_code} (jwt pin_token)  -> access_token, refresh_token
  3. GET  /api/v3/users/me/              (jwt access_token)          -> id (sent as the user-id header)
When a cached refresh token exists it uses POST /api/v7/refresh/ first and only logs in again if that fails.

Reads from .env (or the environment):
  EMAIL, PASSWORD, PIN                     test-account credentials (required for login)
  AUTH_BASE_URL                            gateway, default https://sm-oid.ajaib.tech (Android)
  STOCK_DEVICE_SIGNATURE                   x-device-signature, default qa-test-automation;
                                           must match the value sent while fuzzing

Usage:
  python3 get_token.py          log in if needed, write STOCK_AUTH and STOCK_USER_ID to .env
  python3 get_token.py --print  print only "jwt <access_token>" (used by CATS --authRefreshScript)

Tokens are cached in tmp/auth_tokens.json (gitignored) and never printed except by --print.
"""
import base64
import json
import os
import sys
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.abspath(__file__))
ENV_FILE = os.path.join(ROOT, ".env")
CACHE_FILE = os.path.join(ROOT, "tmp", "auth_tokens.json")
# Refresh when the access token has less than this many seconds left. run.sh sets it to the CATS
# refresh interval + 2 min, so a token handed to CATS never expires before CATS asks again.
MIN_VALID_SECONDS = int(os.environ.get("AUTH_MIN_VALID_SECONDS", "420"))


def log(msg):
    print(f"[get_token] {msg}", file=sys.stderr)


def read_env_file():
    values = {}
    if os.path.exists(ENV_FILE):
        with open(ENV_FILE) as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith("#") and "=" in line:
                    k, v = line.split("=", 1)
                    values[k.strip()] = v.strip().strip('"').strip("'")
    return values


ENV = {**read_env_file(), **os.environ}


def cfg(key, default=None):
    value = ENV.get(key, default)
    # Empty values and .env.example placeholders like <test-account-email> count as unset.
    if value in ("", None) or (value.startswith("<") and value.endswith(">")):
        return default
    return value


BASE_URL = cfg("AUTH_BASE_URL", "https://sm-oid.ajaib.tech").rstrip("/")
DEVICE_SIGNATURE = cfg("STOCK_DEVICE_SIGNATURE", "qa-test-automation")


def android_headers(token=None):
    # Same values as DEFAULT_ANDROID_HEADERS in qa-test-automation (libs/api/headers.ts).
    headers = {
        "Accept": "application/json",
        "Accept-Language": "id",
        "Content-Type": "application/json",
        "User-Agent": cfg("STOCK_USER_AGENT", "Android-Automation"),
        "X-Android-Ver-Name": cfg("STOCK_ANDROID_VER_NAME", "2.76.0-STG (123)"),
        "X-Android-Ver-Id": cfg("STOCK_ANDROID_VER_ID", "C505732A-8D5F-4EEC-A5D5-F1FEAF483100"),
        "X-Android-Ver-Code": cfg("STOCK_ANDROID_VER_CODE", "5.1.0"),
        "x-device-name": "QA Automation",
        "X-Device-Signature": DEVICE_SIGNATURE,
        "X-Product": "STOCK-MF",
        "x-platform": "ANDROID",
    }
    if token:
        headers["Authorization"] = f"jwt {token}"
    return headers


def call(method, path, body=None, token=None):
    url = f"{BASE_URL}{path}"
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers=android_headers(token))
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            return res.status, json.loads(res.read() or b"{}")
    except urllib.error.HTTPError as e:
        raw = e.read()[:300].decode(errors="replace")
        return e.code, {"_error": raw}
    except urllib.error.URLError as e:
        raise SystemExit(f"[get_token] cannot reach {url}: {e.reason}")


def token_expiry(token):
    try:
        payload = token.split(".")[1]
        payload += "=" * (-len(payload) % 4)
        return int(json.loads(base64.urlsafe_b64decode(payload))["exp"])
    except Exception:
        return 0


def load_cache():
    try:
        with open(CACHE_FILE) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def save_cache(cache):
    os.makedirs(os.path.dirname(CACHE_FILE), exist_ok=True)
    fd = os.open(CACHE_FILE, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as f:
        json.dump(cache, f)


def fail(step, status, data):
    raw = data.get("_error") or ""
    if status == 403 and ("cloudflare" in raw.lower() or raw.lstrip().startswith("<")):
        raise SystemExit(
            f"[get_token] {step} blocked by Cloudflare (HTTP 403 HTML page from {BASE_URL}); "
            "this is the WAF, not your credentials. Run from a network the gateway allows (VPN/office) "
            "or ask for the IP to be allowlisted."
        )
    detail = raw or data.get("err_message") or data.get("message") or json.dumps(data)[:300]
    raise SystemExit(f"[get_token] {step} failed with HTTP {status}: {detail}")


def refresh(cache):
    status, data = call("POST", "/api/v7/refresh/", {}, token=cache["refresh"])
    if status == 200 and data.get("access_token") and data.get("refresh_token"):
        cache.update(access=data["access_token"], refresh=data["refresh_token"])
        log("refreshed the access token")
        return True
    log(f"refresh failed (HTTP {status}), logging in again")
    return False


def login(cache):
    email, password, pin = cfg("EMAIL"), cfg("PASSWORD"), cfg("PIN")
    missing = [k for k, v in (("EMAIL", email), ("PASSWORD", password), ("PIN", pin)) if not v]
    if missing:
        raise SystemExit(f"[get_token] set {', '.join(missing)} in .env first (see .env.example)")

    status, data = call("POST", "/api/v8/login/", {"email": email, "password": password, "platform": "Android"})
    if status != 200 or not data.get("pin_token"):
        fail("login", status, data)

    status, data = call("POST", "/api/v4/users/me/pin/validate", {"pin_code": pin}, token=data["pin_token"])
    result = data.get("result") or {}
    if status != 200 or not result.get("access_token"):
        fail("PIN validation", status, data)
    cache.update(access=result["access_token"], refresh=result.get("refresh_token", ""))
    log(f"logged in as {email}")


def ensure_user_id(cache):
    if cache.get("user_id"):
        return
    status, data = call("GET", "/api/v3/users/me/", token=cache["access"])
    if status != 200 or "id" not in data:
        fail("users/me", status, data)
    cache["user_id"] = str(data["id"])


def get_access_token():
    cache = load_cache()
    if cache.get("base_url") != BASE_URL or cache.get("device") != DEVICE_SIGNATURE:
        cache = {}  # tokens are tied to the gateway and device signature
    left = token_expiry(cache.get("access", "")) - time.time()
    if left < MIN_VALID_SECONDS:
        if not (cache.get("refresh") and refresh(cache)):
            login(cache)
    ensure_user_id(cache)
    cache.update(base_url=BASE_URL, device=DEVICE_SIGNATURE)
    save_cache(cache)
    return cache


def update_env_file(updates):
    lines = []
    if os.path.exists(ENV_FILE):
        with open(ENV_FILE) as f:
            lines = f.read().splitlines()
    seen = set()
    for i, line in enumerate(lines):
        key = line.split("=", 1)[0].strip()
        if key in updates and not line.lstrip().startswith("#"):
            lines[i] = f"{key}={updates[key]}"
            seen.add(key)
    lines += [f"{k}={v}" for k, v in updates.items() if k not in seen]
    fd = os.open(ENV_FILE, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as f:
        f.write("\n".join(lines) + "\n")
    os.chmod(ENV_FILE, 0o600)


def main():
    cache = get_access_token()
    if "--print" in sys.argv:
        print(f"jwt {cache['access']}")
        return
    update_env_file({"STOCK_AUTH": f"jwt {cache['access']}", "STOCK_USER_ID": cache["user_id"]})
    expires = time.strftime("%H:%M:%S", time.localtime(token_expiry(cache["access"])))
    log(f"updated .env: STOCK_AUTH (expires {expires}), STOCK_USER_ID={cache['user_id']}")


if __name__ == "__main__":
    main()
