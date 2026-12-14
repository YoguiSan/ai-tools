#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd -P)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

if [[ -f "$ROOT_DIR/.env" ]]; then
  set -a
  # shellcheck source=../.env
  source "$ROOT_DIR/.env"
  set +a
fi

COMFY_DIR="${COMFY_DIR:-$HOME/comfy}"

usage() {
  cat <<EOF
Usage:
  $(basename "$0") [start|download-models|clear|help]

Environment:
  COMFY_DIR             ComfyUI data directory (current: $COMFY_DIR)
  NO_CACHE=1            Rebuild the image without cache
EOF
}

run_comfyui() {
  if ! models_present; then
    echo "Required models are missing; downloading them first."
    download_models || return 1
  fi

  mkdir -p "$COMFY_DIR"/{output,custom_nodes,user}
  mkdir -p "$COMFY_DIR"/models/{checkpoints,loras,vae,clip,text_encoders,diffusion_models,controlnet,upscale_models}

  podman rm -f comfyui 2>/dev/null || true

  local -a build_args=()
  if [[ -n "${NO_CACHE:-}" ]]; then
    build_args+=(--no-cache)
  fi
  podman build "${build_args[@]}" -t comfyui -f "$SCRIPT_DIR/Dockerfile" "$SCRIPT_DIR" || return 1

  podman run -d --name comfyui \
    --device nvidia.com/gpu=all --security-opt=label=disable \
    -p 8188:8188 \
    -v "$COMFY_DIR/models:/app/models" \
    -v "$COMFY_DIR/output:/app/output" \
    -v "$COMFY_DIR/custom_nodes:/app/custom_nodes" \
    -v "$COMFY_DIR/user:/app/user" \
    comfyui
}

models_present() {
  [[ -s "$COMFY_DIR/models/diffusion_models/z_image_turbo_bf16.safetensors" &&
    -s "$COMFY_DIR/models/text_encoders/qwen_3_4b.safetensors" &&
    -s "$COMFY_DIR/models/vae/ae.safetensors" ]]
}

clear_comfy() {
  : "${COMFY_DIR:?COMFY_DIR is not set}"

  if [[ "$COMFY_DIR" == "/" || "$COMFY_DIR" == "$HOME" ]]; then
    echo "Refusing to delete '$COMFY_DIR'." >&2
    return 1
  fi

  echo "This will permanently delete: $COMFY_DIR"
  echo "(models, outputs, custom nodes and user settings)"
  read -r -p "Type 'yes' to continue: " answer
  if [[ "$answer" != "yes" ]]; then
    echo "Aborted."
    return 1
  fi

  podman rm -f comfyui 2>/dev/null || true
  rm -rf -- "$COMFY_DIR"
}

download_models() {
  local base="https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files"

  mkdir -p "$COMFY_DIR"/models/{diffusion_models,text_encoders,vae}

  echo "Downloading Z Image Turbo bf16"
  wget -c -P "$COMFY_DIR/models/diffusion_models" "$base/diffusion_models/z_image_turbo_bf16.safetensors" || return 1

  echo
  echo "Downloading Qwen text encoder"
  wget -c -P "$COMFY_DIR/models/text_encoders" "$base/text_encoders/qwen_3_4b.safetensors" || return 1
  # Smaller alternative, easier on 16 GB of RAM:
  # wget -c -P "$COMFY_DIR/models/text_encoders" "$base/text_encoders/qwen_3_4b_fp8_mixed.safetensors"

  echo
  echo "Downloading VAE (ae)"
  wget -c -P "$COMFY_DIR/models/vae" "$base/vae/ae.safetensors" || return 1
}

action="${1:-help}"
case "$action" in
  start|comfyui|--comfyui)
    run_comfyui
    ;;
  download-models|--download-models)
    download_models
    ;;
  clear|--clear)
    clear_comfy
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
