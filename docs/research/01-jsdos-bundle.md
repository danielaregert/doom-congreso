# js-dos v8 bundle research

Research date: 2026-04-09
Target project: `doom-congreso` — Doom 1 shareware + future `congreso.wad` PWAD,
bundled as a single `.jsdos` file, served as a static site from a Raspberry Pi,
emulated with js-dos v8 (dosbox-x backend) in the browser.

---

## TL;DR (recommendation)

**Build the `.jsdos` bundle manually as a ZIP (Path A).** A `.jsdos` file is
literally a ZIP archive containing a `.jsdos/dosbox.conf` plus the game files at
the root; nothing more is strictly required. For a project that (a) needs to be
reproducible from a script on a Raspberry Pi, (b) will later swap in a custom
`congreso.wad`, and (c) must live in version control without binary blobs from a
third‑party web app, a `zip` command in a shell script is the shortest,
most hermetic path. Path B (DOS Zone Studio v8) is a fine exploratory tool but
is a browser GUI with unclear offline/export guarantees; Path C (forking an
existing dos.zone Doom bundle) is the fastest way to get a *known-working*
`dosbox.conf`, but you still want to re-zip locally so the build is scripted.

Concretely: use Path C to grab a reference `dosbox.conf` from an existing
Doom bundle, then commit Path A as the canonical build path in
`scripts/build-bundle.sh`.

---

## The three paths (ranked)

### 1. Path A — Manual ZIP build (recommended)

**Idea.** A `.jsdos` file is a ZIP with a `.jsdos/` metadata folder at the
root. You create it with the stock `zip` binary. No accounts, no network, no
GUI. It is what `create-dosbox` / Studio produce under the hood.

**Pros**
- Fully reproducible: the whole build is one shell script checked into git.
- No dependency on a third‑party web service at build time.
- Trivially re-runnable whenever `congreso.wad` changes — just re-zip.
- Works headless on the Raspberry Pi itself if ever needed.
- No licensing concerns: the repo only needs to ship the `dosbox.conf` and
  a fetch script for `doom1.wad` (the Doom 1 shareware IWAD is freely
  redistributable) and, separately, a way to obtain `DOOM.EXE`.

**Cons**
- You own the `dosbox.conf`. If js-dos v8 changes defaults you have to notice.
- No automatic `jsdos.json` (virtual keyboard, etc.) — you write it yourself
  or omit it (it is optional).

**Steps**

1. Stage a working directory, e.g. `build/bundle/`.
2. Drop the game files at the **root** of that directory:
   ```
   build/bundle/DOOM.EXE
   build/bundle/DOOM1.WAD
   build/bundle/DEFAULT.CFG        (optional — Doom keybinds)
   build/bundle/CONGRESO.WAD       (later, when the mod exists)
   ```
   DOS is 8.3, so keep filenames short, uppercase, no spaces.
3. Create the js-dos metadata folder:
   ```
   build/bundle/.jsdos/dosbox.conf
   build/bundle/.jsdos/jsdos.json      (optional)
   ```
4. Zip it, preserving the `.jsdos` dot-prefixed folder:
   ```bash
   cd build/bundle
   zip -r ../doom-congreso.jsdos . -x ".DS_Store"
   ```
   The result is `build/doom-congreso.jsdos`. That file is what you host
   and hand to the `Dos(...)` call.
5. Verify: `unzip -l build/doom-congreso.jsdos` — you should see
   `.jsdos/dosbox.conf` and `DOOM.EXE` at the top level.

**Pain points / gotchas**
- The `.jsdos` folder must be at the **root** of the zip, not nested under
  another directory. `zip -r bundle.jsdos build/bundle/` would nest
  everything under `build/bundle/` and js-dos would not find
  `.jsdos/dosbox.conf`. Always `cd` into the staging dir first, or use
  `(cd build/bundle && zip -r ../../doom-congreso.jsdos .)`.
- macOS adds `.DS_Store` and `__MACOSX/` noise — exclude them.
- js-dos will refuse to start if `.jsdos/dosbox.conf` is missing. That is
  the single must-have file besides the game itself.
- Windows-style CRLF in `dosbox.conf` is fine; Unix LF is also fine.

