#!/usr/bin/env python3
"""Convert register-panel auth files into grok2api grok_build accounts.

Reads:
  - cpa_auth/xai-<email>.json   (panel default)
  - grok2api_auth/g2a-<email>.json  (nested ~/.grok style)

Writes nothing to CPA. Imports via Grok2API admin API:

  POST /api/admin/v1/auth/login
  POST /api/admin/v1/accounts/import          (multipart grok_build JSON)
  PATCH /api/admin/v1/accounts/batch          (enabled=true)
  POST /api/admin/v1/egress-nodes/{id}/accounts   (optional)

Usage:

  export G2A_URL=http://127.0.0.1:8181
  export G2A_USER=admin
  export G2A_PASS_FILE=/path/to/admin-password.txt
  python3 deploy/import_to_grok2api.py \\
      --auth-dir ~/grok-stack/grok-register-panel/cpa_auth \\
      --also-dir ~/grok-stack/grok-register-panel/grok2api_auth \\
      --assign-nodes 48,50,52

Do not print tokens. Skip bfs=true records.
"""
from __future__ import annotations

import argparse
import base64
import datetime as dt
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

DEFAULT_CLIENT = "b1a00492-073a-47ea-816f-4c329264a828"
BATCH = 20


def jwt_payload(tok: str) -> dict:
    try:
        parts = tok.split(".")
        pad = "=" * ((4 - len(parts[1]) % 4) % 4)
        return json.loads(base64.urlsafe_b64decode(parts[1] + pad))
    except Exception:
        return {}


