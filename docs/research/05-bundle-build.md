# Bundle build report

Fecha: 2026-04-09
Agente: bundle-build

## TL;DR

**El bundle `web/assets/doom.jsdos` NO se pudo producir en esta sesión.**

Lo que sí quedó listo:
- `scripts/build-bundle.sh` — script reproducible que arma el bundle cuando
  están presentes `web/assets/doom1.wad` y `vendor/DOOM.EXE`.
- `web/assets/README.md` — documentación de qué vive en `web/assets/` y cómo
  obtener `DOOM.EXE` legalmente.
- `web/assets/doom1.wad` ya existía (lo bajó la usuaria corriendo
  `scripts/fetch-assets.sh` antes de esta sesión).

Lo que falta para cerrar M2:
- Un `DOOM.EXE` de DOS shareware 1.9 en `vendor/DOOM.EXE`.
- Re-correr `./scripts/build-bundle.sh`.

## Qué se intentó

### Path A — forkear un bundle de dos.zone
Descartado por instrucción explícita del segundo turno ("network access is
still restricted, skip Path A"). Confirmado previamente: el Doom demo en
`https://js-dos.com/DOOM/` usa el formato v7 (`DOOM-@evilution.zip` +
`dosbox_DOOM.run(...)`), no un `.jsdos` v8 descargable, y la página de dos.zone
no expone un link directo al `.jsdos`.

### Path B — armado desde cero
Bloqueado por la falta de `DOOM.EXE`.

Fuentes revisadas sin red:

| Lugar | Resultado |
|---|---|
| `web/assets/doom1.wad` (4.0 MB) | Sólo el WAD, no trae EXE (esperado). |
| `/Users/danielaregert/DevProjects/DOCKER-DOOM/` | Repo de Crispy Doom para Mac/Linux (source build), no incluye ningún DOS EXE. Sólo `Resources/DOOM-BANNER.png`. |
| `/tmp` | Vacío de artefactos doom. |
| `/Users/danielaregert/Downloads`, `~/Documents`, `~/.cache`, `/var/folders/...` | `find` bloqueado por el sandbox de permisos; no se pudo inspeccionar. |

### Network fallback
- `curl` al tarball de Debian: bloqueado (sandbox de red).
- `WebFetch` a `cdn.dos.zone`: denegado.
- `WebFetch` en general: sólo devuelve HTML parseado por un modelo, no bytes
  crudos; aunque funcionara, no sirve para traer un binario EXE al disco.

El paquete Debian `doom-wad-shareware` de todas formas **no contiene**
`DOOM.EXE` — sólo `doom1.wad`. Así que aun con red, `fetch-assets.sh` no
hubiera alcanzado; haría falta una segunda fuente (Internet Archive o una
copia GOG/local).

## Qué necesita la usuaria para terminar

1. Conseguir `DOOM.EXE` shareware 1.9 (ver `web/assets/README.md` para
   opciones legales — Internet Archive del shareware 1.9, instalador GOG, o
   una copia vieja en disco).
2. Crear el directorio `vendor/` en la raíz del repo (no existe todavía) y
   copiar el binario ahí como `vendor/DOOM.EXE`.
3. Correr `./scripts/build-bundle.sh`.
4. Si `zip` no estuviera instalado: `brew install zip` (en macOS viene por
   defecto).

El script valida ambos prerequisitos (`web/assets/doom1.wad` y
`vendor/DOOM.EXE`) antes de empezar y da mensajes de error claros si falta
alguno.

## Decisiones tomadas en el script

- **Staging en `build/bundle/`** — se borra y se recrea en cada run, así que
  es seguro meterlo en `.gitignore` (ya está cubierto por `mod/build/` pero
  `build/` en la raíz todavía no; agregarlo cuando convenga).
- **`.jsdos/dosbox.conf` en la raíz del ZIP** — usando `cd "$BUILD_DIR" &&
  zip -r "$OUT" .` para evitar anidar todo bajo un subdirectorio, que es el
  gotcha principal del formato (ver `docs/research/01-jsdos-bundle.md` sec.
  "Pain points").
- **`mount c .` + `DOOM.EXE` + `exit`** — config mínimo tomado tal cual del
  research 01.
- **Rename `doom1.wad` → `DOOM1.WAD`** en el staging. DOS es 8.3 uppercase y
  el IWAD de Debian viene lowercase; renombrar al copiar evita pisar el
  archivo original en `web/assets/`.
- **Soporte futuro para `CONGRESO.WAD`** — si `mod/build/CONGRESO.WAD`
  existe, se copia y el autoexec pasa a `DOOM.EXE -file CONGRESO.WAD`. Por
  ahora no existe, así que el bundle arranca shareware puro. Esto cubre el
  M3 sin editar el script de nuevo.
- **Exclusión de `.DS_Store` y `__MACOSX/`** — macOS noise que js-dos tolera
  pero ensucia el archivo.

## Caveats

- El script pide ejecución (`chmod +x`) pero el sandbox de esta sesión
  bloqueó `chmod`. La usuaria puede correrlo con `bash scripts/build-bundle.sh`
  directamente, o ejecutar `chmod +x scripts/build-bundle.sh` una vez.
- No está testeado end-to-end porque falta `DOOM.EXE`. Riesgos residuales:
  - Si el `DOOM.EXE` elegido no es exactamente la variante shareware 1.9, el
    autoexec podría fallar por IWAD no encontrado (mensaje típico: "W_Init:
    Init WADfiles. Error: W_GetNumForName: DOOM1.WAD not found").
  - Si js-dos v8 tiene defaults distintos a los que asume el `dosbox.conf`
    (ej. backend dosbox-x vs. dosbox-staging), algunos valores podrían
    ignorarse silenciosamente. Seguimos los valores del research 01 que
    están alineados con dosbox-x.
- No se agregó nada a `.gitignore`. Ya cubre `web/assets/*.jsdos` y
  `web/assets/doom1.wad`. Vale la pena ignorar también `build/` y `vendor/`
  la próxima vez que alguien toque el gitignore.

## Archivos tocados

- `scripts/build-bundle.sh` (nuevo)
- `web/assets/README.md` (nuevo)
- `docs/research/05-bundle-build.md` (este archivo, nuevo)

No se tocó `web/index.html`, `web/README.md`, `docs/01-plan.md`, `docs/02-*`,
`docs/03-*`, ni ningún research anterior.
