#!/bin/sh

set -e

choose_python() {
  for candidate in python3.10 python3.11 python3; do
    if command -v "$candidate" >/dev/null 2>&1; then
      printf '%s' "$candidate"
      return 0
    fi
  done
  return 1
}

requirements_for_python() {
  py_bin="$1"
  py_ver="$($py_bin -c 'import sys; print(f"{sys.version_info[0]}.{sys.version_info[1]}")')"
  case "$py_ver" in
    3.10)
      printf '%s' "requirements-mac.txt"
      ;;
    3.11|3.12|3.13)
      printf '%s' "requirements-py311.txt"
      ;;
    *)
      printf '%s' ""
      ;;
  esac
}

REQUIRED_MODEL_FILES="
assets/pretrained/D32k.pth
assets/pretrained/D40k.pth
assets/pretrained/D48k.pth
assets/pretrained/G32k.pth
assets/pretrained/G40k.pth
assets/pretrained/G48k.pth
assets/pretrained_v2/f0D40k.pth
assets/pretrained_v2/f0G40k.pth
assets/pretrained_v2/D40k.pth
assets/pretrained_v2/G40k.pth
assets/uvr5_weights/HP2_all_vocals.pth
assets/uvr5_weights/HP3_all_vocals.pth
assets/uvr5_weights/HP5_only_main_vocal.pth
assets/uvr5_weights/VR-DeEchoAggressive.pth
assets/uvr5_weights/VR-DeEchoDeReverb.pth
assets/uvr5_weights/VR-DeEchoNormal.pth
assets/uvr5_weights/onnx_dereverb_By_FoxJoy/vocals.onnx
assets/rmvpe/rmvpe.pt
assets/hubert/hubert_base.pt
"

models_ready() {
  for model_file in $REQUIRED_MODEL_FILES; do
    if [ ! -f "$model_file" ]; then
      return 1
    fi
  done
  return 0
}

case "$(uname)" in
  Darwin)
    export PYTORCH_ENABLE_MPS_FALLBACK=1
    export PYTORCH_MPS_HIGH_WATERMARK_RATIO=0.0
    ;;
  Linux)
    ;;
  *)
    echo "Unsupported operating system."
    exit 1
    ;;
esac

SYSTEM_PYTHON="$(choose_python || true)"
if [ -z "$SYSTEM_PYTHON" ]; then
  echo "Python 3.10+ is required. Install Python 3.10 or 3.11 and retry."
  exit 1
fi

if [ -d ".venv" ]; then
  echo "Activate venv..."
  . .venv/bin/activate
  PY_CMD="python"
else
  echo "Create venv with ${SYSTEM_PYTHON}..."
  "$SYSTEM_PYTHON" -m venv .venv
  . .venv/bin/activate
  PY_CMD="python"
fi

REQUIREMENTS_FILE="$(requirements_for_python "$PY_CMD")"
if [ -z "$REQUIREMENTS_FILE" ]; then
  ACTIVE_VER="$($PY_CMD -c 'import sys; print(f"{sys.version_info[0]}.{sys.version_info[1]}")')"
  echo "Unsupported Python version in active venv: ${ACTIVE_VER}. Use Python 3.10 or 3.11+."
  exit 1
fi

if [ ! -f "$REQUIREMENTS_FILE" ]; then
  echo "${REQUIREMENTS_FILE} not found."
  exit 1
fi

echo "Using ${REQUIREMENTS_FILE}."
if [ "$REQUIREMENTS_FILE" = "requirements-mac.txt" ]; then
  "$PY_CMD" -m pip install --upgrade "pip<24.1" "setuptools<81" wheel
else
  "$PY_CMD" -m pip install --upgrade pip setuptools wheel
fi
"$PY_CMD" -m pip install -r "$REQUIREMENTS_FILE"

if models_ready; then
  echo "Model assets already present. Skipping download."
else
  echo "Some model assets are missing. Starting download."
  if [ -f "tools/dlmodels.sh" ] && command -v aria2c >/dev/null 2>&1; then
    chmod +x tools/dlmodels.sh
    ./tools/dlmodels.sh
  else
    "$PY_CMD" tools/download_models.py
  fi
fi

"$PY_CMD" infer-web.py --pycmd "$PY_CMD"
