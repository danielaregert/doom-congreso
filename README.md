# doom-congreso

Un mod de **Doom** ambientado en las inmediaciones del **Palacio del Congreso de la Nación Argentina** (Buenos Aires), jugable en el navegador desde `pi.danielaregert.com.ar/juegos.html`.

## Qué es esto

Un escenario custom para el motor de Doom clásico, modelando las 3-4 cuadras alrededor del Congreso (Plaza del Congreso, Monumento a los Dos Congresos, Confitería del Molino, Av. Callao / Rivadavia / Entre Ríos / Yrigoyen) usando datos reales de OpenStreetMap y fotos libres de Wikimedia Commons como texturas.

**La premisa**: bajo el Monumento a los Dos Congresos se abrió un portal y entidades demoníacas están extrayendo los recursos naturales del país. En paralelo, en la misma plaza, se da la marcha semanal de los jubilados y un operativo de represión avanza desde las avenidas. El jugador tiene que cerrar el portal mientras navega tres capas simultáneas:

- **🔥 Demonios extractivistas** — enemigos clásicos que matás
- **✊ Jubilados marchando** — aliados invulnerables que protegés
- **🛡️ Represión policial** — ambiente hostil del que escapás (nunca un target)

El concepto completo, la estructura de tres capas y las líneas rojas de diseño están en [`docs/01-plan.md`](docs/01-plan.md).

Se sirve como sitio estático desde un Raspberry Pi 5 detrás de Cloudflare Tunnel. El juego corre 100% en el navegador del visitante (WebAssembly), el Pi solo sirve archivos.

## Estado

🟡 **En desarrollo** — Milestone 1: estructura del proyecto creada.

Ver [`docs/01-plan.md`](docs/01-plan.md) para el roadmap completo.

## Estructura

```
doom-congreso/
├── web/                  # Lo que se deploya al Pi (sitio estático)
│   ├── index.html        # Página del juego
│   ├── assets/           # doom.wasm, doom.js, WADs (gitignored grandes)
│   └── README.md         # Notas de deploy
├── mod/                  # Fuentes del mod custom (no se deploya)
│   ├── references/       # Fotos Wikimedia + exports OSM
│   ├── maps/             # .wad source de Ultimate Doom Builder
│   ├── textures/         # PNGs antes de convertir a paleta Doom
│   ├── sprites/          # Sprites de items/enemigos custom
│   └── sounds/           # Audio ambiental
├── docs/
│   ├── 01-plan.md        # Plan completo y milestones
│   ├── 02-references.md  # Fuentes legales (Wikimedia, OSM, Debian)
│   └── 03-pipeline.md    # Pipeline técnico de modding
└── scripts/
    ├── fetch-assets.sh   # Descarga doom1.wad shareware legal
    └── build-bundle.sh   # Arma web/assets/doom.jsdos (bundle js-dos v8)
```

## Reproducir el build del bundle

El `.jsdos` que sirve `web/index.html` se arma localmente y no se commitea.

```bash
./scripts/fetch-assets.sh     # 1. doom1.wad shareware (Debian non-free)
# 2. conseguir DOOM.EXE shareware 1.9 y dejarlo en vendor/DOOM.EXE
#    (ver web/assets/README.md para fuentes legales)
./scripts/build-bundle.sh     # 3. arma web/assets/doom.jsdos
```

El resultado es un ZIP con `.jsdos/dosbox.conf` + `DOOM.EXE` + `DOOM1.WAD` en
la raíz, jugable en cualquier navegador via js-dos v8.

## Decisiones de arquitectura

| Decisión | Elegido | Por qué |
|---|---|---|
| **Motor en browser** | js-dos v8 (WASM) | Estático puro, multi-usuario, sin backend |
| **IWAD base** | Doom 1 shareware (de Debian non-free) | Legal, estable, pequeño (~4MB) |
| **PWAD custom** | `congreso.wad` | Nuestro mod propio con el mapa |
| **Editor de mapas** | Ultimate Doom Builder | Estándar de la comunidad, gratis |
| **Editor de recursos** | SLADE | Nativo Mac, empaqueta WAD |
| **Base geométrica** | OpenStreetMap (ODbL) | Planta real a escala, libre |
| **Texturas** | Wikimedia Commons + propias | CC-BY / CC-BY-SA, 100% legal |
| **Hosting** | Raspberry Pi 5 + Caddy + Cloudflare Tunnel | Ya existe, stack conocido |
| **Deploy** | `git push` → pull manual en Pi | Ya existe |

**Rechazado**: DOCKER-DOOM (noVNC streaming — arquitectura incorrecta para multi-usuario estático).

## Licencias

- **Código del proyecto**: MIT
- **Motor Doom (js-dos / chocolate-doom)**: GPL-2.0
- **doom1.wad shareware**: distribución permitida (paquete Debian `doom-wad-shareware`)
- **Texturas Wikimedia Commons**: CC-BY / CC-BY-SA (atribución requerida, ver [`docs/02-references.md`](docs/02-references.md))
- **Datos OSM**: ODbL (atribución "© OpenStreetMap contributors")

## Cómo jugar localmente

Todavía no, vení en un rato. Ver estado en [`docs/01-plan.md`](docs/01-plan.md).
