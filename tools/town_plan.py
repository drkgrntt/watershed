#!/usr/bin/env python3
"""The whole town as one plan: which screens exist, how they connect, and a
rough blockout of every screen that isn't hand-built yet.

Screens sit on a grid. Screen (sx, sy) covers tile columns sx*40 .. sx*40+39
and rows sy*21 .. sy*21+20, so the arrival screen is (0, 0), north is negative
y, and the camera's screen maths (x // 640, y // 336) agrees with it.

    (0,-1) mine road    (1,-1) stewards' hill   (2,-1) dam road
    (0, 0) arrival      (1, 0) square           (2, 0) church     (3, 0) shore, dock
                        (1, 1) fields           (2, 1) reservoir shore   (3, 1) reservoir

Writes tools/paint_town_blockout.gd, an EditorScript that paints the blockout
screens and opens the exits on the built ones. If given a path, also writes a
preview PNG of the whole town. To work on a screen: run this once, then paint
over that screen by hand or give it its own generator, as screens 1 to 3 have.
The blockout screens are meant to be replaced, so rerunning it erases them.

Usage: tools/town_plan.py [overview.png]
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib  # noqa: E402
import town_example_layout as L  # noqa: E402
import town_hill  # noqa: E402

H = L.H
SCREEN_W = 40

SCREENS = {
    (0, -1): ("Mine road", "blockout"),
    (1, -1): ("Stewards' hill", "built"),
    (2, -1): ("Dam road", "blockout"),
    (0, 0): ("Arrival", "built"),
    (1, 0): ("Square", "built"),
    (2, 0): ("Church", "built"),
    (3, 0): ("Shore and dock", "blockout"),
    (1, 1): ("Fields", "blockout"),
    (2, 1): ("Reservoir shore", "blockout"),
    (3, 1): ("Reservoir", "blockout"),
}

# North-south links: (upper screen, lower screen, the two tile columns, global).
NS_LINKS = (
    ((0, -1), (0, 0), (24, 25)),
    ((1, -1), (1, 0), (50, 51)),
    ((2, -1), (2, 0), (90, 91)),
    ((1, 0), (1, 1), (58, 59)),
    ((2, 0), (2, 1), (84, 85)),
)
# East-west links: (west screen, east screen, the tile rows, global).
EW_LINKS = (
    ((2, 0), (3, 0), (11, 12, 13)),
    ((1, -1), (2, -1), (-12, -11)),
    ((1, 1), (2, 1), (30, 31)),
)
# The reservoir, in global tile rectangles (x0, y0, x1, y1) inclusive. It lies
# south and east of town, and the green follows it.
WATER_RECTS = ((140, 3, 159, 41), (96, 26, 159, 41))
# Extra places the water is sent, so the green isn't only at the shore.
# How far from the water the ground is still green, in tiles (before wobble).
WATER_REACH = 13.0
GREEN_SOURCES = ((60.0, -10.0, 13.0), (60.0, 31.0, 14.0))


def origin(screen: tuple) -> tuple:
    return screen[0] * SCREEN_W, screen[1] * H


def in_water(x: int, y: int) -> bool:
    return any(x0 <= x <= x1 and y0 <= y <= y1 for x0, y0, x1, y1 in WATER_RECTS)


def water_distance(x: int, y: int) -> float:
    best = 999.0
    for x0, y0, x1, y1 in WATER_RECTS:
        dx = max(x0 - x, 0, x - x1)
        dy = max(y0 - y, 0, y - y1)
        best = min(best, (dx * dx + (dy * 1.3) ** 2) ** 0.5)
    return best


def near_water(x: int, y: int) -> bool:
    """Green reaches far from the water, with a wobbly edge so it reads as
    ground that gets wetter toward the shore, not a ring around it."""
    reach = WATER_REACH + 4.0 * math.sin(x * 0.31 + y * 0.17) + 3.0 * math.cos(y * 0.43 - x * 0.12)
    return water_distance(x, y) <= reach


def green_at(x: int, y: int) -> bool:
    if near_water(x, y):
        return True
    return any(((x - sx) ** 2 + ((y - sy) * 1.3) ** 2) ** 0.5 <= r for sx, sy, r in GREEN_SOURCES)


def tile_src(x: int, y: int) -> int:
    return L.GREEN if green_at(x, y) else L.DRY


def has_neighbour(screen: tuple, dx: int, dy: int) -> bool:
    return (screen[0] + dx, screen[1] + dy) in SCREENS


def gaps_for(screen: tuple) -> tuple:
    """Columns open in the top and bottom tree bands, rows open at the sides."""
    top, bottom, left, right = set(), set(), set(), set()
    for upper, lower, cols in NS_LINKS:
        if upper == screen:
            bottom.update(cols)
        if lower == screen:
            top.update(cols)
    for west, east, rows in EW_LINKS:
        if west == screen:
            right.update(rows)
        if east == screen:
            left.update(rows)
    return top, bottom, left, right


def water_cells(x0: int, y0: int, x1: int, y1: int) -> dict:
    cells = {}
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not in_water(x, y):
                continue
            col = 2 if not in_water(x - 1, y) else 4 if not in_water(x + 1, y) else 3
            row = 0 if not in_water(x, y - 1) else 2 if not in_water(x, y + 1) else 1
            # The pond sheet's rim tiles are all it has; a tile on a screen
            # edge that continues into the next screen counts as inside.
            cells[(x, y)] = (L.WATER, col, row)
    return cells


def blockout(screen: tuple, ground: dict, props: dict, water: dict) -> None:
    ox, oy = origin(screen)
    rng = random.Random(100 + screen[0] * 7 + screen[1] * 13)
    top, bottom, left, right = gaps_for(screen)
    for y in range(oy, oy + H):
        for x in range(ox, ox + SCREEN_W):
            if in_water(x, y):
                continue
            green = green_at(x, y)
            roll = rng.random()
            tile = L.FLOWER if green and roll < 0.05 else L.TUFT if roll < 0.2 else L.GRASS
            L.put(ground, x, y, tile_src(x, y), tile)
    # Paths: from each exit to the middle of the screen, then to the next.
    stops = []
    for cols in (top, bottom):
        if cols:
            stops.append((min(cols), oy + (0 if cols is top else H - 1)))
    for rows, edge in ((left, ox), (right, ox + SCREEN_W - 1)):
        if rows:
            stops.append((edge, min(rows)))
    centre = (ox + 20, oy + 10)
    for sx, sy in stops:
        path_between(ground, (sx, sy), centre, width_hint=(top | bottom | left | right))
    water.update(water_cells(ox, oy, ox + SCREEN_W - 1, oy + H - 1))
    # Trees close only the outer edge of the map. Between two screens the
    # ground is open, so the town reads as one place.
    for x in range(ox, ox + SCREEN_W):
        for y, tile, edge in ((oy, 0, (0, -1)), (oy + 1, 1, (0, -1)), (oy + H - 2, 0, (0, 1)), (oy + H - 1, 1, (0, 1))):
            if has_neighbour(screen, *edge) or in_water(x, y):
                continue
            tree = L.TREE_TALL_ORANGE if x % 5 == 2 else L.TREE_TALL
            L.put(props, x, y, tile_src(x, y), tree[tile])
    for y in range(oy + 2, oy + H - 2):
        for x, edge in ((ox, (-1, 0)), (ox + SCREEN_W - 1, (1, 0))):
            if not has_neighbour(screen, *edge) and not in_water(x, y):
                L.put(props, x, y, tile_src(x, y), L.TREE_SMALL)
    # Strays: more where it's green, and thick along the shore.
    for _ in range(int(14 + 22 * green_share(ox, oy))):
        x = rng.randrange(ox + 2, ox + SCREEN_W - 2)
        y = rng.randrange(oy + 3, oy + H - 3)
        if in_water(x, y) or (x, y) in props:
            continue
        g = ground.get((x, y))
        if g and g[1:] == (L.DIRT_MID[0], L.DIRT_MID[1]):
            continue
        wet = tile_src(x, y) == L.GREEN
        L.put(props, x, y, tile_src(x, y), L.BUSH if wet and rng.random() < 0.5 else L.TREE_SMALL)


def green_share(ox: int, oy: int) -> float:
    cells = [(x, y) for x in range(ox, ox + SCREEN_W, 3) for y in range(oy, oy + H, 3)]
    return sum(green_at(x, y) for x, y in cells) / len(cells)


def path_between(ground: dict, a: tuple, b: tuple, width_hint) -> None:
    """A two-wide dirt path: along x first for side exits, along y first otherwise."""
    (ax, ay), (bx, by) = a, b
    horizontal_first = ax != bx and (ax % 40 in (0, 39))
    legs = [((ax, ay), (bx, ay)), ((bx, ay), (bx, by))] if horizontal_first else [((ax, ay), (ax, by)), ((ax, by), (bx, by))]
    for (x0, y0), (x1, y1) in legs:
        for x in range(min(x0, x1), max(x0, x1) + 1):
            for y in range(min(y0, y1), max(y0, y1) + 1):
                for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
                    L.put(ground, x + dx, y + dy, L.DRY, L.DIRT_MID)


def open_built_exits(ground: dict, props: dict, erase: list) -> None:
    """Removes the tree walls on the built screens wherever another screen is
    next door, and lays the branch paths through the rest."""
    def clear(x: int, y: int) -> None:
        erase.append((x, y))
        props.pop((x, y), None)

    for screen, (_, status) in SCREENS.items():
        if status != "built":
            continue
        ox, oy = origin(screen)
        for x in range(ox, ox + SCREEN_W):
            if has_neighbour(screen, 0, -1):
                for y in (oy, oy + 1):
                    clear(x, y)
            if has_neighbour(screen, 0, 1):
                for y in (oy + H - 2, oy + H - 1):
                    clear(x, y)
        for y in range(oy, oy + H):
            if has_neighbour(screen, -1, 0):
                clear(ox, y)
            if has_neighbour(screen, 1, 0):
                clear(ox + SCREEN_W - 1, y)
    for upper, lower, cols in NS_LINKS:
        for screen in (upper, lower):
            if SCREENS[screen][1] != "built":
                continue
            oy = origin(screen)[1]
            band = range(oy + 14, oy + H) if screen == upper else range(oy, oy + 11)
            for x in cols:
                for y in band:
                    clear(x, y)
                    L.put(ground, x, y, L.DRY, L.DIRT_MID)


def build_all() -> tuple:
    L.build()
    ground, props, water = dict(L.ground), dict(L.props), dict(L.water)
    for g, p, w in (L.build_center(), L.build_church(), town_hill.build_hill()):
        ground.update(g)
        props.update(p)
        water.update(w)
    for screen, (_, status) in SCREENS.items():
        if status == "blockout":
            blockout(screen, ground, props, water)
    erase: list = []
    open_built_exits(ground, props, erase)
    return ground, props, water, erase


def write_gd(ground: dict, props: dict, water: dict, erase: list) -> None:
    blocked = [s for s, (_, status) in SCREENS.items() if status == "blockout"]
    rects = [(origin(s)[0], origin(s)[1], origin(s)[0] + SCREEN_W, origin(s)[1] + H) for s in blocked]

    def flat(layer: dict, only: list) -> str:
        cells = []
        for (x, y), (s, c, r) in sorted(layer.items(), key=lambda kv: (kv[0][1], kv[0][0])):
            if any(a <= x < c2 and b <= y < d for a, b, c2, d in only):
                cells.append(f"{x}, {y}, {s}, {c}, {r}")
        return ", ".join(cells)

    # Ground changes in the built screens are just the exit paths.
    exit_rects = []
    for _, _, cols in NS_LINKS:
        exit_rects += [(cols[0], -H, cols[-1] + 1, 2 * H)]
    all_rects = rects + exit_rects
    text = f'''@tool
extends EditorScript
## Roughs in the whole town plan (generated by tools/town_plan.py).
## Open scenes/world/town.tscn, then File > Run (Ctrl+Shift+X). Save after.
## It clears and repaints every BLOCKOUT screen (so hand-painting there is
## lost), and only cuts the exits through the screens already built.

# Screen areas to clear first, as x0, y0, x1, y1 (end exclusive).
const CLEAR: Array[int] = [{", ".join(str(v) for r in rects for v in r)}]
# Single tiles to clear on Props (tree walls where an exit is cut).
const ERASE_PROPS: Array[int] = [{", ".join(f"{x}, {y}" for x, y in erase)}]
# Each cell is five numbers: x, y, tile source, atlas column, atlas row.
const GROUND: Array[int] = [{flat(ground, all_rects)}]
const WATER: Array[int] = [{flat(water, rects)}]
const PROPS: Array[int] = [{flat(props, rects)}]


func _run() -> void:
	var root: Node = get_scene()
	if root == null or root.name != "Town":
		push_error("Open scenes/world/town.tscn first.")
		return
	var ground: TileMapLayer = root.get_node("Ground") as TileMapLayer
	var water: TileMapLayer = root.get_node("Water") as TileMapLayer
	var props: TileMapLayer = root.get_node("Props") as TileMapLayer
	for i: int in range(0, CLEAR.size(), 4):
		for y: int in range(CLEAR[i + 1], CLEAR[i + 3]):
			for x: int in range(CLEAR[i], CLEAR[i + 2]):
				for layer: TileMapLayer in [ground, water, props]:
					layer.erase_cell(Vector2i(x, y))
	for i: int in range(0, ERASE_PROPS.size(), 2):
		props.erase_cell(Vector2i(ERASE_PROPS[i], ERASE_PROPS[i + 1]))
	_paint(ground, GROUND)
	_paint(water, WATER)
	_paint(props, PROPS)
	EditorInterface.mark_scene_as_unsaved()
	print("Town blockout painted. Save the scene (Ctrl+S).")


func _paint(layer: TileMapLayer, cells: Array[int]) -> void:
	for i: int in range(0, cells.size(), 5):
		layer.set_cell(Vector2i(cells[i], cells[i + 1]), cells[i + 2], Vector2i(cells[i + 3], cells[i + 4]))
'''
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "paint_town_blockout.gd"), "w") as f:
        f.write(text)


def overview(path: str, ground: dict, props: dict, water: dict) -> None:
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "art")
    sheets = {
        L.GREEN: pnglib.read_any(os.path.join(root, "kenney_tiny_town", "tilemap_endesga.png")),
        L.DRY: pnglib.read_any(os.path.join(root, "kenney_tiny_town", "tilemap_dry.png")),
        L.WATER: pnglib.read_any(os.path.join(root, "kenney_roguelike_water", "water_endesga.png")),
        L.CHURCH: pnglib.read_any(os.path.join(root, "stand_in", "church_tiles.png")),
    }
    xs = [x for x, _ in list(ground) + list(props) + list(water)]
    ys = [y for _, y in list(ground) + list(props) + list(water)]
    x0, y0, x1, y1 = min(xs), min(ys), max(xs), max(ys)
    w, h = (x1 - x0 + 1) * 16, (y1 - y0 + 1) * 16
    canvas = [bytearray([24, 20, 37, 255] * w) for _ in range(h)]
    for layer in (ground, water, props):
        for (x, y), (src, col, row) in layer.items():
            _, _, rows = sheets[src]
            for ty in range(16):
                for tx in range(16):
                    px = rows[row * 16 + ty][(col * 16 + tx) * 4:(col * 16 + tx) * 4 + 4]
                    if px[3]:
                        o = ((x - x0) * 16 + tx) * 4
                        canvas[(y - y0) * 16 + ty][o:o + 4] = px
    sw, sh, scaled = w, h, canvas
    pnglib.write_png(path, sw, sh, scaled)


if __name__ == "__main__":
    g, p, w, e = build_all()
    write_gd(g, p, w, e)
    L.write_rect_gd("paint_town_hill.gd", "The stewards' hill", 40, town_hill.build_hill(), y0=-21)
    if len(sys.argv) > 1:
        overview(sys.argv[1], g, p, w)
