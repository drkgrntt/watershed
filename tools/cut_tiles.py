#!/usr/bin/env python3
"""Cuts the single-tile images the stand-in rooms tile across floors, walls
and props. Reads the recoloured Kenney sheets and writes small PNGs to
assets/art/stand_in/. Godot's tiled TextureRect needs a plain texture;
an atlas region won't tile reliably.

Each entry is a list of rows; each row is a list of (column, row) tiles
from the named sheet, joined left to right.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "art")
DUNGEON = "kenney_tiny_dungeon/tilemap_endesga.png"
OUT = {
    "floor_sand": (DUNGEON, [[(0, 4)]]),
    "wall_brick": (DUNGEON, [[(4, 3)]]),
    "crate": (DUNGEON, [[(3, 5)]]),
    "plank": (DUNGEON, [[(7, 6), (8, 6), (7, 6)]]),
}
TILE = 16


def main() -> None:
    os.makedirs(os.path.join(ROOT, "stand_in"), exist_ok=True)
    for name, (sheet, layout) in OUT.items():
        w, h, rows = pnglib.read_any(os.path.join(ROOT, sheet))
        out = []
        for tile_row in layout:
            for y in range(TILE):
                line = bytearray()
                for col, row in tile_row:
                    sy = row * TILE + y
                    line += bytes(rows[sy][col * TILE * 4:(col + 1) * TILE * 4])
                out.append(line)
        width = len(layout[0]) * TILE
        pnglib.write_png(os.path.join(ROOT, "stand_in", name + ".png"), width, len(out), out)
        print(name, width, len(out))


if __name__ == "__main__":
    main()
