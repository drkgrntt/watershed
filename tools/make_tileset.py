#!/usr/bin/env python3
"""Writes assets/art/tilesets/town_tileset.tres.

A TileSet is the palette a TileMapLayer paints from: which image regions are
tiles, and which of them block movement. Hand-writing 160-odd tile entries is
error-prone, so this generates them. Edit the SOLID_* rules below and rerun.

Sources:
  0  Tiny Town sheet (12 x 11 tiles, no gaps)
  1  Water sheet (5 x 6 tiles, no gaps, last row's first two tiles are empty)
  2  Tiny Town, drought version (same layout as 0; see make_dry_sheet.py)
  3  Church extras: spire, belfry, tower base, gravestones (3 x 2; see make_church_tiles.py)
"""
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "art", "tilesets", "town_tileset.tres")
SQUARE = "PackedVector2Array(-8, -8, 8, -8, 8, 8, -8, 8)"


# Tall trees are two tiles: a canopy on top of a trunk. Only the trunk blocks,
# so you can walk behind a tree and be covered by its canopy.
TALL_TREE_CANOPIES = ((3, 0), (4, 0))


def town_solid(col: int, row: int) -> bool:
    if (col, row) in TALL_TREE_CANOPIES:
        return False
    if 3 <= col <= 11 and row <= 2:        # trees, bushes, mushrooms
        return True
    if col <= 7 and 4 <= row <= 7:         # building roofs, walls, doors
        return True
    if 8 <= col <= 11 and 3 <= row <= 6:   # fences and the signpost
        return True
    if 3 <= col <= 7 and row >= 8:         # castle wall pieces and the gate
        return True
    if col == 8 and 7 <= row <= 8:         # the well (roof and basin)
        return True
    if col in (10, 11) and row == 10:      # barrels
        return True
    return False


def town_sort_origin(col: int, row: int) -> int:
    # A canopy sorts as if it stood at its trunk's base: one tile lower.
    return 16 if (col, row) in TALL_TREE_CANOPIES else 0


def water_solid(col: int, row: int) -> bool:
    return True


def source(sid: str, cols: int, rows: int, solid, skip=(), sort_origin=None) -> str:
    lines = [f'[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_{sid}"]',
             f'texture = ExtResource("{sid}_tex")']
    for row in range(rows):
        for col in range(cols):
            if (col, row) in skip:
                continue
            lines.append(f"{col}:{row}/0 = 0")
            if sort_origin is not None and sort_origin(col, row):
                lines.append(f"{col}:{row}/0/y_sort_origin = {sort_origin(col, row)}")
            if solid(col, row):
                lines.append(f"{col}:{row}/0/physics_layer_0/polygon_0/points = {SQUARE}")
    return "\n".join(lines)


def main() -> None:
    text = "\n".join([
        '[gd_resource type="TileSet" load_steps=8 format=3]',
        "",
        '[ext_resource type="Texture2D" path="res://assets/art/kenney_tiny_town/tilemap_endesga.png" id="town_tex"]',
        '[ext_resource type="Texture2D" path="res://assets/art/kenney_roguelike_water/water_endesga.png" id="water_tex"]',
        '[ext_resource type="Texture2D" path="res://assets/art/kenney_tiny_town/tilemap_dry.png" id="dry_tex"]',
        '[ext_resource type="Texture2D" path="res://assets/art/stand_in/church_tiles.png" id="church_tex"]',
        "",
        source("town", 12, 11, town_solid, sort_origin=town_sort_origin),
        "",
        source("water", 5, 6, water_solid, skip=((0, 5), (1, 5))),
        "",
        source("dry", 12, 11, town_solid, sort_origin=town_sort_origin),
        "",
        source("church", 3, 2, lambda c, r: True, skip=((2, 1),)),
        "",
        "[resource]",
        "tile_size = Vector2i(16, 16)",
        "physics_layer_0/collision_layer = 1",
        "physics_layer_0/collision_mask = 0",
        'sources/0 = SubResource("TileSetAtlasSource_town")',
        'sources/1 = SubResource("TileSetAtlasSource_water")',
        'sources/2 = SubResource("TileSetAtlasSource_dry")',
        'sources/3 = SubResource("TileSetAtlasSource_church")',
        "",
    ])
    with open(OUT, "w") as f:
        f.write(text)
    print("wrote", os.path.normpath(OUT))


if __name__ == "__main__":
    main()
