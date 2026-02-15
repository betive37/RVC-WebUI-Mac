# Retrieval-based Voice Conversion WebUI (Mac Build)

This repository is prepared for running RVC WebUI on Apple Silicon Macs.
It includes a synced core engine and Mac-focused dependency setup.

## Environment

- macOS (Apple Silicon: M1/M2/M3)
- Python 3.10 (recommended) or Python 3.11+
- Homebrew (for `ffmpeg`)

## Quick start (auto setup)

Use the launcher script to auto-create/activate `.venv`, select the right requirements file, install deps, download models, and start WebUI.

```bash
chmod +x run.sh
./run.sh
```

`run.sh` behavior:

- Detects Python in this order: `python3.10`, `python3.11`, `python3`
- Uses `requirements-mac.txt` for Python 3.10
- Uses `requirements-py311.txt` for Python 3.11+
- Uses `python -m pip` to avoid pip/interpreter mismatch
- Skips model download when all required assets already exist
- Falls back to `python tools/download_models.py` when `aria2c` is unavailable

## 1) Create and activate a virtual environment

```bash
python3.10 -m venv .venv
source .venv/bin/activate
```

If Python 3.10 is not installed, install it first and then create the venv with that interpreter.

You can also create `.venv` with auto-detection via:

```bash
chmod +x venv.sh
./venv.sh
source .venv/bin/activate
```

## 2) Install system dependency

```bash
brew install ffmpeg
```

## 3) Install Python dependencies

`fairseq==0.12.2` has metadata issues with newer pip versions, and `librosa==0.9.1`
needs `pkg_resources`, so pin pip/setuptools first:

```bash
python -m pip install --upgrade "pip<24.1" "setuptools<81" wheel
python -m pip install -r requirements-mac.txt
```

If you are intentionally using Python 3.11+, use:

```bash
python -m pip install -r requirements-py311.txt
```

## 4) Download required model assets

You need these files/folders before inference/training:

- `assets/hubert/hubert_base.pt`
- `assets/pretrained/`
- `assets/uvr5_weights/`
- `assets/rmvpe/rmvpe.pt` (or equivalent configured path)

You can use:

```bash
python tools/download_models.py
```

## 5) Run WebUI

```bash
python infer-web.py --pycmd python --port 7860
```

Then open: `http://127.0.0.1:7860`

## Notes

- This build is cleaned for Mac usage and does not include Windows launcher workflows.
- The UI is configured to run with English text paths and labels.
- If your machine locale is not English, the app falls back to `en_US` where applicable.
