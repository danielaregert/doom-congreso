# 06 — HTML activation (M1b)

Date: 2026-04-09
Goal: wire `web/index.html` to actually launch Doom via js-dos v8 when
a visitor lands on the page, and provide a local testing loop.

---

## Summary of changes

### `web/index.html`

- **Removed** the `<div class="placeholder">` "en construcción" block
  and the commented-out `<div id="dos">` snippet.
- **Added** a `.stage` wrapper (4:3, max-width 1024px, dark theme) that
  contains the live `<div id="dos">` plus two absolutely-positioned
  overlays:
  - `#overlay-loading` — a spinner + "Cargando DOOM…" shown before the
    emulator is ready.
  - `#overlay-error` — hidden by default; shown when the preflight
    HEAD request on `assets/doom.jsdos` fails (404, network error) or
    when `Dos(...)` throws. Message is Spanish and tells the user to
    run `./scripts/build-bundle.sh`.
- **Added** a `<section class="controls">` under the stage with the
  Spanish control legend (WASD/Flechas, Espacio, Ctrl, Shift, 1–7, Esc),
  styled with `<kbd>` chips that match the dark red accent.
- **Added** a small activation script at the bottom of `<body>`:
  1. `fetch("assets/doom.jsdos", { method: "HEAD" })` as a preflight
     probe. A clean 404 here becomes the Spanish error overlay.
  2. On success, call
     ```js
     Dos(document.getElementById("dos"), {
       url: "assets/doom.jsdos",
       theme: "dark",
       backend: "dosboxX",
       autoStart: true,
       onEvent: (e) => { if (e === "emu-ready" || e === "ci-ready" || e === "bnd-ready") hideLoading(); }
     });
     ```
     This matches the v8 API documented in
     `docs/research/01-jsdos-bundle.md` (global `Dos(element, options)`,
     `url` pointing at the bundle, optional `theme` / `backend` /
     `autoStart`).
  3. A 8-second `setTimeout` safety net hides the loading overlay even
     if no event fires, so the canvas is always interactive.
- **Kept** header (`DOOM · Congreso`, nav), footer (OSM + Wikimedia +
  js-dos attribution), Spanish copy, and the `--accent: #c0392b` theme.
- The CDN URLs (`https://v8.js-dos.com/latest/js-dos.{js,css}`) already
  matched the research doc, so they were left as-is.

### `scripts/serve-local.sh` (new, chmod +x pending — see below)

Zero-dep Bash wrapper that:
- Starts `python3 -m http.server 8080 --directory web` from the project
  root.
- Prints a banner with the URL (`http://localhost:8080`), the served
  directory, and how to stop the server.
- Checks whether `web/assets/doom.jsdos` exists before starting:
  - If missing, prints a Spanish warning and continues anyway, so the
    user can see the error overlay in action.
  - If present, prints its size.
- Honors a `PORT` environment variable.

### `scripts/serve-local-coep.py` (new, bonus)

Python script wrapping `http.server.SimpleHTTPRequestHandler` with a
subclass that injects:

    Cross-Origin-Opener-Policy:   same-origin
    Cross-Origin-Embedder-Policy: require-corp
    Cross-Origin-Resource-Policy: same-origin
    Cache-Control:                no-cache

This is the only zero-dep way to exercise the SharedArrayBuffer
multi-threaded code path in js-dos v8 locally. Prints the same banner
as the Bash version. A header comment explains *why* the script exists
(js-dos COOP/COEP requirement).

### `web/README.md`

The old "Testing local" section was replaced with a "Testing locally"
section that documents:
- The exact command: `./scripts/serve-local.sh` from project root.
- The URL to open: <http://localhost:8080>.
- What to expect for both `bundle exists` and `bundle missing` cases.
- A "Nota sobre SharedArrayBuffer / COOP+COEP" subsection that explains
  the header requirement, states that `python3 -m http.server` does
  **not** emit the headers, and lists two fallbacks: the new
  `serve-local-coep.py`, and `npx http-server web --cors -c-1 -p 8080`.