### 2. Path C — Fork an existing dos.zone Doom bundle

**Idea.** dos.zone hosts a Doom page (`https://dos.zone/doom-dec-1993/`) and
the js-dos project itself has a Doom demo (`https://js-dos.com/DOOM/`). These
pages play Doom from a hosted `.jsdos` bundle. Download that bundle, unzip it,
replace the IWAD/EXE with your own, edit `dosbox.conf`, rezip.

**Pros**
- You get a `dosbox.conf` that is *known to work* with js-dos v8. This is
  the fastest way to sidestep DOS-cycles/soundblaster tuning.
- Lets you diff your config against a known-good one when something breaks.

**Cons**
- You have to find and scrape the actual `.jsdos` URL. The dos.zone UI does
  not advertise a "download bundle" button from the game page. In practice
  you open DevTools on the game page, watch the network tab, and grab the
  `.jsdos` URL the player requests. This was not directly confirmed in the
  docs I could fetch — `dos-zone-games.html` returned 404. **Unclear from
  the docs** whether dos.zone offers a first-class download link.
- Licensing: some dos.zone bundles include full retail IWADs. For
  `doom-congreso` we only want the **shareware** `DOOM1.WAD` + `DOOM.EXE`,
  so you'd still replace the WAD yourself anyway.
- Ends up as Path A with extra steps, so use it only to harvest config.

**Steps**
1. Open `https://dos.zone/doom-dec-1993/` (or `https://js-dos.com/DOOM/`).
2. In the browser network panel, look for a request ending in `.jsdos`.
3. `curl -O <that-url>`.
4. `unzip doom.jsdos -d ref/`
5. Copy `ref/.jsdos/dosbox.conf` into your own `build/bundle/.jsdos/`.
6. Replace IWAD/EXE with your own shareware copies. Rezip as in Path A.

### 3. Path B — DOS Zone Studio v8 (web GUI)

**Idea.** `https://dos.zone/studio-v8/` is a browser app that walks you
through uploading files, editing `dosbox.conf`, and producing a runnable
bundle. js-dos docs describe it as "the recommended tool" for
creating bundles with the latest features.

**Pros**
- Interactive: click-through config, live preview, knows about jsdos.json
  fields that are under-documented.
- Good for *figuring out* the right config the first time.

**Cons**
- **Unclear from the docs whether an account is required.** The js-dos
  docs page describing Studio returned 404 at the time of writing; the
  dos.zone Studio page itself did not explicitly answer the login or
  download-export questions in the fetched content. The published
  guidance only says Studio is "recommended" and bundles it produces
  "are not licensed."
- Not scriptable. Every rebuild (e.g. every time you tweak `congreso.wad`)
  would mean opening a browser, uploading files, clicking export.
- Even if Studio does let you download a `.jsdos` file to disk, you still
  want a scripted rebuild path for CI / Pi deploys, which pushes you back
  to Path A.
- Studio may publish the bundle to a dos.zone CDN rather than to disk,
  which would not meet the "static site on a Pi" requirement.

**Steps** (if/when you use it)
1. Visit `https://dos.zone/studio-v8/`.
2. Create a new project, upload `DOOM.EXE` and `DOOM1.WAD`.
3. Configure the autoexec / dosbox.conf in the UI.
4. Look for an "export bundle" / "download .jsdos" option. If it exists,
   save it to `build/reference.jsdos` and treat it as a reference that
   Path A reproduces.

**Verdict.** Use Studio as a debugging UI the first time you get stuck on
config, not as your build tool.

---

## Internal `.jsdos` structure

A `.jsdos` file is a **ZIP archive** (rename it to `.zip` and any unzipper
will open it). js-dos v8 inspects the archive for a reserved
`.jsdos/` folder at the root.

```
doom-congreso.jsdos                (ZIP, no compression level required)
├── .jsdos/
│   ├── dosbox.conf                (REQUIRED — standard DOSBox config)
│   └── jsdos.json                 (optional — virtual controls, extras)
├── DOOM.EXE                       (your DOS binary)
├── DOOM1.WAD                      (Doom 1 shareware IWAD)
├── DEFAULT.CFG                    (optional — Doom keybinding file)
└── CONGRESO.WAD                   (optional — PWAD mod, added later)
```

