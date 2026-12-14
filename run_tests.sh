#!/usr/bin/env bash
# Menjalankan semua test GUT untuk Petak Nekat.
set -euo pipefail
cd "$(dirname "$0")"

GODOT_BIN="${GODOT:-}"
if [ -z "$GODOT_BIN" ] && [ -x /home/calson/Godot/Godot_v4.8-stable_linux.x86_64 ]; then
  GODOT_BIN="/home/calson/Godot/Godot_v4.8-stable_linux.x86_64"
fi
if [ -z "$GODOT_BIN" ]; then
  for cand in godot4 godot Godot; do
    if command -v "$cand" >/dev/null 2>&1; then
      GODOT_BIN="$(command -v "$cand")"
      break
    fi
  done
fi

if [ -z "$GODOT_BIN" ]; then
  echo "Godot tidak ditemukan. Pasang dulu, lalu jalankan lagi:"
  echo "  ./run_tests.sh"
  exit 1
fi

echo "Mengimpor proyek (sekali saja)..."
"$GODOT_BIN" --headless --path . --import >/dev/null

echo "Menjalankan test GUT..."
"$GODOT_BIN" --headless --path . -s res://addons/gut/gut_cmdln.gd -- -gdir=res://test -gexit