---

## Testing instructions (run these now)

From the project root:

```bash
chmod +x scripts/serve-local.sh scripts/serve-local-coep.py
./scripts/serve-local.sh
```

Then open <http://localhost:8080> in a modern browser.

Two scenarios you can verify manually:

1. **Bundle NOT built yet** (likely the current state while the
   parallel agent is still working):
   - Loading overlay appears for a moment.
   - It switches to the red error overlay that says:
     > El bundle de Doom no está disponible todavía. Corré
     > `./scripts/build-bundle.sh` desde la raíz del proyecto y
     > refrescá esta página.
   - The header, controls legend, and footer are still visible and
     styled correctly. The page is never "broken".

2. **Bundle present at `web/assets/doom.jsdos`**:
   - Loading overlay appears.
   - js-dos v8 bootstraps from the CDN, loads the bundle, and the Doom
     title screen fills the 4:3 canvas.
   - The loading overlay disappears once the emulator fires its ready
     event (or at worst after the 8-second safety timeout).
   - You can click the canvas and play with WASD / Ctrl / Space.

To force the cross-origin-isolated code path (closer to production):

```bash
python3 scripts/serve-local-coep.py
```

Same URL, different headers. DevTools → Network → any response should
show `cross-origin-opener-policy: same-origin` and
`cross-origin-embedder-policy: require-corp`. `self.crossOriginIsolated`
in the console should then return `true`.

---

## Known issues / things to verify in the browser

- **chmod +x was NOT run** — the sandbox denied the chmod. Run
  `chmod +x scripts/serve-local.sh scripts/serve-local-coep.py` once
  before the first use. This is a one-time step.
- **SharedArrayBuffer fallback**: with plain `serve-local.sh`, js-dos
  will fall back to single-threaded WASM. This is fine for Doom
  shareware on a modern laptop, but if Doom feels choppy, switch to
  `serve-local-coep.py` and re-test.
- **js-dos event names**: v8's event vocabulary (`emu-ready`,
  `ci-ready`, `bnd-ready`) is inferred from the research doc and public
  examples, not from a pinned v8 changelog. The 8-second safety timeout
  hides the loading overlay no matter what, so even if the event name
  is slightly off the page still works. If the overlay lingers for
  exactly 8 seconds every load, open DevTools, watch the `onEvent`
  callback log, and update the event names to match.
- **CDN dependency**: the very first load still pulls
  `js-dos.js`/`js-dos.css` from `https://v8.js-dos.com/latest/`. If
  you're offline, the page will show a "js-dos no se pudo cargar desde
  la CDN" error (also Spanish). For full offline dev, vendor the two
  files into `web/assets/vendor/js-dos/` — out of scope for this
  milestone.
- **Mobile / touch**: the current HTML does not include a virtual
  keyboard (no `jsdos.json` in the bundle yet, per research doc §
  "Internal `.jsdos` structure"). On desktop this is a non-issue; on
  mobile the player cannot currently fire. Tracked as a follow-up.
- **File paths assumed**: the activation script uses the relative URL
  `assets/doom.jsdos`. This works both under `serve-local.sh` (served
  from `web/`, so the bundle lives at `/assets/doom.jsdos`) and in
  production under the `juegos.html` subpath on the Pi. Do not switch
  to an absolute path without checking the Caddy config.

---

## Files touched

- `web/index.html` (rewritten body + activation script)
- `web/README.md` ("Testing locally" section rewritten)
- `scripts/serve-local.sh` (new)
- `scripts/serve-local-coep.py` (new)
- `docs/research/06-html-activation.md` (this file)

Not touched (per task constraints): `docs/01-plan.md`,
`docs/02-references.md`, `docs/03-pipeline.md`, other research reports,
`mod/`, `web/assets/` (owned by the parallel bundle-builder agent).