Rules:

- **`.jsdos/dosbox.conf` is mandatory.** js-dos refuses to start without it.
- Everything under the root (outside `.jsdos/`) is visible to DOSBox once
  you mount the bundle's filesystem as a drive in the `[autoexec]` section
  of `dosbox.conf`. The conventional pattern is `mount c .` followed by
  `c:`, which makes the zip root the DOS `C:\` drive.
- Filenames inside the zip must be 8.3 / uppercase friendly. Mixed-case
  works in modern DOSBox but older assumptions in Doom tooling can bite
  you; stay uppercase.
- `jsdos.json` is optional and only needed for things that `dosbox.conf`
  cannot express (virtual on-screen keyboard layouts, mouse sensitivity
  overrides, mobile controls, locked settings). Doom on desktop/Pi does
  not need it for a minimal first pass.

---

## Working `dosbox.conf` for Doom shareware

The config below is a minimal, known-to-work shape for Doom 1 shareware
under js-dos v8 / dosbox-x. Place it at `.jsdos/dosbox.conf` inside the zip.

```ini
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
DOOM.EXE
exit
```

Notes on the key choices:

- `mount c .` mounts the **bundle root** (everything outside `.jsdos/`) as
  the DOS `C:` drive. That's why `DOOM.EXE`/`DOOM1.WAD` live at the root
  of the zip, not inside a `doom/` subfolder.
- `cycles=max` — Doom wants all the cycles it can get. js-dos v8 /
  dosbox-x on a modern laptop or Pi 5 can easily push past the real
  486DX2-66 target. If Doom feels choppy on a Pi 4, drop to
  `cycles=fixed 20000` as a first step and tune upward.
- `memsize=16` — 16 MB of EMS/XMS is plenty for vanilla Doom (it needs
  only ~4 MB) and stops `DOOM.EXE` from complaining about memory.
- `sbtype=sb16` with IRQ 7 / DMA 1 matches Doom's default SOUND.CFG
  expectations, so you should get music + SFX without running
  `SETUP.EXE`.
- `exit` at the end of `[autoexec]` means the emulator halts cleanly when
  the player quits Doom, which surfaces nicely in the js-dos UI.

If sound is silent on first run: the shareware Doom in the wild has
been packaged with different DMB/IRQ defaults. Run `SETUP.EXE` once
manually (comment out the `DOOM.EXE`/`exit` lines), configure sound,
then save; the resulting `DEFAULT.CFG` + sound config lives next to
`DOOM.EXE` and will be picked up next launch. Commit that file into
`build/bundle/` so the fix is permanent.

---

## Adding a PWAD later

When `congreso.wad` exists, you have two options — only one is
recommended.

### Recommended: rebuild the bundle with the PWAD inside

1. Drop `CONGRESO.WAD` into `build/bundle/` next to `DOOM.EXE`.
2. Edit the `[autoexec]` section of `.jsdos/dosbox.conf`:
   ```ini
   [autoexec]
   @echo off
   mount c .
   c:
   DOOM.EXE -file CONGRESO.WAD -warp 1 1
   exit
   ```
   `-file CONGRESO.WAD` tells Doom to load the PWAD on top of the IWAD;
   `-warp 1 1` jumps straight to E1M1 so players skip the title loop.
3. Rezip: `(cd build/bundle && zip -r ../../doom-congreso.jsdos .)`.
4. Redeploy the new `.jsdos` file to the Pi. That is a single file swap;
   the `web/index.html` URL does not change.

### Not recommended: mounting external files at runtime

js-dos v8 does not, in the general case, expose arbitrary host-filesystem
mounts from the browser. The bundle *is* the filesystem. There are
advanced features (writable overlays, sockdrive for remote HDDs) for
very large games, but for a single ~MB PWAD this is overkill and not
what dos.zone's workflow is designed for. Stick with rebuild-and-ship.

**Script sketch** for `scripts/build-bundle.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$ROOT/build/bundle"
OUT="$ROOT/build/doom-congreso.jsdos"

rm -rf "$STAGE" "$OUT"
mkdir -p "$STAGE/.jsdos"

