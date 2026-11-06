#!/usr/bin/env python3
"""The stewards' hill: screen (1, -1), tile columns 40-79, rows -21 to -1.

Where the town's water is kept and counted. A ledger office (Abby's), the
rose garden Mr. Weller waters every evening with Mary's gravestone in it, a
pond fed from the dam, and a gate on the way to the dam road. It is the
greenest place in town on purpose: the stewards' water goes here first.

Hand-built like screens 2 and 3. tools/town_plan.py includes it in the whole
town; `python3 tools/town_plan.py` also writes tools/paint_town_hill.gd.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import town_example_layout as L  # noqa: E402

OX, OY = 40, -21
SOURCES = (
    (60.0, -10.0, 13.0),   # the middle of the hill
    (45.0, -16.0, 6.0),    # the pond
    (68.0, -16.0, 7.0),    # the rose garden
)


def path(ground: dict, x0: int, y0: int, x1: int, y1: int) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            L.put(ground, x, y, L.DRY, L.DIRT_MID)


def fence_row(props: dict, x0: int, x1: int, y: int, gap: tuple = ()) -> None:
    for x in range(x0, x1 + 1):
        if x in gap:
            continue
        L.put(props, x, y, L.GREEN, L.FENCE_L if x == x0 else L.FENCE_R if x == x1 else L.FENCE_M)


def build_hill() -> tuple:
    """Returns (ground, props, water)."""
    L.water_sources = SOURCES
    g, p, w = {}, {}, {}
    rng = random.Random(31)
    for y in range(OY, OY + L.H):
        for x in range(OX, OX + 40):
            green = L.is_green(x, y)
            roll = rng.random()
            tile = L.FLOWER if green and roll < 0.05 else L.TUFT if roll < 0.2 else L.GRASS
            L.put(g, x, y, L.src(x, y), tile)

    # Paths: up from the square, east along the hill toward the dam road, and
    # short spurs to the office door and the garden gate.
    path(g, 50, -11, 51, -1)
    path(g, 50, -12, 79, -11)
    path(g, 56, -15, 57, -13)
    path(g, 67, -13, 68, -13)

    # The ledger office: a wide red-roofed building, door facing the path.
    L.wide_house(54, -18, 5, p, red=True)
    L.put(p, 53, -16, L.DRY, L.BARREL)
    L.put(p, 59, -14, L.DRY, L.SIGN)

    # The rose garden: fenced, with a gate on the path side, and Mary's stone.
    fence_row(p, 63, 72, -19)
    fence_row(p, 63, 72, -14, gap=(67, 68))
    for y in (-18, -17, -16, -15):
        L.put(p, 63, y, L.GREEN, (11, 3))
        L.put(p, 72, y, L.GREEN, (11, 3))
    for y in range(-18, -14):
        for x in range(64, 72):
            if rng.random() < 0.55:
                L.put(g, x, y, L.GREEN, L.FLOWER)
    for x, y in ((64, -18), (65, -18), (66, -18), (69, -18), (70, -18), (71, -18),
                 (64, -15), (71, -15), (71, -16)):
        L.put(p, x, y, L.GREEN, L.BUSH)
    L.put(p, 67, -17, L.CHURCH, (0, 1))

    # The pond the dam's water arrives in.
    for dy in range(3):
        for dx in range(3):
            L.put(w, 44 + dx, -17 + dy, L.WATER, (2 + dx, dy))

    # A gate on the way to the dam road: fence with the path left open, two
    # barrels and a sign. Nobody guards it yet.
    for y in range(-17, -5):
        if y not in (-12, -11):
            L.put(p, 75, y, L.DRY, (11, 3))
    L.put(p, 74, -13, L.DRY, L.BARREL)
    L.put(p, 74, -10, L.DRY, L.BARREL)
    L.put(p, 73, -13, L.DRY, L.SIGN)

    # Trees close only the outer (north) edge; strays fill the rest.
    for x in range(OX, OX + 40):
        tree = L.TREE_TALL_ORANGE if x % 5 == 2 else L.TREE_TALL
        L.put(p, x, OY, L.src(x, OY), tree[0])
        L.put(p, x, OY + 1, L.src(x, OY + 1), tree[1])
    for x, y in ((46, -6), (43, -9), (47, -13), (42, -18), (48, -4), (62, -5), (66, -7), (70, -8),
                 (77, -7), (78, -15), (76, -18), (45, -8), (60, -17)):
        if (x, y) not in p and (x, y) not in w:
            L.put(p, x, y, L.src(x, y), L.TREE_SMALL)
    for x, y in ((61, -7), (65, -9), (53, -9), (49, -16), (41, -12)):
        if (x, y) not in p:
            L.put(p, x, y, L.src(x, y), L.BUSH)
    L.water_sources = L.WATER_SOURCES
    return g, p, w
