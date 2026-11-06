#!/usr/bin/env python3
"""Makes the drought version of the Tiny Town sheet.

The town sheet is drawn lush: bright green grass, green trees. This swaps
its two greens for straw and dusty brown, so grass, trees and bushes read
as parched, and swaps the blue water in the well tile (column 8, row 8)
for a dark pit. The original sheet stays as the 'green' version, for the
one lawn that is still watered.

Usage: tools/make_dry_sheet.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib  # noqa: E402

ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "art", "kenney_tiny_town")
TILE = 16

# Everywhere on the sheet: Endesga greens to straw and dusty brown.
SHEET_MAP = {
    (0x63, 0xC7, 0x4D): (0xEA, 0xD4, 0xAA),
    (0x3E, 0x89, 0x48): (0xC2, 0x85, 0x69),
}
# Only inside the well tile: water to an empty dark shaft.
WELL_TILE = (8, 8)
WELL_MAP = {
    (0x00, 0x99, 0xDB): (0x18, 0x14, 0x25),
    (0x2C, 0xE8, 0xF5): (0x3A, 0x44, 0x66),
}


def swap(line: bytearray, x0: int, x1: int, mapping: dict) -> None:
    for x in range(x0, x1):
        key = tuple(line[x * 4:x * 4 + 3])
        if line[x * 4 + 3] and key in mapping:
            line[x * 4:x * 4 + 3] = bytes(mapping[key])


def main() -> None:
    w, h, rows = pnglib.read_any(os.path.join(ART, "tilemap_endesga.png"))
    for y, line in enumerate(rows):
        swap(line, 0, w, SHEET_MAP)
        if WELL_TILE[1] * TILE <= y < (WELL_TILE[1] + 1) * TILE:
            swap(line, WELL_TILE[0] * TILE, (WELL_TILE[0] + 1) * TILE, WELL_MAP)
    pnglib.write_png(os.path.join(ART, "tilemap_dry.png"), w, h, rows)
    print("wrote tilemap_dry.png")


if __name__ == "__main__":
    main()
