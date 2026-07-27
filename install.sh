#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "[1/4] Memasang komponen sistem..."

sudo apt-get update
sudo apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    python3-tk

echo "[2/4] Membuat virtual environment..."

python3 -m venv .venv

echo "[3/4] Memasang dependensi Python..."

"$PROJECT_DIR/.venv/bin/python" -m pip install --upgrade pip
"$PROJECT_DIR/.venv/bin/python" -m pip install -r requirements.txt

echo "[4/4] Memverifikasi instalasi..."

"$PROJECT_DIR/.venv/bin/python" -c \
    "import tkinter, openpyxl, volatility3; print('Semua dependensi berhasil dimuat')"

"$PROJECT_DIR/.venv/bin/vol" --help >/dev/null

mkdir -p results cache symbols

echo
echo "Instalasi berhasil."
echo "Jalankan platform menggunakan: ./run.sh"
