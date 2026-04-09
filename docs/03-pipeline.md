# Pipeline técnico de modding

Cómo convertimos una idea + fotos + OSM en un `congreso.wad` jugable en el Pi.

## Overview

```
┌─────────────────┐   ┌──────────────────┐   ┌──────────────┐
│ OSM (XML)       │──▶│ Imagen de fondo  │──▶│ Ultimate     │
│ Wikimedia (PNG) │   │ + texturas .png  │   │ Doom Builder │
└─────────────────┘   └──────────────────┘   │ (mapa .wad)  │
                                              └──────┬───────┘
                                                     │
                                                     ▼
                                              ┌──────────────┐
                                              │ SLADE        │
                                              │ (empaqueta   │
                                              │  texturas +  │
                                              │  mapa)       │
                                              └──────┬───────┘
                                                     │
                                                     ▼
                                              ┌──────────────┐
                                              │ congreso.wad │
                                              └──────┬───────┘
                                                     │
                                              ┌──────▼───────┐
                                              │ doom.jsdos   │
                                              │ (bundle con  │
                                              │  IWAD + PWAD)│
                                              └──────┬───────┘
                                                     │
                                                     ▼
                                              ┌──────────────┐
                                              │ Pi / Caddy / │
                                              │ Cloudflare   │
                                              └──────────────┘
```

## Herramientas

### Ultimate Doom Builder — editor de mapas

- **Web**: <https://ultimatedoombuilder.github.io/>
- **Plataforma**: Windows nativo ❌ Mac
- **Alternativas para Mac**:
  1. **Parallels Desktop** (pago, pero ya lo tenés instalado si corrés Windows VMs)
  2. **[CrossOver](https://www.codeweavers.com/crossover)** (wrapper de Wine, pago) — reportes mixtos
  3. **[Eureka Doom Editor](http://eureka-editor.sourceforge.net/)** — alternativa cross-platform (menos features, buena UX)
  4. **[Slade Map Editor]** — SLADE 3 incluye editor de mapas básico, suficiente para mapas simples
- **Decisión del proyecto**: **arrancar con SLADE** (ya lo tenemos para empaquetar), si resulta limitante saltamos a Eureka o Parallels.

### SLADE — editor de recursos WAD

- **Web**: <https://slade.mancubus.net/>
- **Plataforma**: Windows, Linux, **macOS nativo ✅**
- **Qué hace**: abre/crea archivos `.wad`, importa texturas PNG, maneja paletas, sprites, sonidos, scripts, mapas.
- **Instalación Mac**: Homebrew `brew install --cask slade` o descarga directa del sitio.

### Imagen de fondo para calcar

Flujo para convertir OSM → imagen calcable:

1. Descargar export OSM del bounding box:
   ```bash
   curl "https://api.openstreetmap.org/api/0.6/map?bbox=-58.3960,-34.6125,-58.3890,-34.6075" \
        -o mod/references/congreso.osm
   ```

2. Convertir a PNG. Opciones:
   - **[JOSM](https://josm.openstreetmap.de/)** (editor OSM) → abrir → export imagen
   - **[Maperitive](http://maperitive.net/)** → render personalizable
   - **Script Python + `osmnx`** (más control, más setup)
   - Screenshot de <https://www.openstreetmap.org> en zoom 17-18 (más rápido, menos preciso)

3. En Ultimate Doom Builder / SLADE, importar como **image background** del mapa para calcar encima.

**Escala**: ajustar para que 1px del PNG ≈ X unidades Doom. Típicamente 32 unidades Doom ≈ 1 metro humano. Una cuadra de ~100m = 3200 unidades Doom. El formato vanilla Doom tiene límites de tamaño, pero ~16000x16000 es suficiente para nuestro alcance.

## Texturas: de foto a Doom

Doom vanilla usa **paleta fija de 256 colores** (PLAYPAL). Las texturas modernas tienen que convertirse.

1. **Descargar** foto de Wikimedia Commons (PNG/JPG, alta resolución)
2. **Recortar** en tiles cuadrados power-of-two: 64×64, 128×128, 256×256 (Doom prefiere estos)
3. **Reducir paleta**:
   - SLADE tiene "Convert to palette" built-in
   - O con ImageMagick: `convert input.png -remap doom_palette.png output.png`
4. **Importar a SLADE**: arrastrar al WAD, poner en el lump `TEXTURES` o entre markers `TX_START/TX_END` (formato ZDoom)
5. **Asignar nombre corto** (máx 8 caracteres): `MARMOL1`, `BANCA2`, `VITRAL3`, etc.

## Armado del WAD final

1. Abrir SLADE
2. Crear nuevo archivo `congreso.wad` (PWAD)
3. Importar texturas custom
4. Importar el mapa como lump `MAP01` (o `E1M1` si queremos reemplazar el primer nivel del shareware)
5. Guardar

## Integración con js-dos

js-dos v8 carga bundles `.jsdos` que son ZIPs con estructura específica:

```
doom.jsdos (zip)
├── .jsdos/
│   ├── dosbox.conf
│   └── layers.conf      (controles táctiles mobile)
├── DOOM/
│   ├── DOOM.EXE         (ejecutable original)
│   ├── DOOM1.WAD        (IWAD shareware)
│   └── CONGRESO.WAD     (nuestro PWAD)
└── DOOM.BAT             (autoexec)
```

**`DOOM.BAT`** (carga PWAD con `-file`):
```bat
cd DOOM
DOOM.EXE -file CONGRESO.WAD -warp 1 1
```

**`dosbox.conf`** (config mínima):
```ini
[autoexec]
mount c: .
c:
DOOM.BAT
```

Para **crear el .jsdos**: se puede hacer a mano con `zip`, o usar el [studio online de js-dos](https://dos.zone/studio/) que tiene UI.

## Testing loop

Durante desarrollo, el loop más rápido es:

1. Editar mapa en SLADE
2. Guardar `congreso.wad`
3. Correr localmente: `chocolate-doom -iwad doom1.wad -file congreso.wad -warp 1 1`
4. Ver cambios
5. Repetir

**Chocolate Doom en Mac**: `brew install chocolate-doom`. Es idéntico al motor que corre en js-dos, así que lo que ves local es lo que vas a ver en el browser.

**Solo cuando el mapa está "bueno"**: regenerar el `.jsdos`, deployar al Pi.

## Known issues / cosas a investigar

- [ ] **Escala OSM → Doom**: hay que calcular el ratio exacto para que caminar "se sienta bien"
- [ ] **Paleta de colores**: las fotos de mármol pierden mucho en la paleta Doom vanilla. Evaluar usar format ZDoom que permite paletas ampliadas.
- [ ] **Sky texture**: el cielo de Buenos Aires (gris/celeste) no viene por defecto. Hay que importar una custom.
- [ ] **Tamaño del mapa**: Doom vanilla tiene límites (visplane overflows). Si el mapa es muy grande con muchas líneas visibles, crashea. Chocolate Doom es más tolerante, pero igual hay un límite. Evaluar formato "Limit Removing" o ZDoom.
- [ ] **Mobile controls**: js-dos permite overlays táctiles configurables, hay que probarlos con Doom para que sea jugable desde el celu.
