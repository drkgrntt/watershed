#!/usr/bin/env python3
"""Draws the few tiles the Kenney sheets don't have for the church, in
Endesga colours, and writes assets/art/stand_in/church_tiles.png (3 x 2 tiles).

  row 0: spire with a cross, belfry with a bell, tower base (stack them, top to bottom)
  row 1: gravestone, wooden grave cross, (empty)

Each tile is a few filled shapes; the dark outline is added around them so
they match the Kenney tiles. Edit the shapes and rerun.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib  # noqa: E402

HEX = {
    "K": "3e2731", "D": "5a6988", "G": "8b9bb4", "L": "c0cbdc",
    "B": "b86f50", "T": "e4a672", "M": "733e39", "C": "ead4aa", "O": "feae34",
}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "art", "stand_in", "church_tiles.png")


def rgba(key: str) -> bytes:
    h = HEX[key]
    return bytes((int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255))


class Tile:
    def __init__(self) -> None:
        self.px: dict = {}

    def rect(self, x0: int, y0: int, x1: int, y1: int, key: str) -> None:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.px[(x, y)] = key

    def outlined(self) -> dict:
        """Adds a dark ring around the shapes, inside the tile only, so a
        shape that runs off the edge continues cleanly into the next tile."""
        out = dict(self.px)
        for (x, y) in self.px:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (x + dx, y + dy)
                if 0 <= n[0] < 16 and 0 <= n[1] < 16 and n not in out:
                    out[n] = "K"
        return out


def spire() -> Tile:
    t = Tile()
    t.rect(7, 1, 8, 8, "C")          # cross, upright
    t.rect(5, 3, 10, 4, "C")         # cross, arms
    for i, (a, b) in enumerate(((7, 8), (6, 9), (5, 10), (4, 11))):
        for y in (9 + i * 2, 10 + i * 2):
            if y > 15:
                continue
            mid = (a + b) // 2
            t.rect(a, y, mid, y, "G")
            t.rect(mid + 1, y, b, y, "D")
    return t


def belfry() -> Tile:
    t = Tile()
    t.rect(4, 0, 11, 0, "D")         # the spire sits on this lip
    t.rect(2, 1, 13, 2, "D")         # cornice
    t.rect(3, 3, 12, 15, "G")
    t.rect(3, 3, 3, 15, "L")         # lit edge
    t.rect(12, 3, 12, 15, "D")       # shaded edge
    t.rect(6, 5, 9, 12, "K")         # the opening
    t.rect(7, 4, 8, 4, "K")
    t.rect(7, 8, 8, 11, "O")         # the bell
    t.rect(7, 12, 8, 12, "M")
    return t


def tower_base() -> Tile:
    t = Tile()
    t.rect(3, 0, 12, 15, "G")
    t.rect(3, 0, 3, 15, "L")
    t.rect(12, 0, 12, 15, "D")
    for y in (4, 8, 12):             # courses of stone
        t.rect(4, y, 11, y, "D")
    t.rect(7, 5, 8, 7, "K")          # a slit window
    return t


def gravestone() -> Tile:
    t = Tile()
    t.rect(5, 4, 10, 14, "L")
    t.rect(6, 3, 9, 3, "L")
    t.rect(10, 4, 10, 14, "G")
    t.rect(7, 5, 8, 9, "D")          # a cross cut into the stone
    t.rect(6, 7, 9, 7, "D")
    t.rect(7, 5, 8, 5, "G")
    t.rect(7, 6, 8, 6, "D")
    return t


def grave_cross() -> Tile:
    t = Tile()
    t.rect(7, 3, 8, 14, "B")
    t.rect(4, 6, 11, 7, "B")
    t.rect(7, 3, 7, 14, "T")
    t.rect(4, 6, 11, 6, "T")
    return t


def main() -> None:
    tiles = [[spire(), belfry(), tower_base()], [gravestone(), grave_cross(), Tile()]]
    w, h = 48, 32
    rows = [bytearray(w * 4) for _ in range(h)]
    for ty, row in enumerate(tiles):
        for tx, tile in enumerate(row):
            for (x, y), key in tile.outlined().items():
                o = (tx * 16 + x) * 4
                rows[ty * 16 + y][o:o + 4] = rgba(key)
    pnglib.write_png(OUT, w, h, rows)
    print("wrote", os.path.normpath(OUT))


if __name__ == "__main__":
    main()
