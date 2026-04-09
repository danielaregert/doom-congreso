#!/usr/bin/env bash
#
# fetch-assets.sh — descarga assets que NO están en git
#
# Correr desde la raíz del proyecto:
#   ./scripts/fetch-assets.sh
#
# Descarga:
#   - doom1.wad (shareware, del paquete Debian non-free, legal)
#
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ASSETS_DIR="$PROJECT_ROOT/web/assets"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$ASSETS_DIR"

echo "==> Destino: $ASSETS_DIR"

# -----------------------------------------------------------------------------
# doom1.wad — Doom shareware IWAD
# -----------------------------------------------------------------------------
DOOM_WAD="$ASSETS_DIR/doom1.wad"
if [[ -f "$DOOM_WAD" ]]; then
  echo "==> doom1.wad ya existe, skip."
else
  echo "==> Descargando doom1.wad desde Debian (non-free)..."
  DEBIAN_URL="http://ftp.debian.org/debian/pool/non-free/d/doom-wad-shareware/doom-wad-shareware_1.9.fixed.orig.tar.gz"
  TARBALL="$TMP_DIR/doom-wad-shareware.tar.gz"

  curl -fsSL "$DEBIAN_URL" -o "$TARBALL"
  echo "==> Extrayendo..."
  tar -xzf "$TARBALL" -C "$TMP_DIR"

  # Buscar el .wad dentro del tarball extraído
  FOUND_WAD="$(find "$TMP_DIR" -iname 'doom1.wad' -type f | head -n1)"
  if [[ -z "$FOUND_WAD" ]]; then
    echo "ERROR: no se encontró doom1.wad en el tarball." >&2
    exit 1
  fi

  cp "$FOUND_WAD" "$DOOM_WAD"
  echo "==> doom1.wad listo: $(du -h "$DOOM_WAD" | cut -f1)"
fi

echo ""
echo "==> Assets descargados:"
ls -lh "$ASSETS_DIR"
echo ""
echo "Hecho ✓"
echo ""
echo "Próximo paso (M2): generar doom.jsdos y activar el <div id='dos'> en web/index.html"
