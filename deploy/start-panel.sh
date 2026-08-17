#!/usr/bin/env bash
set -euo pipefail
STACK="${GROK_STACK_DIR:-$HOME/grok-stack}"
PANEL="$STACK/grok-register-panel"
[[ -f "$PANEL/.env.monitor" ]] || { echo "missing $PANEL/.env.monitor; run one-click.sh first" >&2; exit 1; }
set -a
# shellcheck disable=SC1091
source "$PANEL/.env.monitor"
set +a
exec "$PANEL/.venv/bin/python" -u "$PANEL/webui/monitor.py"
