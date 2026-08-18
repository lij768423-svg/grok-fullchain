#!/usr/bin/env bash
# Install grok-register-panel and clone Grok2API + Quality Guard sources.
# Does NOT docker-compose up a live Grok2API (never touch an existing stack).
# After register produces xai-*.json, run import_to_grok2api.py
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STACK="${GROK_STACK_DIR:-$HOME/grok-stack}"
PANEL_DIR="$STACK/grok-register-panel"
G2A_DIR="$STACK/grok2api"
EGRESS_DIR="$STACK/grok2api-egress-enhancements"
PANEL_HOST="${PANEL_HOST:-127.0.0.1}"
PANEL_PORT="${PANEL_PORT:-8787}"
SKIP_PANEL="${SKIP_PANEL:-0}"
SKIP_G2A_CLONE="${SKIP_G2A_CLONE:-0}"

log() { printf '[fullchain] %s\n' "$*"; }
die() { printf '[fullchain] ERROR: %s\n' "$*" >&2; exit 1; }
need_cmd() { command -v "$1" >/dev/null 2>&1 || die "missing command: $1"; }

rand_hex() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -hex 32
  else
    python3 -c 'import secrets; print(secrets.token_hex(32))'
  fi
}

log "install root: $STACK"
mkdir -p "$STACK"
need_cmd git
need_cmd python3

if [[ "$SKIP_PANEL" != "1" ]]; then
  if [[ ! -d "$PANEL_DIR/.git" ]]; then
    git clone --depth 1 https://github.com/lij768423-svg/grok-register-panel.git "$PANEL_DIR"
  else
    git -C "$PANEL_DIR" pull --ff-only || log "panel pull skipped"
  fi
  if [[ ! -x "$PANEL_DIR/.venv/bin/python" ]]; then
    python3 -m venv "$PANEL_DIR/.venv"
  fi
  "$PANEL_DIR/.venv/bin/python" -m pip install -U pip
  "$PANEL_DIR/.venv/bin/python" -m pip install -r "$PANEL_DIR/requirements.txt"
  "$PANEL_DIR/.venv/bin/python" -m camoufox fetch || log "camoufox fetch failed; install OS libs and retry"

  if [[ ! -f "$PANEL_DIR/config.json" ]]; then
    cp "$PANEL_DIR/config.example.json" "$PANEL_DIR/config.json"
    chmod 600 "$PANEL_DIR/config.json"
    python3 - "$PANEL_DIR/config.json" <<'PY'
import json, sys
path = sys.argv[1]
cfg = json.load(open(path, encoding="utf-8"))
cfg["cpa_auto_add"] = True
cfg["cpa_auth_dir"] = "cpa_auth"
cfg["grok2api_auth_dir"] = "grok2api_auth"
cfg["enable_nsfw"] = False
json.dump(cfg, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
open(path, "a", encoding="utf-8").write("\n")
PY
    log "wrote $PANEL_DIR/config.json"
  fi

  if [[ ! -f "$PANEL_DIR/.env.monitor" ]]; then
    TOKEN="$(rand_hex)"
    cat > "$PANEL_DIR/.env.monitor" <<EOF
MONITOR_HOST=${PANEL_HOST}
MONITOR_PORT=${PANEL_PORT}
MONITOR_TOKEN=${TOKEN}
PANEL_INCLUDE_TAIL=0
EOF
    chmod 600 "$PANEL_DIR/.env.monitor"
    log "wrote $PANEL_DIR/.env.monitor (token not printed)"
  fi
  mkdir -p "$PANEL_DIR/cpa_auth" "$PANEL_DIR/grok2api_auth" "$PANEL_DIR/log"
fi

if [[ "$SKIP_G2A_CLONE" != "1" ]]; then
  if [[ ! -d "$G2A_DIR/.git" ]]; then
    git clone --depth 1 https://github.com/lij768423-svg/grok2api.git "$G2A_DIR"
  else
    log "grok2api dir exists, not pulling automatically"
  fi
  if [[ ! -d "$EGRESS_DIR/.git" ]]; then
    git clone --depth 1 https://github.com/lij768423-svg/grok2api-egress-enhancements.git "$EGRESS_DIR"
  else
    git -C "$EGRESS_DIR" pull --ff-only || true
  fi
fi

cp "$ROOT/deploy/import_to_grok2api.py" "$STACK/import_to_grok2api.py"
chmod +x "$STACK/import_to_grok2api.py"

cat <<EOF

============================================================
Grok fullchain (register -> convert -> Grok2API)
============================================================
Stack:   $STACK
Panel:   http://${PANEL_HOST}:${PANEL_PORT}
  start: deploy/start-panel.sh
  token: $PANEL_DIR/.env.monitor
Grok2API source: $G2A_DIR
Guard patches:   $EGRESS_DIR

NEXT (human + AI):
  0) User pastes ALL residential stickies into $STACK/residential.dump
     python3 $EGRESS_DIR/scripts/from_residential.py \\
       $STACK/residential.dump --out-dir $STACK/egress-gen
     Bring up Mihomo from egress-gen/mihomo.yaml (one listener per session).
  1) New-dir Grok2API + quality-guard profile. One Grok2API node per use listener.
     Do not compose-up over an existing production stack. Do not install CPA.
  2) Email optional. Then register and:
       python3 $STACK/import_to_grok2api.py \\
         --auth-dir $PANEL_DIR/cpa_auth \\
         --also-dir $PANEL_DIR/grok2api_auth \\
         --url http://127.0.0.1:8000 \\
         --password-file /path/to/admin-password.txt \\
         --assign-nodes ALL_USE_SIDE_NODE_IDS

https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md
Docs: https://github.com/lij768423-svg/grok-fullchain
EOF
