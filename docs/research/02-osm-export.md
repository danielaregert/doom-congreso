# OSM export — Plaza del Congreso

## Download status

- **File**: `/Users/danielaregert/DevProjects/doom-congreso/mod/references/congreso.osm`
- **Size**: 2,135,354 bytes (~2.04 MB)
- **Source**: OpenStreetMap main API (no fallback to Overpass was needed)
- **Command used**:
  ```bash
  curl -sS -o mod/references/congreso.osm \
    "https://api.openstreetmap.org/api/0.6/map?bbox=-58.3960,-34.6125,-58.3890,-34.6075"
  ```
- **BBox**: SW (-34.6125, -58.3960) → NE (-34.6075, -58.3890)
  - ~641 m east-west × ~557 m north-south at this latitude (~36 ha total)
- **Content counts**: 2,259 nodes, 400 ways, 135 relations

### Landmark presence (text-matched in the XML)
| Landmark | Found |
|---|---|
| Palacio del Congreso (`Palacio`, `Congreso`) | yes (7 / 65 hits) |
| Plaza del Congreso | yes (3 hits) |
| Monumento a los Dos Congresos | yes (3 hits) |
| Av. Callao | yes (29 hits) |
| Av. Rivadavia | yes (63 hits) |
| Av. Entre Ríos | yes (29 hits) |
| Av. Hipólito Yrigoyen | yes (36 hits) |
| Confitería del Molino (`Molino`) | yes (4 hits — the building at Callao y Rivadavia) |

All required landmarks are present in the export.

## Three conversion paths ranked

### 1. Pure-Python (stdlib + Pillow) — **recommended winner**

For a one-time render of a small bbox on a freelance Mac, pulling in QGIS/JOSM/osmnx is overkill. A ~90-line Python script using only `xml.etree` + `Pillow` produces a crisp, traceable PNG in seconds with zero GIS dependencies.

**Install** (inside an isolated venv — no system pollution):
```bash
python3 -m venv /tmp/osmenv
source /tmp/osmenv/bin/activate
pip install Pillow
```

**Run**:
```bash
source /tmp/osmenv/bin/activate
python3 mod/references/scripts/osm_to_png.py \
  mod/references/congreso.osm \
  mod/references/congreso-osm-preview.png
```

**What the script does** (saved at `mod/references/scripts/osm_to_png.py`):
- parses the OSM XML and builds a node id → (lat, lon) table
- equirectangular projection with longitude corrected by `cos(latitude)` so the Buenos Aires grid stays square
- fills `building=*` polygons in light gray
- fills `leisure=park|garden` and `landuse=grass` polygons in pale green (Plaza del Congreso renders cleanly)
- strokes `highway=*` lines with widths proportional to the road class (primary avenues thicker than `service`/`footway`)
- adds a red bbox border and a 100 m scale bar in the bottom-left corner

**Output**: 2560 × 2221 px PNG, ~52 KB, ~4 px/m. The image was verified visually: the street grid is correct, the rounded west end of Plaza del Congreso is clearly readable, Av. Rivadavia / Av. Hipólito Yrigoyen cut through as heavier strokes, and the Congreso / Molino buildings sit inside the gray footprint cluster.

**Pros**: zero native deps, works on any Mac, deterministic, version-controllable, easy to restyle (change colors/weights by editing a dict), no network after the initial OSM download.
**Cons**: no automatic labels, no relation multipolygon handling (the Congreso itself is usually mapped as a simple way — fine here; complex holes in buildings are ignored).

### 2. osmnx (Python) — runner-up

Pulls from Overpass internally, gives you a proper GeoDataFrame and a `plot_graph_folium` / `plot_figure_ground` that produces similar maps with one call. Good if you later want routing graphs, isochrones, or to programmatically reproject.

**Install**:
```bash
python3 -m venv /tmp/osmenv && source /tmp/osmenv/bin/activate
pip install osmnx matplotlib
```

**Script**:
```python
import osmnx as ox
import matplotlib.pyplot as plt

bbox = (-34.6075, -34.6125, -58.3890, -58.3960)  # north, south, east, west
G = ox.graph_from_bbox(*bbox, network_type='all', simplify=False)
buildings = ox.features_from_bbox(*bbox, tags={'building': True})
parks = ox.features_from_bbox(*bbox, tags={'leisure': ['park','garden']})

fig, ax = plt.subplots(figsize=(16, 14), dpi=200)
parks.plot(ax=ax, color='#e8f5e0', edgecolor='#96b488')
buildings.plot(ax=ax, color='#dcdcdc', edgecolor='#555', linewidth=0.4)
ox.plot_graph(G, ax=ax, node_size=0, edge_color='#222',
              edge_linewidth=1.2, show=False, close=False, bgcolor='white')
ax.set_axis_off()
plt.savefig('mod/references/congreso-osm-preview.png',
            dpi=200, bbox_inches='tight', pad_inches=0)
```

**Why not #1**: on Python 3.14 (the system Python on this machine) osmnx drags in `geopandas` → `shapely` → `pyproj` → `fiona` → GDAL, which can be flaky to wheel-install on fresh macOS Python versions. If you already have a working `conda` env with GIS tools it is a fine choice, but for a one-off image the pure-Python path is faster to set up and matches the quality needed for tracing.

### 3. Fallback — screenshot + JOSM / Maperitive / QGIS (GUI tools)

Short version of each, for when a prettier cartographic style matters more than reproducibility:

