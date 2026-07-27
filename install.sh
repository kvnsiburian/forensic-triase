#!/usr/bin/env bash
set -Eeuo pipefail

trap 'echo >&2; echo "Instalasi gagal pada baris $LINENO. Periksa pesan di atas." >&2' ERR

show_usage() {
    echo "Pemakaian: ./install.sh [--no-launcher]"
    echo
    echo "  --no-launcher  Lewati pemasangan perintah global 'triase'."
}

INSTALL_LAUNCHER=true
case "${1:-}" in
    "")
        ;;
    --no-launcher)
        INSTALL_LAUNCHER=false
        ;;
    -h|--help)
        show_usage
        exit 0
        ;;
    *)
        show_usage >&2
        exit 2
        ;;
esac

SCRIPT_PATH="$(readlink -f -- "${BASH_SOURCE[0]}")"
PROJECT_DIR="$(dirname -- "$SCRIPT_PATH")"
VENV_DIR="$PROJECT_DIR/.venv"
PYTHON="$VENV_DIR/bin/python"
VOLATILITY="$VENV_DIR/bin/vol"
LAUNCHER_PATH="/usr/local/bin/triase"

cd "$PROJECT_DIR"

if ! command -v apt-get >/dev/null 2>&1; then
    echo "Installer ini memerlukan distro berbasis Debian/Kali dengan apt-get." >&2
    exit 1
fi

if [ "$EUID" -eq 0 ]; then
    SUDO=()
elif command -v sudo >/dev/null 2>&1; then
    SUDO=(sudo)
else
    echo "Perintah sudo tidak ditemukan. Pasang sudo atau jalankan sebagai root." >&2
    exit 1
fi

echo "[1/5] Memasang komponen sistem..."

"${SUDO[@]}" apt-get update
"${SUDO[@]}" apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    python3-tk

echo "[2/5] Menyiapkan virtual environment..."

python3 -m venv "$VENV_DIR"

echo "[3/5] Memasang dependensi Python..."

"$PYTHON" -m pip install --upgrade pip
"$PYTHON" -m pip install -r requirements.txt

echo "[4/5] Menyiapkan folder runtime dan memverifikasi instalasi..."

mkdir -p results cache symbols
chmod +x "$PROJECT_DIR/install.sh" "$PROJECT_DIR/run.sh"

"$PYTHON" -c \
    "import tkinter, openpyxl, volatility3; print('Semua dependensi berhasil dimuat')"

"$VOLATILITY" --help >/dev/null

TRIASE_EXPECTED_VOL="$VOLATILITY" "$PYTHON" -c \
    'import os; from pathlib import Path; from core.runner import DEFAULT_VOL_PATH; expected = Path(os.environ["TRIASE_EXPECTED_VOL"]); assert DEFAULT_VOL_PATH == expected, f"Runner memakai {DEFAULT_VOL_PATH}, seharusnya {expected}"; print(f"Runner memakai Volatility lokal: {DEFAULT_VOL_PATH}")'

echo "[5/5] Menyiapkan perintah triase..."

if [ "$INSTALL_LAUNCHER" = true ]; then
    if [ -e "$LAUNCHER_PATH" ] && [ ! -L "$LAUNCHER_PATH" ]; then
        echo "Tidak dapat memasang launcher: $LAUNCHER_PATH sudah ada dan bukan symlink." >&2
        exit 1
    fi
    "${SUDO[@]}" ln -sfn "$PROJECT_DIR/run.sh" "$LAUNCHER_PATH"
    echo "Launcher terpasang: $LAUNCHER_PATH -> $PROJECT_DIR/run.sh"
else
    echo "Pemasangan launcher dilewati (--no-launcher)."
fi

echo
echo "Instalasi berhasil."
if [ "$INSTALL_LAUNCHER" = true ]; then
    echo "Jalankan platform dari folder mana pun menggunakan: triase"
fi
echo "Alternatif dari folder proyek: ./run.sh"
