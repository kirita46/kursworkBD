import base64
import hashlib
import hmac
import json
import os
import time
from fastapi import Header, HTTPException

SECRET = os.getenv("APP_SECRET", "change-me")
TOKEN_TTL = 60 * 60 * 12

def _b64(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).decode().rstrip("=")

def _ub64(data: str) -> bytes:
    pad = '=' * (-len(data) % 4)
    return base64.urlsafe_b64decode(data + pad)

def make_token(payload: dict) -> str:
    body = payload.copy()
    body["exp"] = int(time.time()) + TOKEN_TTL
    raw = _b64(json.dumps(body, separators=(",", ":")).encode())
    sig = hmac.new(SECRET.encode(), raw.encode(), hashlib.sha256).digest()
    return f"{raw}.{_b64(sig)}"

def read_token(token: str) -> dict:
    try:
        raw, sig = token.split(".", 1)
        expected = hmac.new(SECRET.encode(), raw.encode(), hashlib.sha256).digest()
        if not hmac.compare_digest(_b64(expected), sig):
            raise ValueError("bad sig")
        payload = json.loads(_ub64(raw))
        if payload.get("exp", 0) < int(time.time()):
            raise ValueError("expired")
        return payload
    except Exception:
        raise HTTPException(status_code=401, detail="Invalid or expired token")

def current_user(authorization: str | None = Header(default=None)) -> dict:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="Missing token")
    return read_token(authorization.split(" ", 1)[1])

def require_roles(user: dict, roles: set[str]):
    if user.get("role") not in roles:
        raise HTTPException(status_code=403, detail="Insufficient permissions")
