#!/usr/bin/env python3
"""Lays out an example first town screen (40 x 21 tiles): the arrival screen
at the dry edge of town, with the first green at the far right.

Writes tools/paint_town_example.gd, an EditorScript that paints the layout
into the open town.tscn (File > Run in the script editor), and, if given an
output path, a preview PNG of the same layout so it can be checked without
Godot. Tile coordinates are (column, row) on the sheets; see
assets/art/README.md.

Usage: tools/town_example_layout.py [preview.png]
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib  # noqa: E402

W, H = 40, 21
GREEN, WATER, DRY, CHURCH = 0, 1, 2, 3   # tile sources: lush town sheet, water, drought town sheet

GRASS, TUFT = (0, 0), (1, 0)
DIRT_TOP, DIRT_MID, DIRT_BOT = (1, 1), (1, 2), (1, 3)
TREE_TALL = [(4, 0), (4, 1)]
TREE_SMALL, BUSH, TREE_TALL_ORANGE = (4, 2), (5, 0), [(3, 0), (3, 1)]
FENCE_L, FENCE_M, FENCE_R = (8, 6), (9, 6), (10, 6)
SIGN = (11, 6)
WELL = [(8, 7), (8, 8)]
BARREL = (10, 10)

ground: dict = {}
props: dict = {}
water: dict = {}


def put(layer: dict, x: int, y: int, src: int, tile: tuple) -> None:
    if 0 <= x < W * 4 and -H <= y < 2 * H:
        layer[(x, y)] = (src, tile[0], tile[1])


def house(x: int, y: int, red: bool, layer: dict | None = None) -> None:
    """A 3x3 house with its top-left corner at (x, y). Door at the bottom middle."""
    c = 4 if red else 0
    rows = [
        [(c, 4), (c + 1, 4), (c + 2, 4)],
        [(c, 5), (3 + (4 if red else 0), 5), (c + 2, 5)],
        [(c, 7), (c + 1, 7), (c, 6)],
    ]
    for dy, row in enumerate(rows):
        for dx, tile in enumerate(row):
            put(props if layer is None else layer, x + dx, y + dy, GREEN, tile)


# This is the arrival screen at the west edge of town, so at stage 0 only the
# far right is green: the lawn in front of Mr. Weller's house. More green
# waits on the next screen. Everything else is dry.
WATER_SOURCES = ((37.0, 7.0, 8.5),)



water_sources: tuple = WATER_SOURCES


def is_green(x: int, y: int) -> bool:
    return any(((x - sx) ** 2 + ((y - sy) * 1.3) ** 2) ** 0.5 <= r for sx, sy, r in water_sources)


def src(x: int, y: int) -> int:
    return GREEN if is_green(x, y) else DRY


def build() -> None:
    rng = random.Random(7)
    road_rows = (11, 12, 13)
    # Stage 0: green ground near the water, parched ground elsewhere.
    for y in range(H):
        for x in range(W):
            put(ground, x, y, src(x, y), TUFT if rng.random() < 0.18 else GRASS)
    # The main street runs east to west, and is how you arrive from the left.
    # Its edge tiles take the colour of the ground they border.
    for x in range(W):
        put(ground, x, 11, src(x, 10), DIRT_TOP)
        put(ground, x, 12, DRY, DIRT_MID)
        put(ground, x, 13, src(x, 14), DIRT_BOT)
    # Side paths to two doors.
    for door_x, door_y in ((7, 6), (17, 5)):
        for y in range(door_y + 1, 11):
            put(ground, door_x, y, DRY, DIRT_MID)
    # A plain house with barrels and a sign, and one more across the street.
    # The inn: bigger than the houses, door at x=7 where the old house's was.
    inn(4, 3, 7)
    house(16, 3, red=False)
    # Mr. Weller's house at the east edge, with the first green and its fence.
    house(33, 3, red=True)
    for x in range(29, 39):
        put(props, x, 10, GREEN, FENCE_L if x == 29 else FENCE_R if x == 38 else FENCE_M)
    for x in (31, 36):
        put(props, x, 7, GREEN, BUSH)
    # The well you pass on the way in has run dry.
    put(props, 12, 9, DRY, WELL[0])
    put(props, 12, 10, DRY, WELL[1])
    put(props, 4, 8, DRY, BARREL)
    put(props, 5, 8, DRY, BARREL)
    put(props, 5, 10, DRY, SIGN)
    # Tree lines close the top and bottom; the left and right stay open at the road.
    for x in range(W):
        tree = TREE_TALL_ORANGE if x % 5 == 2 else TREE_TALL
        put(props, x, 0, src(x, 0), tree[0])
        put(props, x, 1, src(x, 1), tree[1])
        put(props, x, 19, src(x, 19), tree[0])
        put(props, x, 20, src(x, 20), tree[1])
    for y in range(2, 19):
        if y not in road_rows:
            put(props, 0, y, DRY, TREE_SMALL)
            put(props, 39, y, DRY, TREE_SMALL)
    for x, y, tile in ((12, 6, TREE_SMALL), (22, 7, TREE_SMALL), (14, 16, TREE_SMALL),
                       (25, 16, TREE_SMALL), (8, 17, BUSH), (20, 17, BUSH), (24, 8, BUSH)):
        put(props, x, y, src(x, y), tile)


# --- Screen 2: the heart of town, columns 40 to 79 -------------------------
FLOWER = (2, 0)
CENTER_SOURCES = (
    (38.0, 7.0, 8.0),    # Mr. Weller's lawn, carried over from the first screen
    (60.0, 10.0, 12.0),  # the main well
    (65.0, 16.0, 8.5),   # the pond
    (50.0, 16.0, 6.0),   # a kitchen garden
)


def build_center() -> tuple:
    """Returns (ground, props, water) for columns 40 to 79."""
    global water_sources
    water_sources = CENTER_SOURCES
    g, p, w = {}, {}, {}
    rng = random.Random(11)
    road_rows = (11, 12, 13)
    for y in range(H):
        for x in range(40, 80):
            green = is_green(x, y)
            roll = rng.random()
            tile = FLOWER if green and roll < 0.05 else TUFT if roll < 0.2 else GRASS
            put(g, x, y, src(x, y), tile)
    for x in range(40, 80):
        put(g, x, 11, src(x, 10), DIRT_TOP)
        put(g, x, 12, DRY, DIRT_MID)
        put(g, x, 13, src(x, 14), DIRT_BOT)
    # A bare square around the well, and paths from each door to the street.
    for y in range(8, 11):
        for x in range(57, 64):
            put(g, x, y, DRY, DIRT_MID)
    for door_x, door_y in ((46, 7), (56, 6), (69, 7)):
        for y in range(door_y + 1, 11):
            put(g, door_x, y, DRY, DIRT_MID)
    # Houses north of the street, doors facing it.
    house(45, 4, red=True, layer=p)
    house(55, 3, red=False, layer=p)
    house(68, 4, red=True, layer=p)
    # The main well still has water.
    put(p, 60, 9, GREEN, WELL[0])
    put(p, 60, 10, GREEN, WELL[1])
    for x in (59, 61):
        put(p, x, 10, GREEN, BARREL)
    # A pond with room to walk around it.
    for dy in range(3):
        for dx in range(3):
            put(w, 64 + dx, 15 + dy, WATER, (2 + dx, dy))
    # A fenced kitchen garden: fence on all four sides, a gap on the street side.
    for x in range(46, 55):
        put(p, x, 15, GREEN, FENCE_L if x == 46 else FENCE_R if x == 54 else FENCE_M)
        put(p, x, 18, GREEN, FENCE_L if x == 46 else FENCE_R if x == 54 else FENCE_M)
    for y in (16, 17):
        put(p, 46, y, GREEN, (11, 3))
        put(p, 54, y, GREEN, (11, 3))
    for x, y in ((48, 16), (50, 17), (52, 16)):
        put(p, x, y, GREEN, BUSH)
    put(p, 44, 10, DRY, SIGN)
    # Green trees where there is water, dry ones where there isn't.
    for x in range(40, 80):
        tree = TREE_TALL_ORANGE if x % 5 == 2 else TREE_TALL
        for y, tile in ((0, tree[0]), (1, tree[1]), (19, tree[0]), (20, tree[1])):
            put(p, x, y, src(x, y), tile)
    for x, y in ((42, 8), (51, 9), (72, 9), (75, 15), (42, 16), (70, 18), (58, 17)):
        put(p, x, y, src(x, y), TREE_SMALL)
    for x, y in ((74, 8), (57, 15), (68, 15)):
        put(p, x, y, src(x, y), BUSH)
    water_sources = WATER_SOURCES
    return g, p, w


# --- Screen 3: the church and the bakery, columns 80 to 119 ---------------
CHURCH_SOURCES = (
    (100.0, 8.0, 10.0),  # the church garden, kept green on purpose
    (85.0, 9.0, 5.0),    # a little green by the bakery, from the main well
)


def wide_house(x: int, y: int, width: int, layer: dict, red: bool = False) -> None:
    """A house `width` tiles wide (odd, 3 or more) with the door in the middle.
    Same tiles as house(), with the roof and wall middles repeated."""
    c = 4 if red else 0
    mid = width // 2
    for dx in range(width):
        left, right = dx == 0, dx == width - 1
        roof = (c, 4) if left else (c + 2, 4) if right else (c + 1, 4)
        row2 = (c, 5) if left else (c + 2, 5) if right else ((3 + (4 if red else 0), 5) if dx == mid else (c + 1, 5))
        wall = (c, 7) if dx % 2 == 0 and dx != mid else (c + 1, 7) if dx == mid else (c, 6)
        put(layer, x + dx, y, GREEN, roof)
        put(layer, x + dx, y + 1, GREEN, row2)
        put(layer, x + dx, y + 2, GREEN, wall)


def inn(x: int, y: int, width: int = 7, layer: dict | None = None) -> None:
    """A two-storey building `width` tiles wide and four tall, top-left at
    (x, y), with the door in the middle of the ground floor. Same tiles as
    house(): roof, roof with a dormer, a row of upstairs windows, then the
    ground floor."""
    target = props if layer is None else layer
    mid = width // 2
    for dx in range(width):
        left, right = dx == 0, dx == width - 1
        roof = (0, 4) if left else (2, 4) if right else (1, 4)
        row2 = (0, 5) if left else (2, 5) if right else ((3, 5) if dx == mid else (1, 5))
        upstairs = (0, 7) if dx % 2 == 0 else (0, 6)
        ground_floor = (1, 7) if dx == mid else (0, 7) if dx % 2 == 0 else (0, 6)
        for dy, tile in enumerate((roof, row2, upstairs, ground_floor)):
            put(target, x + dx, y + dy, GREEN, tile)


def build_church() -> tuple:
    """Returns (ground, props, water) for columns 80 to 119."""
    global water_sources
    water_sources = CHURCH_SOURCES
    g, p, w = {}, {}, {}
    rng = random.Random(23)
    for y in range(H):
        for x in range(80, 120):
            green = is_green(x, y)
            roll = rng.random()
            put(g, x, y, src(x, y), FLOWER if green and roll < 0.07 else TUFT if roll < 0.2 else GRASS)
    # The main street carries on east.
    for x in range(80, 120):
        put(g, x, 11, src(x, 10), DIRT_TOP)
        put(g, x, 12, DRY, DIRT_MID)
        put(g, x, 13, src(x, 14), DIRT_BOT)
    # The church door is the middle of a five-wide building at x 98-102.
    # Its path runs to the street; the bakery has a short one too.
    for y in range(8, 11):
        put(g, 100, y, DRY, DIRT_MID)
        put(g, 101, y, DRY, DIRT_MID)
    for y in range(7, 11):
        put(g, 87, y, DRY, DIRT_MID)
    # The church, a plain grey-roofed hall for now (the steeple comes later).
    wide_house(98, 5, 5, p)
    # The steeple: spire and cross, belfry with a bell, then the tower base
    # standing on the roof ridge.
    for dy, tile in enumerate(((0, 0), (1, 0), (2, 0))):
        put(p, 100, 2 + dy, CHURCH, tile)
    # Mattie's bakery, a red-roofed house with a barrel and a sign.
    house(86, 4, red=True, layer=p)
    put(p, 85, 6, DRY, BARREL)
    put(p, 90, 7, DRY, SIGN)
    # The churchyard: a fence round the garden, open at the path.
    for x in range(93, 108):
        if x in (100, 101):
            continue
        put(p, x, 10, GREEN, FENCE_L if x == 93 else FENCE_R if x == 107 else FENCE_M)
    for y in (7, 8, 9):
        put(p, 93, y, GREEN, (11, 3))
        put(p, 107, y, GREEN, (11, 3))
    for x, y in ((95, 7), (105, 7), (96, 5), (104, 5)):
        put(p, x, y, GREEN, BUSH)
    # Graves: a few stones and wooden crosses beside the church.
    for x, y, tile in ((95, 9, (0, 1)), (96, 8, (1, 1)), (104, 9, (0, 1)), (105, 8, (1, 1)), (97, 9, (1, 1))):
        put(p, x, y, CHURCH, tile)
    # South of the street: dry ground, a few stunted trees, a fenced paddock.
    for x in range(110, 118):
        put(p, x, 15, DRY, FENCE_L if x == 110 else FENCE_R if x == 117 else FENCE_M)
        put(p, x, 18, DRY, FENCE_L if x == 110 else FENCE_R if x == 117 else FENCE_M)
    for y in (16, 17):
        put(p, 110, y, DRY, (11, 3))
        put(p, 117, y, DRY, (11, 3))
    for x, y in ((84, 16), (90, 18), (96, 15), (103, 17), (88, 8), (108, 7), (113, 8)):
        put(p, x, y, src(x, y), TREE_SMALL)
    for x, y in ((92, 16), (106, 16)):
        put(p, x, y, src(x, y), BUSH)
    put(p, 82, 10, DRY, SIGN)
    # Tree lines top and bottom; a solid wall at the east end until screen 4.
    for x in range(80, 120):
        tree = TREE_TALL_ORANGE if x % 5 == 2 else TREE_TALL
        for y, tile in ((0, tree[0]), (1, tree[1]), (19, tree[0]), (20, tree[1])):
            put(p, x, y, src(x, y), tile)
    for y in range(2, 19):
        put(p, 119, y, DRY, TREE_SMALL)
    water_sources = WATER_SOURCES
    return g, p, w


def write_gd() -> None:
    def flat(layer: dict) -> str:
        cells = sorted(layer.items(), key=lambda kv: (kv[0][1], kv[0][0]))
        return ", ".join(f"{x}, {y}, {s}, {c}, {r}" for (x, y), (s, c, r) in cells)

    text = f'''@tool
extends EditorScript
## Paints an example first town screen into the open town.tscn.
## Generated by tools/town_example_layout.py. Open scenes/world/town.tscn,
## then File > Run (Ctrl+Shift+X) in the script editor. Save the scene after.
## It clears the three layers first, so running it twice is harmless, but
## it also erases anything you painted by hand.

# Each cell is five numbers: x, y, tile source, atlas column, atlas row.
const GROUND: Array[int] = [{flat(ground)}]
const WATER: Array[int] = [{flat(water)}]
const PROPS: Array[int] = [{flat(props)}]


func _run() -> void:
	var root: Node = get_scene()
	if root == null or root.name != "Town":
		push_error("Open scenes/world/town.tscn first.")
		return
	_paint(root.get_node("Ground") as TileMapLayer, GROUND)
	_paint(root.get_node("Water") as TileMapLayer, WATER)
	_paint(root.get_node("Props") as TileMapLayer, PROPS)
	EditorInterface.mark_scene_as_unsaved()
	print("Town painted. Save the scene (Ctrl+S).")


func _paint(layer: TileMapLayer, cells: Array[int]) -> void:
	layer.clear()
	for i: int in range(0, cells.size(), 5):
		layer.set_cell(Vector2i(cells[i], cells[i + 1]), cells[i + 2], Vector2i(cells[i + 3], cells[i + 4]))
'''
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "paint_town_example.gd"), "w") as f:
        f.write(text)


def write_rect_gd(path: str, name: str, x0: int, layers: tuple, extra_erase: str = "", y0: int = 0) -> None:
    """Writes an EditorScript that paints only columns x0 to x0+39, leaving the
    rest of the map (including anything painted by hand) alone."""
    def flat(layer: dict) -> str:
        cells = sorted(layer.items(), key=lambda kv: (kv[0][1], kv[0][0]))
        return ", ".join(f"{x}, {y}, {s}, {c}, {r}" for (x, y), (s, c, r) in cells)

    text = f'''@tool
extends EditorScript
## Paints {name} (columns {x0} to {x0 + 39}, rows {y0} to {y0 + H - 1}) into the open town.tscn.
## Generated by tools/town_example_layout.py. Open scenes/world/town.tscn,
## then File > Run (Ctrl+Shift+X) in the script editor. Save the scene after.
## It erases only these columns first, so the rest of the map is untouched.

# Each cell is five numbers: x, y, tile source, atlas column, atlas row.
const GROUND: Array[int] = [{flat(layers[0])}]
const PROPS: Array[int] = [{flat(layers[1])}]
const WATER: Array[int] = [{flat(layers[2])}]


func _run() -> void:
	var root: Node = get_scene()
	if root == null or root.name != "Town":
		push_error("Open scenes/world/town.tscn first.")
		return
	_paint(root.get_node("Ground") as TileMapLayer, GROUND)
	_paint(root.get_node("Water") as TileMapLayer, WATER)
	_paint(root.get_node("Props") as TileMapLayer, PROPS)
	EditorInterface.mark_scene_as_unsaved()
	print("{name} painted. Save the scene (Ctrl+S).")


func _paint(layer: TileMapLayer, cells: Array[int]) -> void:
	for y: int in range({y0}, {y0 + H}):
		for x: int in range({x0}, {x0 + 40}):
			layer.erase_cell(Vector2i(x, y))
{extra_erase}	for i: int in range(0, cells.size(), 5):
		layer.set_cell(Vector2i(cells[i], cells[i + 1]), cells[i + 2], Vector2i(cells[i + 3], cells[i + 4]))
'''
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, path), "w") as f:
        f.write(text)


def preview(path: str, x0: int = 0, tiles_wide: int = 40, layers=None) -> None:
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "art")
    sheets = {
        GREEN: pnglib.read_any(os.path.join(root, "kenney_tiny_town", "tilemap_endesga.png")),
        DRY: pnglib.read_any(os.path.join(root, "kenney_tiny_town", "tilemap_dry.png")),
        WATER: pnglib.read_any(os.path.join(root, "kenney_roguelike_water", "water_endesga.png")),
        CHURCH: pnglib.read_any(os.path.join(root, "stand_in", "church_tiles.png")),
    }
    canvas = [bytearray([0, 0, 0, 255] * (tiles_wide * 16)) for _ in range(H * 16)]
    for layer in (layers or (ground, water, props)):
        for (x, y), (src, col, row) in layer.items():
            x -= x0
            if not 0 <= x < tiles_wide:
                continue
            _, _, rows = sheets[src]
            for ty in range(16):
                for tx in range(16):
                    px = rows[row * 16 + ty][(col * 16 + tx) * 4:(col * 16 + tx) * 4 + 4]
                    if px[3]:
                        o = (x * 16 + tx) * 4
                        canvas[y * 16 + ty][o:o + 4] = px
    scaled = pnglib.crop_scale(tiles_wide * 16, H * 16, canvas, 0, 0, tiles_wide * 16, H * 16, 2)
    pnglib.write_png(path, *scaled)


if __name__ == "__main__":
    build()
    write_gd()
    centre = build_center()
    write_rect_gd("paint_town_screen_2.gd", "Town screen 2", 40, centre)
    church = build_church()
    # Screen 2 used to end in a tree wall at column 79; open it up.
    open_wall = "\tfor y: int in range(2, 19):\n\t\tlayer.erase_cell(Vector2i(79, y))\n"
    write_rect_gd("paint_town_screen_3.gd", "Town screen 3", 80, church, open_wall)
    if len(sys.argv) > 1:
        preview(sys.argv[1])
    if len(sys.argv) > 2:
        preview(sys.argv[2], 40, 40, (centre[0], centre[2], centre[1]))
    if len(sys.argv) > 3:
        preview(sys.argv[3], 80, 40, (church[0], church[2], church[1]))
