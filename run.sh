#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd -P)"

if [[ -f "$SCRIPT_DIR/.env" ]]; then
  set -a
  # shellcheck source=./.env
  source "$SCRIPT_DIR/.env"
  set +a
fi

COMFY_DIR="${COMFY_DIR:-$HOME/comfy}"
INVOKEAI_DIR="${INVOKEAI_DIR:-$HOME/invokeai}"

usage() {
  cat <<EOF
Usage:
  $(basename "$0") [action]

Actions:
  comfyui               Builds and starts the container for ComfyUI
  invokeai              Builds and starts the container for InvokeAI
  download-models       Downloads required models for ComfyUI
  clear                 Deletes the ComfyUI directory (asks for confirmation)
  help                  Displays the help

Environment:
  COMFY_DIR             ComfyUI data directory   (current: $COMFY_DIR)
  INVOKEAI_DIR          InvokeAI data directory  (current: $INVOKEAI_DIR)
  NO_CACHE=1            Rebuild the ComfyUI image without cache (updates ComfyUI)

Examples:
  $(basename "$0") comfyui
  NO_CACHE=1 $(basename "$0") comfyui
  $(basename "$0") invokeai
EOF
}

if [[ $# -eq 0 ]]; then
  action="help"
else
  action="$1"
fi

case "$action" in
  run|-r|--run|start|--start)
    echo
    ;;
  comfyui|--comfyui)
    "$SCRIPT_DIR/ComfyUI/run.sh" start
    ;;
  invokeai|--invokeai|invokeui|--invokeui)
    "$SCRIPT_DIR/InvokeAI/run.sh" start
    ;;
  download-models|--download-models)
    "$SCRIPT_DIR/ComfyUI/run.sh" download-models
    ;;
  clear|--clear)
    "$SCRIPT_DIR/ComfyUI/run.sh" clear
    ;;
  help|-h|--help)
    usage
    exit 0
    ;;
  *)
    echo "Error: unknown action: $action" >&2
    usage >&2
    exit 2
    ;;
esac
