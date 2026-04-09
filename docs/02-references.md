# Referencias legales y fuentes

Todo en este proyecto usa contenido con licencia compatible. Nada ripeado de Google Street View, nada de ROMs piratas, nada de sprites con copyright activo.

## IWAD base — Doom 1 shareware

**Fuente**: paquete Debian `doom-wad-shareware` (archivo oficial non-free).

```
http://ftp.debian.org/debian/pool/non-free/d/doom-wad-shareware/doom-wad-shareware_1.9.fixed.orig.tar.gz
```

**Licencia**: distribución no comercial permitida por id Software desde 1993. El paquete Debian la redistribuye bajo esos términos. Es la misma fuente que usa [DOCKER-DOOM](https://github.com/b0nam/DOCKER-DOOM) y muchos otros proyectos.

**Contenido**: el episodio 1 completo "Knee-Deep in the Dead" (9 niveles) + recursos base necesarios para que funcione el motor.

Se descarga con `scripts/fetch-assets.sh`.

## Alternativa IWAD — Freedoom

**Fuente**: <https://freedoom.github.io/>

**Licencia**: BSD (código) + licencias compatibles para assets. 100% libre, sin condiciones.

**Cuándo usarlo**: si queremos permitir que el mod se juegue sin depender del shareware (más purista legalmente). Los sprites se ven diferentes (sci-fi genérico), así que afecta la estética.

## Motor — js-dos / Chocolate Doom WASM

- **js-dos v8**: <https://js-dos.com/> — DOSBox compilado a WebAssembly
- **Licencia**: GPL-2.0
- **Alternativa**: [cloudflare/doom-wasm](https://github.com/cloudflare/doom-wasm) — Chocolate Doom port, requiere build con Emscripten

## Geometría — OpenStreetMap

**Fuente**: <https://www.openstreetmap.org/>

**Área de interés** (bounding box aproximado del Congreso + 2 cuadras):
- Sur-Oeste: `-34.6125, -58.3960`
- Nor-Este: `-34.6075, -58.3890`

**URL de export directo** (ver en mapa):
```
https://www.openstreetmap.org/#map=17/-34.6099/-58.3927
```

**API export** (para bajar XML):
```
https://api.openstreetmap.org/api/0.6/map?bbox=-58.3960,-34.6125,-58.3890,-34.6075
```

**Licencia**: Open Database License (ODbL). Requiere atribución:
> © OpenStreetMap contributors

Ya incluida en el footer de `web/index.html`.

**Qué obtenemos**: planta catastral con calles, veredas, manzanas, edificios principales (nombres, alturas cuando están taggeadas), la plaza, el monumento. Suficiente para calcar el layout en Ultimate Doom Builder usando la exportación como imagen de fondo.

## Texturas y referencias visuales — Wikimedia Commons

**Categoría principal**: <https://commons.wikimedia.org/wiki/Category:Palacio_del_Congreso_de_la_Naci%C3%B3n_Argentina>

**307+ archivos disponibles** incluyendo:
- Fachada diurna/nocturna, múltiples ángulos
- Cúpula (interior y exterior)
- Ornamentos arquitectónicos (close-ups)
- Plaza del Congreso (vista amplia)
- Tomas desde Entre Ríos y Rivadavia
- Imágenes históricas (40+)

**Categorías relacionadas útiles**:
- [Plaza del Congreso](https://commons.wikimedia.org/wiki/Category:Plaza_del_Congreso)
- [Monumento a los Dos Congresos](https://commons.wikimedia.org/wiki/Category:Monumento_a_los_Dos_Congresos)
- [Confitería del Molino](https://commons.wikimedia.org/wiki/Category:Confiter%C3%ADa_del_Molino)
- [Línea A del Subte de Buenos Aires](https://commons.wikimedia.org/wiki/Category:L%C3%ADnea_A_(Subte_de_Buenos_Aires))

**Licencias típicas**:
- **CC-BY 3.0/4.0**: requiere atribución al autor
- **CC-BY-SA 3.0/4.0**: atribución + compartir con licencia igual (compatible con GPL del motor)
- **CC0 / Dominio Público**: sin requisitos

**Política del proyecto**: cada imagen usada se guarda en `mod/references/` junto con un `.txt` del mismo nombre que tenga:
```
URL: https://commons.wikimedia.org/wiki/File:...
Autor: [nombre]
Licencia: CC-BY-SA 4.0
Fecha descarga: YYYY-MM-DD
```

Y en el release final, `docs/CREDITS.md` lista todas las atribuciones.

## Lo que NO usamos

### ❌ Google Street View
**Por qué no**: imágenes propiedad de Google, términos de servicio prohíben uso derivado. **Úsala solo como referencia visual personal**, nunca para generar texturas que distribuyamos.

### ❌ ROMs / assets de juegos con copyright activo
Nintendo (Punch-Out), SEGA, cualquier cosa comercial reciente. Punto.

### ❌ Sprites/caras de personas reales
Ninguna figura política, ni histórica, ni contemporánea, ni de ningún partido. Este proyecto es **neutral** y **no viola derechos de imagen**.

### ⚠️ Mapillary
Alternativa libre a Street View, cobertura de Buenos Aires OK, licencia CC-BY-SA 4.0. **Se puede usar como referencia**, pero para texturas directas preferimos Wikimedia porque las fotos de Mapillary suelen tener artefactos de movimiento (blur, distorsión de lente 360°).

## Checklist pre-release de licencias

Antes de publicar v1.0 en `pi.danielaregert.com.ar/juegos.html`:

- [ ] `docs/CREDITS.md` con todas las fotos usadas + autor + licencia + URL
- [ ] Atribución OSM visible en footer del HTML ✅ (ya está)
- [ ] Atribución a js-dos visible ✅ (ya está)
- [ ] Mención de que `doom1.wad` es shareware de id Software distribuido bajo términos originales
- [ ] LICENSE del código propio (MIT)
- [ ] README con sección de licencias ✅ (ya está)
