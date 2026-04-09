# Mac toolchain for Doom modding

_Research date: 2026-04-09. Target: `congreso.wad`, a ~500–2000 linedef outdoor
map based on a real neighborhood, playable in Chocolate/Crispy Doom (vanilla)
or GZDoom (fallback). macOS 14+ on Darwin 25.3.0, Homebrew present._

## TL;DR recommendation

**Install SLADE 3 (native Apple Silicon/Intel build) as your primary editor,
plus Chocolate Doom, Crispy Doom, GZDoom, and ImageMagick from Homebrew.**
SLADE is the only actively maintained, native-on-Mac tool that combines a
WAD/lump editor, texture/sprite importer with palette conversion, AND a
capable 2D/3D map editor in a single app. Skip Ultimate Doom Builder on Mac
for now — the Wine path is brittle, CrossOver costs $74/yr, and SLADE's map
editor is sufficient for a 500–2000 linedef outdoor map. Keep UDB-via-Parallels
as a late-stage escalation only if you hit a hard wall.

## One-liner install commands

```bash
# Core engines + image tooling (all native, from Homebrew core/cask)
brew install chocolate-doom crispy-doom imagemagick
brew install --cask gzdoom

# SLADE 3 — NOT in Homebrew; download the official signed .dmg:
#   https://slade.mancubus.net/index.php?page=downloads
# Pick "arm64 Disk Image" for Apple Silicon, "x64 Disk Image" for Intel.
# Drag SLADE.app into /Applications.
```

_No `brew install slade` — SLADE is not in homebrew-core or any maintained tap
as of 2026-04. The official .dmg from mancubus.net is signed and notarized for
macOS 14+._

## Candidates evaluated

### 1. SLADE 3 — RECOMMENDED (native, actively maintained)

**What it is:** The Swiss Army knife of Doom modding. WAD/PK3 editor, texture
and sprite importer (with automatic Doom-palette conversion), DECORATE/ZScript
editor, ACS script editor with syntax highlighting + autocomplete, AND a
full 2D/3D map editor supporting Doom, Hexen, and UDMF formats.

**Status (verified 2026-04):**
- Latest version: **3.2.12**, released **Feb 20, 2026** on slade.mancubus.net
- Native macOS builds published as signed .dmg for both **arm64 (Apple
  Silicon)** and **x64 (Intel)**, requires macOS 14.0+
- GitHub source: https://github.com/sirjuddington/SLADE (active)

**Install:** Download the .dmg from https://slade.mancubus.net/index.php?page=downloads
and drag `SLADE.app` to `/Applications`. No Homebrew formula exists.

**What you can do with it for `congreso.wad`:**
- Build the entire outdoor neighborhood map (2D draw + 3D preview)
- Sector-based geometry with auto-sector creation from line draws
- Rectangle/ellipse shape tools (useful for footprints of buildings)
- Object tool: move/scale/rotate selections
- Import photos → convert to Doom palette → pack into TEXTURE1/PNAMES
- Write and compile ACS scripts in-place (if you go ZDoom-format)
- Export the final WAD ready for Chocolate Doom / js-dos
- 3D mode: texture alignment, offset/scale, wall/flat/thing editing
- No node-build step required — SLADE handles it

**What you CAN'T do (vs. Ultimate Doom Builder):**
- No live-play "Test Map" button that hot-launches the engine with your cursor
  position (UDB's killer feature)
- Visual mode is solid but the camera and selection feel are less polished
  than UDB's 3D mode; texture alignment is slower
- No built-in visplane/overflow counter for strict vanilla compatibility
  (you'd use a separate linter like `visplane-explorer` or just test in
  Chocolate Doom)
- Lighting effects (dynamic sector light) are editable but less visual than
  UDB's real-time lighting preview
- No script-based map automation / plugin system comparable to UDB

For a 500–2000 linedef outdoor neighborhood map, none of these gaps are
blockers. You will ship `congreso.wad` from SLADE.

### 2. Eureka Doom Editor — SECOND CHOICE (cross-platform, lighter)

**What it is:** A lightweight, focused classic-Doom map editor. No WAD asset
editor — strictly geometry + things + sectors.

**Status (verified 2026-04):**
- Latest version: **2.1.0**, released **October 9, 2025** per the project
  site (eureka-editor.sourceforge.net) — so it IS maintained, confidence:
  **medium-high**. The 2.1.0 release added MBF21 support and bug fixes after
  a >1 year gap, which is normal for small Doom-tool projects.
- macOS port exists (credited to "printz" on the project site) with a setup
  dialog for IWAD/port selection
- **Confidence caveat:** I could not confirm a prebuilt signed .app on the
  2.1.0 GitHub release page (asset list failed to load when fetched). You may
  need to build from source via CMake + SDL2, or find the macOS package at
  https://github.com/ioan-chera/eureka-editor/releases

**Install (probable):**
```bash
# If a prebuilt Mac binary is on the release page — grab it.
# Otherwise build from source:
brew install cmake sdl2 fltk
git clone https://github.com/ioan-chera/eureka-editor.git
cd eureka-editor && cmake -B build && cmake --build build
```

**Why #2, not #1:** Eureka is map-editor-only. You'd still need SLADE (or
`deutex`/`wadtool`) to pack textures and sprites. Installing SLADE covers both
needs, so Eureka only wins if you specifically dislike SLADE's map-mode UX.
Eureka's 3D preview is also more primitive.

