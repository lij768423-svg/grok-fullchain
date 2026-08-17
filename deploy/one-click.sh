#!/usr/bin/env bash
# Install grok-register-panel + CPA + grok2api-egress plugin.
# Read ../AGENTS.md before running as an AI.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STACK="${GROK_STACK_DIR:-$HOME/grok-stack}"
PANEL_DIR="$STACK/grok-register-panel"
CPA_DIR="$STACK/cpa"
EGRESS_DIR="$STACK/grok2api-egress-enhancements"
PANEL_HOST="${PANEL_HOST:-127.0.0.1}"
PANEL_PORT="${PANEL_PORT:-8787}"
SKIP_CPA="${SKIP_CPA:-0}"
SKIP_PANEL="${SKIP_PANEL:-0}"
PLUGIN_VER="${EGRESS_PLUGIN_VERSION:-1.0.9}"
CPA_IMAGE="${CLI_PROXY_IMAGE:-eceasy/cli-proxy-api:latest}"

log() { printf '[fullchain] %s\n' "$*"; }
die() { printf '[fullchain] ERROR: %s\n' "$*" >&2; exit 1; }

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "missing command: $1"
}

rand_hex() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -hex 32
  else
    python3 -c 'import secrets; print(secrets.token_hex(32))'
  fi
}

arch_zip() {
  case "$(uname -m)" in
    x86_64|amd64) echo "linux_amd64" ;;
    aarch64|arm64) echo "linux_arm64" ;;
    *) die "unsupported arch $(uname -m); install plugin .so manually" ;;
  esac
}

log "install root: $STACK"
mkdir -p "$STACK"

if [[ "$(uname -s)" != "Linux" ]]; then
  log "warning: one-click is written for Linux. macOS can install the panel by hand (docs/04)."
fi

need_cmd git
need_cmd python3
need_cmd curl

if [[ "$SKIP_PANEL" != "1" ]]; then
  if [[ ! -d "$PANEL_DIR/.git" ]]; then
    git clone --depth 1 https://github.com/lij768423-svg/grok-register-panel.git "$PANEL_DIR"
  else
    log "panel exists, git pull --ff-only"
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
    python3 - "$PANEL_DIR/config.json" "$CPA_DIR/auths" <<'PY'
