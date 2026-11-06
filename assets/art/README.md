# Art

Stand-in art only. Everything here is CC0 and can be replaced.

- `kenney_tiny_town/`, `kenney_tiny_dungeon/`: Kenney (kenney.nl), CC0. `tilemap_packed.png` is the sheet to use: 16x16 tiles, 12 columns by 11 rows, no spacing. Tile number = row * 12 + column. Each folder keeps its original `License.txt` and `Tilesheet.txt`.
- `tilemap_endesga.png` in each folder is the same sheet recoloured to the project palette by `tools/recolor_to_palette.py`. Use these in the game. Rerun the script if the palette changes.
- `kenney_roguelike_water/water_endesga.png`: water only, cut out of Kenney's Roguelike RPG pack (CC0, licence kept) by `tools/extract_water.py` and recoloured to the palette. Packed 16x16, 5 columns by 6 rows, tile number = row * 5 + column:
  - columns 0-1, rows 0-4: plain water, with a buoy and a stepping stone that span tile corners
  - columns 2-4, rows 0-2: a 3x3 pond with a grass shore (corners, edges, centre)
  - columns 2-4, rows 3-5: a 3x3 pond with a stone rim
  The original sheet is not kept; the rest of that pack's art is not used.
- `kenney_tiny_town/tilemap_dry.png`: the town sheet with its greens swapped for straw and dusty brown (grass, trees, bushes), and the well's water at column 8, row 8 swapped for a dark shaft. Made by `tools/make_dry_sheet.py`. The green sheet is kept for the one lawn that is still watered.
