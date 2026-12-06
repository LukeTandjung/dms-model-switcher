set -euo pipefail

run_systemctl() {
  if (( EUID == 0 )); then
    systemctl "$@"
  else
    /run/wrappers/bin/sudo -n systemctl "$@"
  fi
}

api_ready() {
  local model="$1"
  curl -fsS --max-time 2 http://127.0.0.1:8080/v1/models 2>/dev/null | MODEL="$model" python3 -c '
import json
import os
import sys

try:
    payload = json.load(sys.stdin)
except (json.JSONDecodeError, ValueError):
    raise SystemExit(1)

models = payload.get("data", [])
if os.environ["MODEL"] == "swift":
    raise SystemExit(0 if any(model.get("id") == "swift-1.5" for model in models) else 1)
raise SystemExit(0 if any(model.get("id") == "qwen4-35b-a3b" and model.get("status", {}).get("value") == "loaded" for model in models) else 1)
'
}

status() {
  local qwen swift
  qwen="$(systemctl is-active basalt-qwen4.service 2>/dev/null || true)"
  swift="$(systemctl is-active ninfer.service 2>/dev/null || true)"

  if [[ "$qwen" == "active" && "$swift" == "active" ]]; then
    printf '%s\n' '{"state":"error","ready":false,"detail":"Both model services are active"}'
  elif [[ "$qwen" == "active" ]]; then
    if api_ready qwen4; then
      printf '%s\n' '{"state":"qwen4","ready":true,"detail":"Qwen4 · loaded"}'
    else
      printf '%s\n' '{"state":"qwen4","ready":false,"detail":"Qwen4 · loading"}'
    fi
  elif [[ "$swift" == "active" ]]; then
    if api_ready swift; then
      printf '%s\n' '{"state":"swift","ready":true,"detail":"Swift 1.5 · loaded"}'
    else
      printf '%s\n' '{"state":"swift","ready":false,"detail":"Swift 1.5 · loading"}'
    fi
  else
    printf '%s\n' '{"state":"off","ready":true,"detail":"Off · GPU and RAM released"}'
  fi
}

case "${1:-status}" in
  qwen4)
    run_systemctl stop ninfer.service
    run_systemctl start basalt-qwen4.service
    status
    ;;
  swift)
    run_systemctl stop basalt-qwen4.service
    run_systemctl start ninfer.service
    status
    ;;
  off)
    run_systemctl stop basalt-qwen4.service ninfer.service
    status
    ;;
  status)
    status
    ;;
  *)
    printf 'Usage: model-switch {qwen4|swift|off|status}\n' >&2
    exit 2
    ;;
esac