import json, sys
path, auth = sys.argv[1], sys.argv[2]
cfg = json.load(open(path, encoding="utf-8"))
cfg["cpa_auto_add"] = True
cfg["cpa_auth_dir"] = auth
cfg["grok2api_auth_dir"] = "grok2api_auth"
cfg["enable_nsfw"] = False
json.dump(cfg, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
open(path, "a", encoding="utf-8").write("\n")
PY
    log "wrote $PANEL_DIR/config.json (fill email + proxy yourself)"
  else
    log "keep existing $PANEL_DIR/config.json"
  fi

  if [[ ! -f "$PANEL_DIR/.env.monitor" ]]; then
    TOKEN="$(rand_hex)"
    cat > "$PANEL_DIR/.env.monitor" <<EOF
MONITOR_HOST=${PANEL_HOST}
MONITOR_PORT=${PANEL_PORT}
MONITOR_TOKEN=${TOKEN}
PANEL_INCLUDE_TAIL=0
CPA_AUTH_DIR=${CPA_DIR}/auths
EOF
    chmod 600 "$PANEL_DIR/.env.monitor"
    log "wrote $PANEL_DIR/.env.monitor (token not printed)"
  else
    log "keep existing $PANEL_DIR/.env.monitor"
  fi

  mkdir -p "$PANEL_DIR/cpa_auth" "$PANEL_DIR/grok2api_auth" "$PANEL_DIR/log"
fi

if [[ "$SKIP_CPA" != "1" ]]; then
  need_cmd docker
  docker compose version >/dev/null 2>&1 || die "docker compose plugin required"

  if [[ ! -d "$EGRESS_DIR/.git" ]]; then
    git clone --depth 1 https://github.com/lij768423-svg/grok2api-egress-enhancements.git "$EGRESS_DIR"
  else
    git -C "$EGRESS_DIR" pull --ff-only || log "egress pull skipped"
  fi

  mkdir -p "$CPA_DIR/plugins" "$CPA_DIR/plugin-data/egress-guard" "$CPA_DIR/auths" "$CPA_DIR/logs"
  cp "$ROOT/deploy/docker-compose.yml" "$CPA_DIR/docker-compose.yml"

  if [[ ! -f "$CPA_DIR/config.yaml" ]]; then
    SECRET="$(rand_hex)"
    APIKEY="$(rand_hex)"
    sed \
      -e "s/REPLACE_CPA_SECRET/${SECRET}/" \
      -e "s/REPLACE_CPA_API_KEY/${APIKEY}/" \
      "$ROOT/deploy/config.yaml.example" > "$CPA_DIR/config.yaml"
    chmod 600 "$CPA_DIR/config.yaml"
    log "wrote $CPA_DIR/config.yaml (secrets not printed)"
  else
    log "keep existing $CPA_DIR/config.yaml"
  fi

  ZIP_ARCH="$(arch_zip)"
  ZIP_NAME="grok2api-egress_${PLUGIN_VER}_${ZIP_ARCH}.zip"
  ZIP_URL="https://github.com/lij768423-svg/grok2api-egress-enhancements/releases/download/v${PLUGIN_VER}/${ZIP_NAME}"
  TMP="$(mktemp -d)"
  log "download plugin $ZIP_NAME"
  curl -fsSL -o "$TMP/plugin.zip" "$ZIP_URL"
  if command -v unzip >/dev/null 2>&1; then
    unzip -qo "$TMP/plugin.zip" -d "$TMP"
  else
    python3 - "$TMP/plugin.zip" "$TMP" <<'PY'
import sys, zipfile
zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])
PY
  fi
  SO="$(find "$TMP" -name 'grok2api-egress.so' | head -n1)"
  [[ -n "$SO" ]] || die "zip has no grok2api-egress.so"
  cp "$SO" "$CPA_DIR/plugins/grok2api-egress.so"
  rm -rf "$TMP"

  if [[ -n "${CLI_PROXY_IMAGE:-}" ]]; then
    export CLI_PROXY_IMAGE="$CPA_IMAGE"
  fi
  (
    cd "$CPA_DIR"
    export CLI_PROXY_CONFIG_PATH="$CPA_DIR/config.yaml"
    export CLI_PROXY_AUTH_PATH="$CPA_DIR/auths"
    export CLI_PROXY_LOG_PATH="$CPA_DIR/logs"
    export CLI_PROXY_PLUGIN_PATH="$CPA_DIR/plugins"
    export CLI_PROXY_PLUGIN_DATA="$CPA_DIR/plugin-data"
    docker compose up -d
  )
fi

if [[ "$SKIP_PANEL" != "1" ]]; then
  # Align panel cpa_auth_dir to CPA auths when both exist
  if [[ -d "$CPA_DIR/auths" && -f "$PANEL_DIR/config.json" ]]; then
    python3 - "$PANEL_DIR/config.json" "$CPA_DIR/auths" <<'PY'
import json, sys
path, auth = sys.argv[1], sys.argv[2]
cfg = json.load(open(path, encoding="utf-8"))
if cfg.get("cpa_auth_dir") in ("cpa_auth", "", None) or str(cfg.get("cpa_auth_dir","")).endswith("cpa_auth"):
    cfg["cpa_auth_dir"] = auth
    json.dump(cfg, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
    open(path, "a", encoding="utf-8").write("\n")
PY
  fi
fi

cat <<EOF

============================================================
Grok fullchain installed
============================================================
Stack:     $STACK
Panel:     http://${PANEL_HOST}:${PANEL_PORT}
  start:   set -a && source $PANEL_DIR/.env.monitor && set +a
           $PANEL_DIR/.venv/bin/python -u $PANEL_DIR/webui/monitor.py
  token:   $PANEL_DIR/.env.monitor   (do not paste into chat)
CPA:       http://127.0.0.1:8317
  config:  $CPA_DIR/config.yaml
  auths:   $CPA_DIR/auths
  plugin:  $CPA_DIR/plugins/grok2api-egress.so

YOU still need to:
  1) put residential proxies in the panel proxy pool
  2) configure an email provider
  3) enable grok2api-egress in CPA and add egress nodes
  4) run docs/08-verify.md

Docs: https://github.com/lij768423-svg/grok-fullchain
EOF