def login(base: str, user: str, password: str) -> str:
    body = json.dumps({"username": user, "password": password}).encode()
    req = urllib.request.Request(
        base.rstrip("/") + "/api/admin/v1/auth/login",
        data=body,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    payload = json.loads(urllib.request.urlopen(req, timeout=30).read())
    token = payload.get("data", {}).get("tokens", {}).get("accessToken")
    if not token:
        raise SystemExit("login failed: no accessToken")
    return token


def api(base: str, token: str, method: str, path: str, body=None, timeout=120):
    data = None if body is None else json.dumps(body).encode()
    headers = {"Authorization": "Bearer " + token, "Accept": "application/json"}
    if data is not None:
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(base.rstrip("/") + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, json.loads(resp.read().decode())
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", "replace")
        try:
            return exc.code, json.loads(raw)
        except Exception:
            return exc.code, {"raw": raw[:300]}


def unwrap_g2a_desktop(obj: dict) -> dict:
    if obj.get("access_token") or obj.get("refresh_token"):
        return obj
    if len(obj) == 1:
        inner = next(iter(obj.values()))
        if isinstance(inner, dict):
            return {
                "email": inner.get("email"),
                "access_token": inner.get("key") or inner.get("access_token") or "",
                "refresh_token": inner.get("refresh_token") or "",
                "id_token": inner.get("id_token") or "",
                "token_type": "Bearer",
                "sub": inner.get("user_id") or inner.get("principal_id") or "",
                "expires_at": inner.get("expires_at"),
                "client_id": inner.get("oidc_client_id"),
            }
    return obj


def to_grok_build(rec: dict) -> dict:
    rec = unwrap_g2a_desktop(rec)
    access = rec.get("access_token") or rec.get("key") or ""
    refresh = rec.get("refresh_token") or ""
    ap = jwt_payload(access)
    email = (rec.get("email") or "").strip().lower()
    exp = ap.get("exp")
    expires_at = rec.get("expires_at")
    if exp and not expires_at:
        expires_at = dt.datetime.fromtimestamp(int(exp), dt.timezone.utc).strftime(
            "%Y-%m-%dT%H:%M:%S.000000Z"
        )
    return {
        "provider": "grok_build",
        "name": email,
        "email": email,
        "access_token": access,
        "refresh_token": refresh,
        "token_type": rec.get("token_type") or "Bearer",
        "id_token": rec.get("id_token") or "",
        "client_id": rec.get("client_id") or ap.get("client_id") or ap.get("aud") or DEFAULT_CLIENT,
        "scope": ap.get("scope")
        or "openid profile email offline_access grok-cli:access api:access",
        "sub": ap.get("sub") or rec.get("sub") or "",
        "expires_at": expires_at,
        "enabled": True,
    }


def load_records(dirs: list[Path]) -> list[dict]:
    found = {}
    for folder in dirs:
        if not folder or not folder.is_dir():
            continue
        for path in list(folder.glob("xai-*.json")) + list(folder.glob("g2a-*.json")):
            try:
                raw = json.loads(path.read_text(encoding="utf-8"))
            except Exception:
                continue
            if not isinstance(raw, dict):
                continue
            if raw.get("bfs") is True:
                continue
            rec = unwrap_g2a_desktop(raw)
            email = (rec.get("email") or path.stem.split("-", 1)[-1]).strip().lower()
            if "@" not in email:
                continue
            if not rec.get("refresh_token") and not rec.get("access_token") and not rec.get("key"):
                continue
            rec["email"] = email
            prev = found.get(email)
            if prev is None or len(str(rec.get("refresh_token") or "")) >= len(
                str(prev.get("refresh_token") or "")
            ):
                found[email] = rec
    return list(found.values())


def list_existing(base: str, token: str) -> set[str]:
    emails = set()
    page = 1
    while page <= 400:
        code, data = api(
            base,
            token,
            "GET",
            "/api/admin/v1/accounts?provider=grok_build&page=%s&pageSize=100" % page,
        )
        payload = data.get("data") or data
        items = payload.get("items") or []
        if not items:
            break
        for item in items:
            em = (item.get("email") or item.get("name") or "").lower()
            if em:
                emails.add(em)
        if len(items) < 100:
            break
        page += 1
    return emails


def multipart_import(base: str, token: str, files: list) -> dict:
    boundary = "----FullchainG2AImport"
    chunks = []
    for name, content in files:
        chunks.append(("--%s\r\n" % boundary).encode())
        chunks.append(
            (
                'Content-Disposition: form-data; name="files"; filename="%s"\r\n'
                "Content-Type: application/json\r\n\r\n" % name
            ).encode()
        )
        chunks.append(content)
        chunks.append(b"\r\n")
    chunks.append(("--%s--\r\n" % boundary).encode())
    req = urllib.request.Request(
        base.rstrip("/") + "/api/admin/v1/accounts/import",
        data=b"".join(chunks),
        headers={
            "Authorization": "Bearer " + token,
            "Content-Type": "multipart/form-data; boundary=%s" % boundary,
            "Accept": "text/event-stream",
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=600) as resp:
            raw = resp.read().decode("utf-8", "replace")
            code = resp.status
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", "replace")
        code = exc.code
    complete = None
    for line in raw.splitlines():
        if line.startswith("data: "):
            try:
                obj = json.loads(line[6:])
            except Exception:
                continue
            if isinstance(obj, dict) and ("created" in obj or "updated" in obj):
                complete = obj
    return {"http": code, "complete": complete}


def find_account(base: str, token: str, email: str):
    q = urllib.parse.quote(email)
    code, data = api(
        base,
        token,
        "GET",
        "/api/admin/v1/accounts?provider=grok_build&search=%s&page=1&pageSize=20" % q,
    )
    payload = data.get("data") or data
    for item in payload.get("items") or []:
        name = (item.get("email") or item.get("name") or "").lower()
        if name == email:
            return item
    return None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--auth-dir", action="append", default=[], help="panel cpa_auth or similar")
    ap.add_argument("--also-dir", action="append", default=[], help="extra dir (grok2api_auth)")
    ap.add_argument("--url", default=os.environ.get("G2A_URL", "http://127.0.0.1:8181"))
    ap.add_argument("--user", default=os.environ.get("G2A_USER", "admin"))
    ap.add_argument("--password-file", default=os.environ.get("G2A_PASS_FILE", ""))
    ap.add_argument("--assign-nodes", default=os.environ.get("G2A_ASSIGN_NODES", ""))
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    dirs = [Path(p).expanduser() for p in (args.auth_dir + args.also_dir)]
    if not dirs:
        print("pass --auth-dir", file=sys.stderr)
        return 2
    records = load_records(dirs)
    print("candidates", len(records), flush=True)
    if args.dry_run:
        print("dry-run emails", len(records))
        return 0

    password = os.environ.get("G2A_PASS", "")
    if args.password_file:
        password = Path(args.password_file).read_text(encoding="utf-8").strip()
    if not password:
        print("set G2A_PASS or --password-file", file=sys.stderr)
        return 2

    token = login(args.url, args.user, password)
    existing = list_existing(args.url, token)
    todo = [r for r in records if r["email"] not in existing]
    print("already", len(records) - len(todo), "to_import", len(todo), flush=True)

    files = []
    emails = []
    for rec in todo:
        payload = to_grok_build(rec)
        if not payload["refresh_token"] and not payload["access_token"]:
            print("skip empty", rec["email"], flush=True)
            continue
        files.append(("xai-%s.json" % rec["email"], json.dumps(payload).encode()))
        emails.append(rec["email"])

    created = 0
    for i in range(0, len(files), BATCH):
        chunk = files[i : i + BATCH]
        print("import %s-%s/%s" % (i + 1, i + len(chunk), len(files)), flush=True)
        res = multipart_import(args.url, token, chunk)
        print("  http", res["http"], "complete", res.get("complete"), flush=True)
        if res.get("complete"):
            created += int(res["complete"].get("created") or 0)
        time.sleep(0.2)

    ids = []
    for email in emails:
        item = find_account(args.url, token, email)
        if item:
            ids.append(str(item.get("id")))
        else:
            print("MISSING", email, flush=True)

    if ids:
        api(
            args.url,
            token,
            "PATCH",
            "/api/admin/v1/accounts/batch",
            {"ids": ids, "enabled": True, "provider": "grok_build"},
        )
        print("enabled", len(ids), flush=True)

    nodes = [n.strip() for n in str(args.assign_nodes or "").split(",") if n.strip()]
    if nodes and ids:
        # least-fill: dump into listed nodes round-robin
        buckets = {n: [] for n in nodes}
        for i, aid in enumerate(ids):
            buckets[nodes[i % len(nodes)]].append(aid)
        for nid, chunk_ids in buckets.items():
            for i in range(0, len(chunk_ids), 40):
                chunk = chunk_ids[i : i + 40]
                code, data = api(
                    args.url,
                    token,
                    "POST",
                    "/api/admin/v1/egress-nodes/%s/accounts" % nid,
                    {"provider": "grok_build", "ids": chunk, "mode": "auto"},
                )
                payload = data.get("data") or data
                print("assign", nid, "http", code, "assigned", payload.get("assigned"), flush=True)

    print("DONE created_batches_sum", created, "resolved", len(ids), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
