#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_PATH="$(readlink -f -- "${BASH_SOURCE[0]}")"
PROJECT_DIR="$(dirname -- "$SCRIPT_PATH")"
PYTHON="$PROJECT_DIR/.venv/bin/python"

if [ ! -x "$PYTHON" ]; then
    echo "Platform belum dipasang."
    echo "Jalankan terlebih dahulu: $PROJECT_DIR/install.sh"
    exit 1
fi

if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
    echo "Lingkungan grafis tidak terdeteksi."
    echo "Jika memakai WSL, pastikan WSLg aktif lalu buka kembali terminal WSL."
    exit 1
fi

cd "$PROJECT_DIR"
exec "$PYTHON" main.py
