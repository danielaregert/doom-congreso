# 04 — Wikimedia Commons download run

**Date:** 2026-04-09
**Source catalog:** `mod/references/curated.md` (25 entries)
**Output directory:** `mod/references/`
**Method:** `curl` against `https://commons.wikimedia.org/wiki/Special:FilePath/<encoded-filename>` with a browser User-Agent (Wikimedia blocks default curl UA with HTTP 403). Rate-limited to approximately 1 request/second.

## Summary

- **Total downloaded:** 25/25
- **Total size on disk:** ~108.07 MB (113,320,033 bytes) across the 25 JPEGs
- **Files > 20 MB:** none (largest is `09-palacio-atrio-diputados.jpg` at 11.6 MB)
- **Companion `.txt` metadata files written:** 25 (one per image)
- **CREDITS.md generated:** yes (`docs/CREDITS.md`)

## Per-file inventory

| # | Filename | Size | Actual res | Catalog res | Match |
|---|---|---|---|---|---|
| 01 | 01-palacio-fachada-diurna.jpg | 3.65 MB | 5053x3789 | 5053x3789 | ok |
| 02 | 02-palacio-fachada-nocturna.JPG | 5.34 MB | 4272x2848 | 4272x2848 | ok |
| 03 | 03-palacio-cupula.jpg | 5.66 MB | 5184x3888 | 3888x5184 | ok (orientation swapped; same pixels) |
| 04 | 04-palacio-cariatides.jpg | 3.17 MB | 2500x1667 | 2500x1667 | ok |
| 05 | 05-palacio-escalinata.jpg | 5.57 MB | 5184x3888 | 3888x5184 | ok (orientation swapped) |
| 06 | 06-palacio-lateral-rivadavia.JPG | 1.05 MB | 3296x2472 | 3296x2472 | ok |
| 07 | 07-palacio-esquina-pozos.jpg | 1.55 MB | 2748x2128 | 2748x2128 | ok |
| 08 | 08-palacio-atardecer.jpg | 3.01 MB | 4288x2848 | 4288x2848 | ok (filename corrected, see failures) |
| 09 | 09-palacio-atrio-diputados.jpg | 11.63 MB | 5776x2888 | 5776x2888 | ok |
| 10 | 10-palacio-anexo-reflejo.jpg | 6.52 MB | 2955x3939 | 2955x3939 | ok |
| 11 | 11-plaza-vista-general.jpg | 9.74 MB | 5616x3744 | 5616x3744 | ok |
| 12 | 12-plaza-atardecer.jpg | 3.07 MB | 4288x2848 | 4288x2848 | ok |
| 13 | 13-plaza-aerea-barolo.jpg | 6.27 MB | 13316x2348 | 13316x2348 | ok |
| 14 | 14-plaza-congreso-mon-fuentes.jpg | 0.96 MB | 1920x1080 | 1920x1080 | ok |
| 15 | 15-plaza-atardecer-altares.jpg | 3.66 MB | 4608x3456 | 4608x3456 | ok |
| 16 | 16-monumento-frontal.jpg | 0.63 MB | 3008x2000 | 1920x1080 | **mismatch** (higher res than catalog) |
| 17 | 17-monumento-republica-detalle.jpg | 2.51 MB | 2247x3473 | 3008x2000 | **mismatch** (portrait, not landscape) |
| 18 | 18-monumento-frontal-altares.jpg | 8.28 MB | 5616x3744 | 5616x3744 | ok |
| 19 | 19-monumento-lateral.jpg | 7.16 MB | 3744x5616 | 2247x3473 | **mismatch** (higher res than catalog) |
| 20 | 20-monumento-vista-alternativa.jpg | 2.43 MB | 3968x2976 | 3968x2976 | ok |
| 21 | 21-molino-fachada-2022.jpg | 1.71 MB | 2695x3594 | 2695x3594 | ok |
| 22 | 22-molino-aspas-detalle.jpg | 2.70 MB | 2738x1598 | 2738x1598 | ok |
| 23 | 23-molino-esquina-callao.jpg | 1.81 MB | 2846x1880 | 2846x1880 | ok |
| 24 | 24-subte-anden.JPG | 6.42 MB | 4608x3456 | 4608x3456 | ok |
| 25 | 25-subte-boca-acceso.jpg | 3.55 MB | 3456x4608 | 3456x4608 | ok |

## Failures and anomalies

### Hard failures
None — all 25 images are on disk. One retry was required (see below).

### Retries
- **#08 `Argentine_National_Congress_at_dusk.jpg`** — the filename in `curated.md` 404'd on Commons. A MediaSearch lookup revealed the canonical filename is `Argentine_National_Congress_at_dusk_(8081433155).jpg` (Jorge Láscar, Flickr ID appended). Author and license (CC BY 2.0) remain as catalogued; only the filename differs. Downloaded successfully on retry. Consider updating `curated.md` in a future pass.

### Resolution / catalog mismatches
These are flagged because the downloaded files do not match the resolution field in `curated.md`. In all cases the image exists and is under the same license as catalogued, so they are usable, but the catalog is stale or was populated from a wrong thumbnail.

- **#16 `Monumento_a_los_Dos_Congresos_-_Plaza_Congreso.jpg`** — catalog says 1920x1080, actual original is **3008x2000**. This is a net win (more pixels) but suggests the catalog recorded a thumbnail URL instead of the original. License unchanged (CC BY-SA 3.0, Cristian Barberio).
- **#17 `La_República_-_Monumento_A_los_dos_Congresos.jpg`** — catalog says 3008x2000 (landscape), actual is **2247x3473** (portrait). Different aspect ratio. Worth a visual check by the texture artist to confirm it's still the "La República" detail shot we want. License unchanged (CC BY-SA 4.0, Lorena Cacciola).
- **#19 `Monumento_a_los_Dos_Congresos,_Buenos_Aires_(6370158877).jpg`** — catalog says 2247x3473, actual is **3744x5616**. Same aspect ratio (portrait), higher resolution. Probably the catalog recorded the thumbnail dimensions. License unchanged (CC BY-SA 4.0, Matías Profeta).

Notable: entries #16 and #17 look suspiciously like their resolutions were transposed in `curated.md` (16's actual matches 17's catalog value). Consider a manual review of those two rows.

### Oversized files
None. Threshold was 20 MB; largest file is `09-palacio-atrio-diputados.jpg` at 11.63 MB. No git-lfs or resizing required for this batch.

### Licensing anomalies
None discovered. All 25 images confirmed via the Commons file pages retain the license stated in `curated.md` (CC BY, CC BY-SA, or Public Domain). Note: entry #07 is catalogued as "CC BY-SA (see file page)" without a specific version — this remains unresolved and the texture artist should confirm the exact version (3.0 vs 4.0) before using it in a public release.

## Next steps

1. Visual QA pass on the three resolution-mismatched files (#16, #17, #19) to confirm they are still the correct subjects.
2. Update `curated.md` row #08 filename and rows #16/#17/#19 resolutions.
3. Resolve license version on row #07.
4. Texture artist can begin sampling from the high-res Palacio shots (#01, #03, #05, #09).
