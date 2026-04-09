#!/usr/bin/env bash
#
# build-bundle.sh — ensambla web/assets/doom.jsdos para js-dos v8
#
# Requisitos previos (ambos se resuelven con scripts/fetch-assets.sh o a mano):
#   - web/assets/doom1.wad   (Doom 1 shareware IWAD, del paquete Debian)
#   - vendor/DOOM.EXE        (DOS executable de Doom shareware 1.9)
#
# Salida:
#   - web/assets/doom.jsdos  (ZIP con .jsdos/dosbox.conf + DOOM.EXE + DOOM1.WAD)
#
# Correr desde cualquier lado:
#   ./scripts/build-bundle.sh
#
# El .jsdos resultante se carga desde web/index.html vía:
#   Dos(el, { url: "assets/doom.jsdos" })
#
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ASSETS_DIR="$PROJECT_ROOT/web/assets"
VENDOR_DIR="$PROJECT_ROOT/vendor"
BUILD_DIR="$PROJECT_ROOT/build/bundle"
OUT="$ASSETS_DIR/doom.jsdos"

DOOM_WAD_SRC="$ASSETS_DIR/doom1.wad"
DOOM_EXE_SRC="$VENDOR_DIR/DOOM.EXE"

echo "==> doom-congreso bundle build"
echo "    proyecto: $PROJECT_ROOT"
echo "    salida:   $OUT"

# -----------------------------------------------------------------------------
# Preconditions
# -----------------------------------------------------------------------------
if [[ ! -f "$DOOM_WAD_SRC" ]]; then
  echo "ERROR: falta $DOOM_WAD_SRC" >&2
  echo "       Correr: ./scripts/fetch-assets.sh" >&2
  exit 1
fi

if [[ ! -f "$DOOM_EXE_SRC" ]]; then
  echo "ERROR: falta $DOOM_EXE_SRC" >&2
  echo "" >&2
  echo "Necesitás un DOOM.EXE de DOS (shareware 1.9, id Software, 1993)." >&2
  echo "Ver web/assets/README.md para opciones legales de obtenerlo." >&2
  echo "" >&2
  echo "Una vez que lo tengas, dejálo en: $DOOM_EXE_SRC" >&2
  exit 1
fi

command -v zip >/dev/null || { echo "ERROR: 'zip' no instalado" >&2; exit 1; }

# -----------------------------------------------------------------------------
# Stage
# -----------------------------------------------------------------------------
echo "==> Limpiando staging y output previos"
rm -rf "$BUILD_DIR" "$OUT"
mkdir -p "$BUILD_DIR/.jsdos"
mkdir -p "$ASSETS_DIR"

echo "==> Copiando DOOM.EXE y DOOM1.WAD al staging"
cp "$DOOM_EXE_SRC" "$BUILD_DIR/DOOM.EXE"
# js-dos/DOSBox prefieren nombres 8.3 uppercase; el IWAD de Debian viene en
# lowercase. Lo renombramos al copiarlo.
cp "$DOOM_WAD_SRC" "$BUILD_DIR/DOOM1.WAD"

# Si en el futuro existe el PWAD custom, lo incluimos.
if [[ -f "$PROJECT_ROOT/mod/build/CONGRESO.WAD" ]]; then
  echo "==> Incluyendo CONGRESO.WAD (PWAD custom)"
  cp "$PROJECT_ROOT/mod/build/CONGRESO.WAD" "$BUILD_DIR/CONGRESO.WAD"
  AUTOEXEC_RUN='DOOM.EXE -file CONGRESO.WAD'
else
  AUTOEXEC_RUN='DOOM.EXE'
fi

# -----------------------------------------------------------------------------
# dosbox.conf
# -----------------------------------------------------------------------------
echo "==> Escribiendo .jsdos/dosbox.conf"
cat > "$BUILD_DIR/.jsdos/dosbox.conf" <<EOF
[sdl]
fullscreen=false
output=surface

[dosbox]
machine=svga_s3
memsize=16

[cpu]
core=auto
cputype=auto
cycles=max

[render]
aspect=true
frameskip=0

[mixer]
nosound=false
rate=44100
blocksize=1024
prebuffer=20

[sblaster]
sbtype=sb16
sbbase=220
irq=7
dma=1
hdma=5
sbmixer=true
oplmode=auto
oplrate=44100

[speaker]
pcspeaker=true
tandy=auto

[midi]
mpu401=intelligent
mididevice=default

[joystick]
joysticktype=none
timed=true

[serial]
serial1=dummy
serial2=dummy
serial3=disabled
serial4=disabled

[dos]
xms=true
ems=true
umb=true
keyboardlayout=auto

[autoexec]
@echo off
mount c .
c:
${AUTOEXEC_RUN}
exit
EOF

# -----------------------------------------------------------------------------
# Zip
# -----------------------------------------------------------------------------
echo "==> Empaquetando ZIP (.jsdos/ debe quedar en la raíz del archivo)"
(
  cd "$BUILD_DIR"
  zip -rq "$OUT" . -x ".DS_Store" "__MACOSX/*"
)

SIZE="$(du -h "$OUT" | cut -f1)"
echo ""
echo "==> Listo: $OUT  ($SIZE)"
echo ""
echo "Contenido:"
unzip -l "$OUT"
echo ""
echo "Listo ✓"
