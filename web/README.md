# web/ — deploy al Raspberry Pi

Este directorio es **lo único que se publica** en `pi.danielaregert.com.ar/juegos.html`.

## Cómo se deploya

Seguimos el patrón multi-sitio ya establecido en el Pi (ver `DevProjects/raspberry-pi-server/docs/05-git-deploy.md`):

1. `git push` desde esta Mac al remoto (GitHub)
2. SSH al Pi: `ssh pi@pi.danielaregert.com.ar`
3. En el Pi: `cd /srv/sites/juegos && git pull`
4. Caddy sirve automáticamente desde ahí (el subpath `/juegos.html` mapea a este `index.html`)

## Assets que NO están en git

Los siguientes archivos son grandes o descargables y están en `.gitignore`. Se bajan con `scripts/fetch-assets.sh`:

- `assets/doom1.wad` — IWAD shareware (Debian, ~4MB)
- `assets/doom.jsdos` — bundle js-dos que empaqueta el .wad + config DOSBox
- `assets/freedoom1.wad` — IWAD libre opcional (~30MB, para reemplazar el shareware)

**Antes de deployar**, correr en la raíz del proyecto:

```bash
./scripts/fetch-assets.sh
```

Eso descarga los archivos y los coloca en `web/assets/`. Después del pull en el Pi, correr el mismo script allá (o copiar los assets aparte via `rsync`).

## Estructura esperada después de fetch

```
web/
├── index.html            # ← en git
├── README.md             # ← en git
└── assets/
    ├── doom1.wad         # ← NO en git, fetch-assets.sh lo baja
    ├── doom.jsdos        # ← generado (ver scripts/build-jsdos.sh, TODO)
    └── congreso.wad      # ← nuestro mod, se copia desde mod/build/
```

## Testing locally

Desde la raíz del proyecto:

```bash
./scripts/serve-local.sh
# → http://localhost:8080
```

Abrir <http://localhost:8080> en el navegador. Qué esperar:

- Si `web/assets/doom.jsdos` existe → js-dos arranca el shareware de Doom
  (título, menú principal, E1M1).
- Si el bundle **no existe** → la página muestra un mensaje en español
  indicando que hay que correr `./scripts/build-bundle.sh`. Eso es el
  comportamiento esperado mientras el bundle no esté generado.
- La primera vez el loader de js-dos (≈1–2 MB) se baja de la CDN
  `v8.js-dos.com`, así que necesitás conexión a internet en el primer
  arranque. Después queda en caché del navegador.

### Nota sobre SharedArrayBuffer / COOP+COEP

js-dos v8 puede usar WASM multi-threaded para mejorar el rendimiento,
pero sólo si el navegador está en modo *cross-origin isolated*, lo cual
requiere que el servidor mande estos headers en **todas** las respuestas:

```
Cross-Origin-Opener-Policy:   same-origin
Cross-Origin-Embedder-Policy: require-corp
```

**Python `http.server` no los setea** (es el que usa `serve-local.sh`),
así que js-dos cae al modo single-threaded. Doom shareware corre bien
igual en local — no es bloqueante para desarrollo. En el Pi, Caddy sí
manda estos headers en producción.

Si querés reproducir el comportamiento de producción en local, tenés dos
alternativas:

```bash
# Opción A — script Python hecho a medida (incluido en este repo):
python3 scripts/serve-local-coep.py

# Opción B — http-server de Node (si tenés npx a mano):
npx http-server web --cors -c-1 -p 8080
```

(`http-server` tampoco manda COOP/COEP por default; la Opción A es la
única que los emite sin configuración extra.)