# DOS binary + IWAD (fetched by a separate script)
cp "$ROOT/vendor/DOOM.EXE"   "$STAGE/DOOM.EXE"
cp "$ROOT/vendor/DOOM1.WAD"  "$STAGE/DOOM1.WAD"

# Mod PWAD, if present
if [ -f "$ROOT/mod/CONGRESO.WAD" ]; then
  cp "$ROOT/mod/CONGRESO.WAD" "$STAGE/CONGRESO.WAD"
fi

# Config
cp "$ROOT/config/dosbox.conf" "$STAGE/.jsdos/dosbox.conf"

# Zip with .jsdos/ at the root
( cd "$STAGE" && zip -r "$OUT" . -x ".DS_Store" "__MACOSX/*" )

echo "Built $OUT"
```

---

## HTML embed snippet

Confirmed from the js-dos v8 getting-started docs: the CDN URLs
`https://v8.js-dos.com/latest/js-dos.js` and
`https://v8.js-dos.com/latest/js-dos.css` are current. The API entry
point is a global `Dos(element, options)` function that takes a DOM
element and an options object whose `url` field points at the bundle.

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <title>doom-congreso</title>
    <link rel="stylesheet" href="https://v8.js-dos.com/latest/js-dos.css">
    <script src="https://v8.js-dos.com/latest/js-dos.js"></script>
    <style>
      html, body { margin: 0; height: 100%; background: #000; }
      #dos { width: 100vw; height: 100vh; }
    </style>
  </head>
  <body>
    <div id="dos"></div>
    <script>
      Dos(document.getElementById("dos"), {
        url: "./doom-congreso.jsdos",
        // Optional quality-of-life knobs (all default-safe if omitted):
        // theme: "dark",
        // backend: "dosboxX",   // force DOSBox-X backend
        // autoStart: true,
        // mouseCapture: true,
      });
    </script>
  </body>
</html>
```

Caveats:
- The page **must be served over HTTP(S)**, not opened as `file://`.
  A `python3 -m http.server` or the Pi's nginx/caddy is enough.
- The `.jsdos` bundle, the HTML, and the CDN `js-dos.js` all need CORS
  to line up. Hosting the bundle same-origin (`./doom-congreso.jsdos`)
  is the zero-config option.
- js-dos v8 has moved away from the older `emulators.dosDirect(...)`
  API and the v7 `Dos` factory that returned an instance with a
  `.run(url)` method. In v8, `Dos(el, { url })` is the supported shape
  and the one shown on the official overview page.

---

## Sources

Checked on 2026-04-09. Pages that returned content are listed; pages that
404'd or were redirect shells are noted inline in the text above.

- js-dos overview — https://js-dos.com/overview.html
- js-dos bundles cookbook — https://js-dos.com/jsdos-bundle.html
- js-dos getting started / Dos API — https://js-dos.com/dos-api.html
- js-dos virtual keyboard (jsdos.json) — https://js-dos.com/virtual-keyboard.html
- js-dos Doom demo — https://js-dos.com/DOOM/
- js-dos GitHub (v8 source) — https://github.com/caiiiycuk/js-dos
- dos.zone home — https://dos.zone/
- dos.zone Studio v8 — https://dos.zone/studio-v8/
- dos.zone Doom (Dec 1993) page — https://dos.zone/doom-dec-1993/
- create-dosbox scaffold tool — https://github.com/js-dos/create-dosbox
- DOSBox wiki — dosbox.conf reference — https://www.dosbox.com/wiki/Dosbox.conf
- DOSBox wiki — AUTOEXEC section — https://www.dosbox.com/wiki/AUTOEXEC
- DOSBox-X command-line options — https://dosbox-x.com/wiki/DOSBox%E2%80%90X%E2%80%99s-Command%E2%80%90Line-Options
- Doomworld — PWAD loading via `-file` under DOSBox —
  https://www.doomworld.com/forum/topic/127408-setting-up-dosbox-properly/

**Pages that were not accessible** (noted so a future pass can revisit):
- `https://js-dos.com/dos-zone-games.html` — 404
- `https://js-dos.com/dos-zone-studio.html` — 404

These gaps are why the account/export behaviour of Studio v8 is marked
"unclear from the docs" rather than asserted.