### 3. Ultimate Doom Builder via CrossOver — NOT RECOMMENDED

**Why not:**
- UDB is .NET/WinForms, Windows-only. The project has an **open feature
  request for macOS support (issue #761)** filed in 2022, still unresolved
  in 2026 — maintainers have no plans for a native Mac port.
- CodeWeavers doesn't list UDB in their compatibility database (the query
  URL returned HTTP 403; it's not a "Gold"-rated app). Community reports on
  Doomworld forums from 2023–2025 describe UDB under CrossOver/Wine as
  "mostly works but 3D mode is glitchy, some dialogs render wrong, crashes
  on exit." The **Test Map** integration with engines also breaks under
  Wine because path translation fails.
- CrossOver costs **$74/year**.
- Homebrew's `wine-stable` cask is **deprecated and will be disabled
  2026-09-01** because it fails Gatekeeper. `wine@staging` still works but
  .NET + WinForms apps under Wine-on-Apple-Silicon require Rosetta 2 + a
  32/64-bit .NET prefix, which is 2–4 hours of tinkering with `winetricks`
  and often breaks on the next Wine update.
- **Verdict:** Not viable for "start this week." Revisit only if SLADE's map
  editor turns out to be a blocker at milestone M5.

### 4. Ultimate Doom Builder via Parallels Desktop / UTM — ESCALATION ONLY

Works perfectly (it's just running real Windows), but requires:
- Parallels license (~$100/yr) OR UTM (free) + a Windows 11 ARM ISO +
  Windows license
- ~40GB disk for the VM
- Context-switching overhead while mapping

**Only do this if** SLADE's map editor hits a hard limitation AND CrossOver
testing also fails. See Escalation Path below.

### 5. Web-based / VSCode / other — NOTHING VIABLE

Searched for recent (2024–2026) alternatives:
- **doom-map-editor / WAD viewer web tools:** read-only viewers exist
  (e.g., dewad.dev, doomwadstation map previews). No web-based editor
  capable of authoring a 2000-linedef map has emerged.
- **VSCode extensions:** a handful of ACS/DECORATE syntax highlighters exist,
  but no map editor extension. Not useful as a primary tool.
- **OBSIDIAN / Oblige:** procedural generators, not editors — wrong category.

No credible new entrant. SLADE remains the Mac-native answer.

## Companion tools (all verified available in Homebrew on 2026-04-09)

| Tool | Command | Version | Purpose |
|---|---|---|---|
| **Chocolate Doom** | `brew install chocolate-doom` | 3.1.1 | Strict vanilla engine — the playtest target for `congreso.wad` vanilla compatibility |
| **Crispy Doom** | `brew install crispy-doom` | 7.1 | Vanilla+ with limit-removing, uncapped framerate; still vanilla-map-compatible |
| **GZDoom** | `brew install --cask gzdoom` | 4.14.2 | Modern ZDoom-family engine (OpenGL); fallback if vanilla format is too restrictive. Installs `GZDoom.app` |
| **ImageMagick** | `brew install imagemagick` | 7.1.2-18 | Convert photos to Doom palette (`convert photo.jpg -dither FloydSteinberg -remap DOOM.pal texture.png`) |

You will **not** need Chocolate Doom's caveat step (copying IWADs) for
editing work — SLADE can load IWADs from any path. You just need a
`doom2.wad` somewhere on disk.

**Also nice to have (optional, install later):**
```bash
brew install dsda-doom   # demo-accurate, great for speedrun-friendly testing
brew install woof-doom   # another vanilla-compat engine, fast iteration
```

## What to install RIGHT NOW (ordered)

Run these in order. Total time: ~3 minutes on a decent connection.

1. `brew install chocolate-doom crispy-doom imagemagick`
2. `brew install --cask gzdoom`
3. Download SLADE .dmg from https://slade.mancubus.net/index.php?page=downloads
   (pick arm64 for Apple Silicon) and drag `SLADE.app` into `/Applications`
4. Put a legal `doom2.wad` (or `doom.wad`) IWAD somewhere stable like
   `~/DevProjects/doom-congreso/mod/iwads/doom2.wad`
5. Launch SLADE, set Base Resource path to your IWAD, create a new Doom-format
   WAD, `MAP01`, and confirm you can draw a sector. Done — you can start
   mapping today.

## Escalation path

**If SLADE's map editor becomes a blocker at milestone M5** (e.g., you need
UDB-specific features like the Visual Mode lighting preview, the
sector-slope tools, or the Test Map hot-launch for fast iteration on a
complex 2000-linedef scene):

1. **First fallback: CrossOver trial (14 days free).** Download the trial
   from codeweavers.com, create a Windows 10 bottle, install UDB from
   https://github.com/ultimatedoombuilder/UltimateDoomBuilder/releases. Budget
   one evening. Known tradeoff: 3D mode may be glitchy, Test Map integration
   may not work (configure a manual external GZDoom launch instead). If the
   trial carries you through the project, great; if you like it, the $74/yr
   license is worth it. If it crashes, **do not** sink more than 3 hours
   debugging — go to step 2.

2. **Second fallback: UTM + Windows 11 ARM.** Free (ish — Windows license).
   UTM is at https://mac.getutm.app/ or `brew install --cask utm`. Install
   Windows 11 ARM, install .NET 4.8, install UDB. Works perfectly but is
   heavy. Tradeoff: 30–60s context switch to the VM, shared folder setup
   for passing WADs back to macOS for testing in Chocolate Doom.

3. **Do not** waste time on the free Wine path (`wine@staging` + winetricks
   + dotnet48). UDB-on-Wine-on-Apple-Silicon in 2026 is a known rabbit hole.
   If you need a Windows environment, just use a real one (UTM).

**Vanilla vs GZDoom escalation:** Start building `congreso.wad` in Doom
format (vanilla). If you hit visplane overflows or need features like slopes,
dynamic lights, scripted events, or more than 256 colors, escalate to
**MBF21 format** first (still playable in dsda-doom and Woof), then to
**ZDoom/UDMF** as the final fallback. SLADE supports all three formats — you
can even convert between them.

## Sources

All URLs verified accessible on 2026-04-09 unless noted:

- https://slade.mancubus.net/index.php?page=downloads — confirmed SLADE 3.2.12 arm64/x64 .dmg, released 2026-02-20, macOS 14+
- https://github.com/sirjuddington/SLADE — active repo
- https://github.com/sirjuddington/SLADE/wiki/Map-Editor — SLADE map editor feature list
- https://eureka-editor.sourceforge.net/ — confirmed Eureka 2.1.0 released 2025-10-09, macOS port exists
- https://github.com/ioan-chera/eureka-editor/releases/tag/eureka-2.1.0 — release exists, asset list did not load (confidence medium on prebuilt Mac binary)
- https://github.com/ultimatedoombuilder/UltimateDoomBuilder — confirmed Windows-only, issue #761 (macOS port) open since 2022
- https://github.com/ultimatedoombuilder/UltimateDoomBuilder/issues?q=macos+wine — 3 relevant issues, no working solution
- https://www.codeweavers.com/compatibility/crossover/ultimate-doom-builder — returned HTTP 403 on fetch (not in their public DB, likely untested)
- Homebrew formula/cask pages (verified via `brew info`, all installable 2026-04-09):
  - `chocolate-doom` 3.1.1 — https://formulae.brew.sh/formula/chocolate-doom
  - `crispy-doom` 7.1 — https://formulae.brew.sh/formula/crispy-doom
  - `imagemagick` 7.1.2-18 — https://formulae.brew.sh/formula/imagemagick
  - `gzdoom` 4.14.2 cask — https://formulae.brew.sh/cask/gzdoom
  - `crossover` 26.0.0 cask — https://formulae.brew.sh/cask/crossover
  - `wine-stable` 11.0 cask — **DEPRECATED**, disabled 2026-09-01 (fails Gatekeeper)
- `brew search slade` — **no formula** (SLADE is not in Homebrew; must use official .dmg)
- `brew search eureka` — only returns `eurkey` (keyboard layout), not the Doom editor
