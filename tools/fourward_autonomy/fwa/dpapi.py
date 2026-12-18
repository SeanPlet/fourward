"""Windows DPAPI (current user) storage for the optional long-lived Claude OAuth token.

The token file lives outside the repository (%LOCALAPPDATA%/FourwardAutonomy) and is only
decryptable by the same Windows user on the same machine. The token is never logged.
"""
from __future__ import annotations

import ctypes
import os
from ctypes import wintypes

ENTROPY = b"fourward-autonomy-v1"


class _BLOB(ctypes.Structure):
    _fields_ = [("cbData", wintypes.DWORD), ("pbData", ctypes.POINTER(ctypes.c_char))]


def _blob(data: bytes) -> _BLOB:
    buf = ctypes.create_string_buffer(data, len(data))
    return _BLOB(len(data), ctypes.cast(buf, ctypes.POINTER(ctypes.c_char)))


def _crypt(fn_name: str, data: bytes) -> bytes:
    crypt32 = ctypes.WinDLL("crypt32", use_last_error=True)
    k32 = ctypes.WinDLL("kernel32")
    fn = getattr(crypt32, fn_name)
    inp, ent, out = _blob(data), _blob(ENTROPY), _BLOB()
    if fn_name == "CryptProtectData":
        ok = fn(ctypes.byref(inp), "fourward", ctypes.byref(ent), None, None, 0x1, ctypes.byref(out))
    else:
        ok = fn(ctypes.byref(inp), None, ctypes.byref(ent), None, None, 0x1, ctypes.byref(out))
    if not ok:
        raise OSError(ctypes.get_last_error(), f"{fn_name} failed")
    try:
        return ctypes.string_at(out.pbData, out.cbData)
    finally:
        k32.LocalFree(out.pbData)


def token_path() -> str:
    return os.path.join(os.environ.get("LOCALAPPDATA", os.path.expanduser("~")), "FourwardAutonomy", "oauth_token.dpapi")


def store_token(token: str) -> str:
    token = token.strip()
    if not token or len(token) < 20 or any(c.isspace() for c in token):
        raise ValueError("that does not look like a token")
    path = token_path()
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(_crypt("CryptProtectData", token.encode("utf-8")))
    return path


def load_token() -> str | None:
    path = token_path()
    if not os.path.exists(path):
        return None
    with open(path, "rb") as f:
        return _crypt("CryptUnprotectData", f.read()).decode("utf-8")


def remove_token() -> bool:
    path = token_path()
    if os.path.exists(path):
        os.remove(path)
        return True
    return False
