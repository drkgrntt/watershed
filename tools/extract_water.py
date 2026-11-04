#!/usr/bin/env python3
"""Cuts the water tiles out of Kenney's Roguelike RPG sheet and recolours
them to the project palette. Output is a packed 16x16 sheet, no gaps.

Source block: columns 0 to 4, rows 0 to 5 of the 17px-pitch sheet.
  cols 0-1, rows 0-4: plain water (two markers: a buoy and a stone)
  cols 2-4, rows 0-2: pond with a grass shore (3x3: corners, edges, centre)
  cols 2-4, rows 3-5: pond with a stone rim (3x3)

Usage: tools/extract_water.py roguelikeSheet_transparent.png out.png
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib  # noqa: E402
from recolor_to_palette import nearest  # noqa: E402


# The nearest-colour match turned the soft teal water into hard bright cyan.
# Water is deliberately mapped by hand: base water to the palette's blue, the
# light ripples and wet shore edge to its cyan.
OVERRIDES: dict = {
    (0x63, 0xC5, 0xCF): (0x00, 0x99, 0xDB),
    (0x8E, 0xD4, 0xDB): (0x2C, 0xE8, 0xF5),
}


def main(src: str, dst: str) -> None:
    w, h, rows = pnglib.read_png(src)
    w, h, tiles = pnglib.crop_tiles(rows, 0, 0, 5, 6)
    cache: dict = {}
    for line in tiles:
        for x in range(0, len(line), 4):
            if line[x + 3] == 0:
                continue
            key = tuple(line[x:x + 3])
            if key not in cache:
                cache[key] = OVERRIDES.get(key) or nearest(key)
            line[x:x + 3] = bytes(cache[key])
    pnglib.write_png(dst, w, h, tiles)
    print(len(cache), "distinct colours recoloured")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
