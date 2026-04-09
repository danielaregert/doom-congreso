# mod/references/

Aquí van las **referencias visuales y geométricas** del mundo real que vamos a usar para modelar el mapa. Nada de esto se deploya al Pi — es material fuente.

## Qué va acá

- `congreso.osm` — export OSM del bounding box (ver `docs/02-references.md`)
- `*.jpg` / `*.png` — fotos de Wikimedia Commons
- Para **cada** imagen guardada, un `.txt` con el mismo nombre base que contenga:
  ```
  URL: https://commons.wikimedia.org/wiki/File:...
  Autor: [nombre del autor]
  Licencia: CC-BY-SA 4.0 (o la que sea)
  Fecha descarga: YYYY-MM-DD
  Uso en el mod: textura MARMOL1 / referencia de fachada / etc.
  ```

## Qué NO va acá

- Screenshots de Google Street View (legal gris, solo para referencia personal fuera del repo)
- Fotos propias con personas identificables sin consentimiento
- Contenido con copyright no libre

## Cómo poblar esto

Todavía vacío. Se llena durante el **Milestone 3 — Reconocimiento del terreno real** (ver `docs/01-plan.md`).
