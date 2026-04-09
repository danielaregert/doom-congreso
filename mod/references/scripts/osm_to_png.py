#!/usr/bin/env python3
"""
Minimal OSM -> PNG tracer-background renderer.
Reads an OSM XML file, projects nodes to a simple equirectangular pixel grid,
and draws highways + building footprints. Output is a crisp black/white PNG
intended to be loaded as a reference image in a Doom map editor.
"""
import xml.etree.ElementTree as ET
import math
import sys
from PIL import Image, ImageDraw, ImageFont

OSM_PATH = sys.argv[1] if len(sys.argv) > 1 else '/Users/danielaregert/DevProjects/doom-congreso/mod/references/congreso.osm'
OUT_PATH = sys.argv[2] if len(sys.argv) > 2 else '/Users/danielaregert/DevProjects/doom-congreso/mod/references/congreso-osm-preview.png'

# Bounding box (must match the download)
MINLAT, MAXLAT = -34.6125, -34.6075
MINLON, MAXLON = -58.3960, -58.3890

# Target image: high-res so it's easily traceable.
# Bbox is ~555m N-S x ~640m E-W at this latitude, so ~4px/m at 2560px wide.
IMG_W = 2560
# Pixel size from lat aspect ratio (account for lon compression by cos(lat))
lat_mid = (MINLAT + MAXLAT) / 2
meters_per_deg_lat = 111320.0
meters_per_deg_lon = 111320.0 * math.cos(math.radians(lat_mid))
width_m  = (MAXLON - MINLON) * meters_per_deg_lon
height_m = (MAXLAT - MINLAT) * meters_per_deg_lat
IMG_H = int(IMG_W * height_m / width_m)
print(f'bbox size: {width_m:.1f} m x {height_m:.1f} m  ->  {IMG_W} x {IMG_H} px')
print(f'scale: {IMG_W / width_m:.2f} px/m')

def project(lat, lon):
    x = (lon - MINLON) / (MAXLON - MINLON) * IMG_W
    y = (MAXLAT - lat) / (MAXLAT - MINLAT) * IMG_H
    return (x, y)

print('parsing OSM...')
tree = ET.parse(OSM_PATH)
root = tree.getroot()

nodes = {}
for n in root.findall('node'):
    nodes[n.get('id')] = (float(n.get('lat')), float(n.get('lon')))

ways = []
for w in root.findall('way'):
    tags = {t.get('k'): t.get('v') for t in w.findall('tag')}
    nds = [nd.get('ref') for nd in w.findall('nd')]
    coords = [nodes[ref] for ref in nds if ref in nodes]
    if coords:
        ways.append((tags, coords))

print(f'{len(nodes)} nodes, {len(ways)} ways')

# Render
img = Image.new('RGB', (IMG_W, IMG_H), 'white')
draw = ImageDraw.Draw(img)

HIGHWAY_WIDTHS = {
    'motorway': 18, 'trunk': 16, 'primary': 14, 'secondary': 12,
    'tertiary': 10, 'residential': 8, 'unclassified': 8,
    'service': 5, 'pedestrian': 6, 'footway': 3, 'path': 2,
    'cycleway': 3, 'living_street': 7, 'steps': 3,
}

def pts(coords):
    return [project(lat, lon) for lat, lon in coords]

# 1) Buildings (light gray fill, dark outline)
for tags, coords in ways:
    if 'building' in tags:
        p = pts(coords)
        if len(p) >= 3:
            draw.polygon(p, fill=(220, 220, 220), outline=(80, 80, 80))

# 2) Parks / plaza areas
for tags, coords in ways:
    if tags.get('leisure') in ('park', 'garden') or tags.get('landuse') in ('grass','recreation_ground'):
        p = pts(coords)
        if len(p) >= 3:
            draw.polygon(p, fill=(235, 245, 230), outline=(150, 180, 140))

# 3) Highways (streets)
for tags, coords in ways:
    hw = tags.get('highway')
    if not hw:
        continue
    p = pts(coords)
    if len(p) < 2:
        continue
    w = HIGHWAY_WIDTHS.get(hw, 4)
    draw.line(p, fill=(40, 40, 40), width=w, joint='curve')

# 4) Crosshair + border for orientation
draw.rectangle([(0, 0), (IMG_W - 1, IMG_H - 1)], outline=(200, 0, 0), width=3)

# 5) Scale bar (100m)
scale_px = int(100 * IMG_W / width_m)
x0, y0 = 40, IMG_H - 60
draw.rectangle([(x0, y0), (x0 + scale_px, y0 + 12)], fill='black')
try:
    font = ImageFont.load_default()
    draw.text((x0, y0 - 20), '100 m', fill='black', font=font)
except Exception:
    pass

img.save(OUT_PATH, 'PNG', optimize=True)
print(f'wrote {OUT_PATH}')
