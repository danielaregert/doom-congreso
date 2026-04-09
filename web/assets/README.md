# web/assets

Este directorio tiene los binarios grandes que **no** se commitean a git. Están
gitignoreados en la raíz (`web/assets/doom1.wad`, `web/assets/*.jsdos`).

## Qué vive acá

| Archivo | Qué es | Cómo se regenera |
|---|---|---|
| `doom1.wad` | IWAD shareware de Doom 1 (id Software, 1993) | `./scripts/fetch-assets.sh` |
| `doom.jsdos` | Bundle js-dos v8 listo para servir (ZIP con `.jsdos/dosbox.conf` + `DOOM.EXE` + `DOOM1.WAD`) | `./scripts/build-bundle.sh` |
| `doom.jsdos.SOURCE.txt` | (opcional) Procedencia si el bundle viene de un tercero | — |

`web/index.html` carga el bundle con:

```js
Dos(el, { url: "assets/doom.jsdos" })
```

así que el nombre **tiene que** ser exactamente `doom.jsdos` y tiene que vivir
en este directorio.

## Por qué está gitignoreado

- `doom1.wad` pesa ~4 MB y es un asset binario que se puede re-descargar en
  cualquier momento desde Debian non-free (`doom-wad-shareware_1.9.fixed`).
- `doom.jsdos` es un artefacto de build: se arma desde `doom1.wad` + `DOOM.EXE`
  + `.jsdos/dosbox.conf` corriendo `scripts/build-bundle.sh`.
- Commitear binarios infla el repo y complica el deploy al Pi.

## Regenerar todo desde cero

```bash
./scripts/fetch-assets.sh     # baja doom1.wad a web/assets/
# obtener DOOM.EXE (ver sección siguiente) y dejarlo en vendor/DOOM.EXE
./scripts/build-bundle.sh     # arma web/assets/doom.jsdos
```

## De dónde sacar `DOOM.EXE` legalmente

El paquete Debian `doom-wad-shareware` **solo contiene el WAD**, no el
ejecutable DOS. Para armar un bundle js-dos v8 jugable necesitás además
`DOOM.EXE` (el binario DOS shareware 1.9 de id Software, 1993), que es
libremente redistribuible bajo los términos del shareware original.

Opciones:

1. **Instalador shareware 1.9 de id Software en Internet Archive.**
   El upload más conocido es [`1-5-doom-play`](https://archive.org/details/1-5-doom-play)
   o similar — buscá "Doom 1.9 shareware id Software 1993". Bajá el ZIP,
   extraé `DOOM.EXE` y copiálo a `vendor/DOOM.EXE` (creá el directorio).

2. **GOG** (si ya tenés una cuenta) distribuye la versión shareware como
   descarga gratuita. El instalador GOG trae el `DOOM.EXE` dentro.

3. **Cualquier copia vieja que tengas en disco** de un CD de shareware, una
   instalación GOG previa, o una imagen de disquete histórica — siempre que
   sea la versión 1.9 shareware (no la retail), es legal redistribuir.

Verificación: el `DOOM.EXE` shareware 1.9 ronda los ~700 KB, empieza con
`MZ` (header DOS MZ) y al ejecutarse bajo DOSBox imprime "Shareware!" en el
título. Cualquier cosa muy distinta (ej. 1 MB, tipo PE de Windows) está mal.

## Notas

- El script `build-bundle.sh` incluye automáticamente `mod/build/CONGRESO.WAD`
  si existe, y lo agrega a la línea de autoexec con `-file CONGRESO.WAD`. Por
  ahora no existe, así que el bundle arranca Doom 1 shareware puro.
- El formato `.jsdos` es literalmente un ZIP — podés inspeccionarlo con
  `unzip -l web/assets/doom.jsdos`.
