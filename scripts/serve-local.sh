#!/usr/bin/env bash
# serve-local.sh — serve web/ locally for testing doom-congreso.
#
# Uses python3's built-in http.server (zero-dep). Note that this server does
# NOT set Cross-Origin-Opener-Policy / Cross-Origin-Embedder-Policy headers,
# which js-dos v8 wants for SharedArrayBuffer (multi-threaded WASM). Doom
# still runs fine single-threaded without those headers for local dev. If
# you need full performance, use scripts/serve-local-coep.py instead.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WEB_DIR="$ROOT/web"
BUNDLE="$WEB_DIR/assets/doom.jsdos"
PORT="${PORT:-8081}"

if [ ! -d "$WEB_DIR" ]; then
  echo "error: $WEB_DIR does not exist" >&2
  exit 1
fi

echo "┌──────────────────────────────────────────────────────────┐"
echo "│  doom-congreso · servidor local                          │"
echo "├──────────────────────────────────────────────────────────┤"
printf "│  URL:     http://localhost:%-30s│\n" "$PORT"
printf "│  Sirve:   %-47s│\n" "$WEB_DIR"
echo "│  Parar:   Ctrl+C                                         │"
echo "└──────────────────────────────────────────────────────────┘"
echo

if [ ! -f "$BUNDLE" ]; then
  echo "⚠  advertencia: no encontré $BUNDLE"
  echo "   La página va a mostrar el mensaje de error en español."
  echo "   Corré ./scripts/build-bundle.sh para generar el bundle."
  echo
else
  SIZE=$(du -h "$BUNDLE" | cut -f1)
  echo "✓  bundle encontrado: $BUNDLE ($SIZE)"
  echo
fi

exec python3 -m http.server "$PORT" --directory "$WEB_DIR"