- **openstreetmap.org screenshot** (lowest effort, no install): open <https://www.openstreetmap.org/#map=17/-34.6100/-58.3925>, frame the bbox, take a `Cmd+Shift+4` screenshot. Quality fine for rough tracing; scale is approximate, and you will need to manually line up landmarks.
- **JOSM** (Java, runs on Mac via `brew install --cask josm` or download from <https://josm.openstreetmap.de/>; requires Java 17+): File → Open → `congreso.osm`, then File → Export map image (or the MapPaintStyles + screenshot). Gives you every map-style feature OSM editors use, but interactive-only — you cannot batch this.
- **Maperitive**: Windows-only (.NET), last updated ~2018. **Not recommended for Mac** — would need Wine or a VM. Skip.
- **QGIS** (`brew install --cask qgis`, ~2 GB install): Layer → Add Vector Layer → `congreso.osm`; style highways/buildings; Project → Import/Export → Export Map to Image. Overkill for this task but the right tool if the Doom project ever needs vector layers, georeferenced overlays, or CRS conversions.
- **Mapnik + python-mapnik**: beautiful output, but `pip install mapnik` on macOS means building against Homebrew mapnik and fighting C++ bindings. Not worth it for one PNG.

## Proof of concept

**PNG generated**: `/Users/danielaregert/DevProjects/doom-congreso/mod/references/congreso-osm-preview.png` (2560 × 2221 px, ~52 KB)

**Renderer script**: `/Users/danielaregert/DevProjects/doom-congreso/mod/references/scripts/osm_to_png.py`

**Commands to reproduce**:
```bash
cd /Users/danielaregert/DevProjects/doom-congreso
python3 -m venv /tmp/osmenv
source /tmp/osmenv/bin/activate
pip install Pillow
python3 mod/references/scripts/osm_to_png.py
```

**Verified visually**: Plaza del Congreso reads as a rounded green polygon on the east half of the image; the characteristic diagonal of Av. Rivadavia / Av. Hipólito Yrigoyen meeting Av. Callao is correct; dense building footprints surround the plaza on all four sides; 100 m scale bar prints in the lower-left for sanity-checking.

## Scale math for Doom

### OSM (meters) → Doom map units

The Doom engine uses abstract "map units." The community-standard ratio for walkable indoor/outdoor spaces in boom/zdoom/gzdoom-era mods is:

> **1 meter ≈ 32 Doom map units**

Rationale: Doom's `PLAYRUNH` height is 56 units (a crouching/running eye) and the player is 41 units wide; the traditional `DOOMGUY_HEIGHT ≈ 56` unit figure has been reverse-fitted to a ~1.75 m human, yielding ~32 u/m. This is the ratio used by most "real-world recreation" WADs (MyHouse.wad, real-city maps, etc.).

### Concrete numbers for this bbox

| Real-world | Meters | Doom units @ 32 u/m |
|---|---:|---:|
| BBox width (E–W)  | 641 | **20,512** |
| BBox height (N–S) | 557 | **17,824** |
| Typical CABA street block (~100 m) | 100 | **3,200** |
| Av. Callao road width (~30 m inc. sidewalks) | 30 | **960** |
| Palacio del Congreso footprint (~100 × 80 m) | 100 × 80 | **3,200 × 2,560** |
| Confitería del Molino corner (~25 m facade) | 25 | **800** |
| Player width (41 u) | ~1.28 | 41 |
| Player eye height running (56 u) | ~1.75 | 56 |

### Map-editor import hint (Ultimate Doom Builder, Eureka, Slade)

Most editors let you set a background image with an origin point and a pixels-per-map-unit scale. Given the PNG is 2560 px wide and the bbox is 20,512 map units wide at 32 u/m:

> **image scale = 20,512 map units / 2,560 px = 8.0 map units per pixel**

So in UDB set "Background image scale" to **8.0** (or equivalently 0.125 px/mu) and place the image origin at whatever Doom-space coordinate you want the SW bbox corner to land (e.g. `(0, 0)` if you want a clean origin). Tracing a 100 m block then covers exactly 400 px of background = 3,200 map units.

### If 32 u/m feels cramped

Some Doom real-world projects use **48 u/m** or **64 u/m** to give player movement and weapon ranges more breathing room in tight urban grids. At 64 u/m the whole bbox becomes ~41k × 35k units — still comfortably inside Doom's signed-16-bit coordinate limits (±32,767 per axis requires keeping the map centered on origin). **Recommended**: start at **32 u/m**. If it feels too cramped after a first playtest of the plaza, rescale by 2× to 64 u/m; the background-image scale simply doubles to 16 map units/px.

## Sources

- OSM API 0.6 `/map` endpoint: <https://wiki.openstreetmap.org/wiki/API_v0.6#Retrieving_map_data_by_bounding_box:_GET_/api/0.6/map>
- Overpass API fallback: <https://wiki.openstreetmap.org/wiki/Overpass_API>
- JOSM download page: <https://josm.openstreetmap.de/>
- osmnx docs: <https://osmnx.readthedocs.io/>
- Maperitive (archived): <http://maperitive.net/>
- QGIS: <https://qgis.org/>
- Doom map unit conventions (Doom Wiki, "Map unit"): <https://doomwiki.org/wiki/Map_unit>
- "1 meter ≈ 32 map units" convention discussions: Doomworld forums real-world recreation threads (e.g. MyHouse.wad scale analysis)
- Buenos Aires manzana standard block size (100 m × 100 m / 130 × 130 varas): CABA urban planning references
