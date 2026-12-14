#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd -P)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

if [[ -f "$ROOT_DIR/.env" ]]; then
  set -a
  # shellcheck source=../.env
  source "$ROOT_DIR/.env"
  set +a
fi

INVOKEAI_DIR="${INVOKEAI_DIR:-$HOME/invokeai}"

usage() {
  cat <<EOF
Usage:
  $(basename "$0") [start|help]

Environment:
  INVOKEAI_DIR          InvokeAI data directory (current: $INVOKEAI_DIR)
EOF
}

run_invokeai() {
  mkdir -p "$INVOKEAI_DIR"

  podman rm -f invokeai 2>/dev/null || true

  podman build -t invokeai -f "$SCRIPT_DIR/Dockerfile" "$SCRIPT_DIR" || return 1

  podman run -d --name invokeai \
    --device nvidia.com/gpu=all --security-opt=label=disable \
    --userns=keep-id \
    -p 9091:9090 \
    -v "$INVOKEAI_DIR:/invokeai" \
    invokeai
}

action="${1:-help}"
case "$action" in
  start|invokeai|invokeui|--invokeai|--invokeui)
    run_invokeai
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    echo "Error: unknown action: $action" >&2
    usage >&2
    exit 2
    ;;
esac
