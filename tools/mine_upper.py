#!/usr/bin/env python3
"""Generates scenes/world/mine/upper_workings.tscn: the mine's upper
workings as five connected screens (one scene, so puzzle state persists
between screens, with the screen-by-screen WorldCamera).

Run: python3 tools/mine_upper.py

This is scaffolding. Re-running overwrites the scene, so once the layout is
hand-edited in the Godot editor, stop running it (the same rule as the town
blockout). Screen (sx, sy) starts at pixel (sx*640, sy*336).

Layout (north up):

    (0,0) mouth --> (1,0) cart yard         (2,0) brace and probe
                        |                        ^
                        v                        |
                    (1,1) chasm ride ------> (2,1) cart and plate
"""
import math

SW, SH = 640, 336
WALL = 16
GAP = 32

# ---- data ---------------------------------------------------------------
SCREENS = [(0, 0), (1, 0), (1, 1), (2, 1), (2, 0)]
# (screen, edge, position along the edge in screen-local pixels)
LINKS = [
    ((0, 0), "E", 160),
    ((1, 0), "S", 240),
    ((1, 1), "E", 230),     # level with the chasm rail, so a cart can ride through
    ((2, 1), "N", 480),
    ((2, 0), "W", 250),     # the shortcut back to the cart yard, opened from this side
]
OPPOSITE = {"E": "W", "W": "E", "N": "S", "S": "N"}
STEP = {"E": (1, 0), "W": (-1, 0), "S": (0, 1), "N": (0, -1)}

GROUND = (0.2, 0.17, 0.16)
WALL_COLOR = (0.3, 0.27, 0.27)
RAIL = (0.38, 0.32, 0.27)
BUFFER = (0.55, 0.2, 0.2)
CHASM = (0.03, 0.03, 0.05)


def origin(screen):
    return screen[0] * SW, screen[1] * SH


def gaps():
    """{(screen, edge): [position, ...]} including each link's far side."""
    out = {}
    for screen, edge, pos in LINKS:
        out.setdefault((screen, edge), []).append(pos)
        dx, dy = STEP[edge]
        other = (screen[0] + dx, screen[1] + dy)
        out.setdefault((other, OPPOSITE[edge]), []).append(pos)
    return out


def split(lo, hi, holes):
    """Segments of [lo, hi] left after cutting a GAP-wide hole at each centre."""
    cuts = sorted((c - GAP // 2, c + GAP // 2) for c in holes)
    segs, cursor = [], lo
    for a, b in cuts:
        if a > cursor:
            segs.append((cursor, a))
        cursor = b
    if cursor < hi:
        segs.append((cursor, hi))
    return segs


def border_walls():
    rects = []
    g = gaps()
    for screen in SCREENS:
        ox, oy = origin(screen)
        for edge in "NSWE":
            holes = g.get((screen, edge), [])
            if edge in "NS":
                y = 0 if edge == "N" else SH - WALL
                for a, b in split(0, SW, holes):
                    rects.append((ox + a, oy + y, b - a, WALL))
            else:
                x = 0 if edge == "W" else SW - WALL
                for a, b in split(0, SH, holes):
                    rects.append((ox + x, oy + a, WALL, b - a))
    return rects


# ---- scene text builder -------------------------------------------------
class Scene:
    def __init__(self):
        self.ext = {}      # id -> (type, path)
        self.sub = {}      # id -> size
        self.nodes = []
        self.connections = []

    def ext_res(self, key, rtype, path):
        self.ext[key] = (rtype, path)
        return f'ExtResource("{key}")'

    def shape(self, w, h):
        key = f"Rect_{w}x{h}"
        self.sub[key] = (w, h)
        return f'SubResource("{key}")'

    def node(self, name, ntype, parent=None, props=None, instance=None):
        head = f'[node name="{name}"'
        if instance:
            head += f' parent="{parent}" instance={instance}]'
        else:
            head += f' type="{ntype}"'
            if parent is not None:
                head += f' parent="{parent}"'
            head += "]"
        lines = [head]
        for k, v in (props or {}).items():
            lines.append(f"{k} = {v}")
        self.nodes.append("\n".join(lines))

    def connect(self, signal, src, dst, method):
        self.connections.append(
            f'[connection signal="{signal}" from="{src}" to="{dst}" method="{method}"]'
        )

    def text(self):
        parts = [f"[gd_scene load_steps={1 + len(self.ext) + len(self.sub)} format=3]", ""]
        for key, (rtype, path) in self.ext.items():
            parts.append(f'[ext_resource type="{rtype}" path="{path}" id="{key}"]')
        parts.append("")
        for key, (w, h) in self.sub.items():
            parts.append(f'[sub_resource type="RectangleShape2D" id="{key}"]')
            parts.append(f"size = Vector2({w}, {h})")
            parts.append("")
        parts.append("\n\n".join(self.nodes))
        if self.connections:
            parts.append("")
            parts.append("\n".join(self.connections))
        return "\n".join(parts) + "\n"


def v(x, y):
    return f"Vector2({x}, {y})"


def col(c, a=1):
    return f"Color({c[0]}, {c[1]}, {c[2]}, {a})"


def rect_props(x, y, w, h, color):
    return {
        "offset_left": float(x), "offset_top": float(y),
        "offset_right": float(x + w), "offset_bottom": float(y + h),
        "color": col(color),
    }


def build():
    s = Scene()
    PACK = "PackedScene"
    shell_unused = None
    player = s.ext_res("player", PACK, "res://scenes/player/player.tscn")
    hud = s.ext_res("hud", PACK, "res://scenes/ui/clock_hud.tscn")
    door = s.ext_res("door", PACK, "res://scenes/world/door.tscn")
    spawn = s.ext_res("spawn", "Script", "res://scripts/spawn_point.gd")
    cart = s.ext_res("cart", PACK, "res://scenes/world/mine/rail_cart.tscn")
    switch = s.ext_res("switch", PACK, "res://scenes/world/mine/track_switch.tscn")
    barricade = s.ext_res("barricade", PACK, "res://scenes/world/mine/rotten_barricade.tscn")
    slope = s.ext_res("slope", PACK, "res://scenes/world/mine/rail_slope.tscn")
    plate = s.ext_res("plate", PACK, "res://scenes/world/mine/pressure_plate.tscn")
    gap = s.ext_res("gap", "Script", "res://scripts/gap.gd")
    plank = s.ext_res("plank", PACK, "res://scenes/world/plank.tscn")
    gate = s.ext_res("gate", PACK, "res://scenes/world/mine/mine_gate.tscn")
    prop = s.ext_res("prop", PACK, "res://scenes/world/mine/timber_prop.tscn")
    rubble = s.ext_res("rubble", PACK, "res://scenes/world/mine/rubble.tscn")
    beam = s.ext_res("beam", PACK, "res://scenes/world/mine/sagging_beam.tscn")
    probe = s.ext_res("probe", "Script", "res://scripts/probe_point.gd")
    camera = s.ext_res("camera", "Script", "res://scenes/world/world_camera.gd")

    s.node("UpperWorkings", "Node2D")

    # Floors, one per screen.
    for i, screen in enumerate(SCREENS):
        ox, oy = origin(screen)
        s.node(f"Ground{i}", "ColorRect", ".", rect_props(ox, oy, SW, SH, GROUND))

    # The chasm: blocks the player (layer 4), not carts.
    cx, cy, cw, ch = 940, 352, 64, 304
    s.node("Chasm", "StaticBody2D", ".", {
        "position": v(cx + cw // 2, cy + ch // 2),
        "collision_layer": 8, "collision_mask": 0,
    })
    s.node("CollisionShape2D", "CollisionShape2D", "Chasm", {"shape": s.shape(cw, ch)})
    s.node("Visual", "ColorRect", "Chasm", rect_props(-cw // 2, -ch // 2, cw, ch, CHASM))

    # The pit on the plate room's second line: the rail is missing across it.
    # It blocks the player and carts (layers 8 and 1) except in the lane the
    # plank will cover. Open floor north of it, so the player can walk round.
    s.node("RailPit", "ColorRect", ".", rect_props(1440, 590, 48, 66, CHASM))
    s.node("RailGap", "StaticBody2D", ".", {
        "position": v(1464, 623), "collision_layer": 9, "script": 'ExtResource("gap")',
    })
    s.node("BridgeSlot", "CollisionShape2D", "RailGap", {
        "position": v(0, -17), "shape": s.shape(48, 32),
    })
    s.node("LowerShape", "CollisionShape2D", "RailGap", {
        "position": v(0, 16), "shape": s.shape(48, 34),
    })

    # Rails (visual only; carts are held to them in code).
    rails = [
        (736, 157, 320, 6),      # cart yard, main line
        (1100, 247, 540, 6),     # the shortcut line: from the brace room, through the wall, to the yard's far plate
        (877, 160, 6, 176),      # cart yard, branch down to the barricade
        (877, 336, 6, 104),      # chasm screen, where the first cart parks
        (716, 563, 875, 6),      # chasm screen, across the trestle and on into the plate room
        (1336, 603, 104, 6),     # plate screen, second line, up to the pit
        (1488, 603, 103, 6),     # ... and the far side of it (with a rise in it)
    ]
    for i, r in enumerate(rails):
        s.node(f"Rail{i}", "ColorRect", ".", rect_props(*r, RAIL))

    # A trestle carries the rail over the chasm: a plank deck under it. It is
    # drawn after the chasm and rails so the line visibly crosses the drop.
    s.node("TrestleDeck", "ColorRect", ".", rect_props(936, 559, 72, 14, (0.33, 0.24, 0.16)))
    for i in range(5):
        s.node(f"TrestleTie{i}", "ColorRect", ".", rect_props(942 + i * 14, 557, 5, 18, (0.42, 0.3, 0.2)))
    s.node("TrestleRail", "ColorRect", ".", rect_props(936, 563, 72, 6, RAIL))

    # Walls: screen borders with doorways, plus the interior ones.
    walls = border_walls()
    walls += [
        (1296, 142, 448, 16),    # brace screen divider, west of the beam
        (1776, 142, 128, 16),    # ... and east of it
        (1320, 200, 104, 16),    # the probe wall, west of the weak spot
        (1456, 200, 104, 16),    # ... and east of it
        (1160, 280, 40, 12), (1232, 280, 32, 12),    # yard nook, either side of its gate
        (1160, 280, 12, 40),
        (1320, 158, 16, 42),     # alcove ends
        (1544, 158, 16, 42),
    ]
    s.node("Walls", "StaticBody2D", ".")
    for i, (x, y, w, h) in enumerate(walls):
        s.node(f"Shape{i}", "CollisionShape2D", "Walls",
               {"position": v(x + w / 2, y + h / 2), "shape": s.shape(w, h)})
        s.node(f"Visual{i}", "ColorRect", "Walls", rect_props(x, y, w, h, WALL_COLOR))

    # Rail stoppers.
    buffers = [
        (732, 160, 8, 20), (1060, 160, 8, 20),     # cart yard (the second stops a cart on the plate)
        (880, 446, 20, 8),                          # first cart parks here
        (1094, 250, 8, 20), (1646, 250, 8, 20),     # ends of the shortcut line (the west one stops a cart on the plate)
        (712, 566, 8, 20),                          # west end of the chasm line
        (1591, 566, 8, 20),                         # the carried cart stops on the plate
        (1332, 606, 8, 20), (1591, 606, 8, 20),    # plate screen, second line
    ]
    s.node("Buffers", "StaticBody2D", ".")
    for i, (x, y, w, h) in enumerate(buffers):
        s.node(f"Shape{i}", "CollisionShape2D", "Buffers",
               {"position": v(x, y), "shape": s.shape(w, h)})
        s.node(f"Visual{i}", "ColorRect", "Buffers",
               rect_props(x - w / 2, y - h / 2, w, h, BUFFER))

    # Daylight at the mouth, and the mat in front of the exit door.
    s.node("Daylight", "ColorRect", ".", rect_props(0, 144, 16, 32, (0.85, 0.8, 0.55)))
    s.node("Doormat", "ColorRect", ".", rect_props(20, 148, 32, 24, (0.24, 0.2, 0.19)))
    s.node("ExitDoor", "Node2D", ".", {
        "position": v(36, 160),
        "destination": '"res://scenes/world/town.tscn"',
        "arrival_id": '&"mine_door"',
    }, instance=door)
    s.node("Entrance", "Marker2D", ".", {
        "position": v(72, 160), "script": f'ExtResource("spawn")', "id": '&"entrance"',
    })

    # Plates go in before any cart so a cart is drawn on top of the plate it
    # rests on, not under it.
    s.node("YardPlate", "Node2D", ".", {"position": v(1049, 160)}, instance=plate)
    s.node("PlateOne", "Node2D", ".", {"position": v(1580, 566)}, instance=plate)
    s.node("PlateTwo", "Node2D", ".", {"position": v(1580, 606)}, instance=plate)
    s.node("NookPlate", "Node2D", ".", {"position": v(1108, 250)}, instance=plate)

    # (0,0) the mouth: a sturdier prop, so the first strike wobbles it and the
    # player learns to keep hitting.
    s.node("MouthRubble", "StaticBody2D", ".", {"position": v(640, 160), "size": v(32, 32)},
           instance=rubble)
    s.node("MouthProp", "StaticBody2D", ".", {"position": v(580, 120), "hits_to_break": 2},
           instance=prop)
    s.connect("knocked_out", "MouthProp", "MouthRubble", "clear")
    # Two low beams just inside the yard: the walking brace lesson. Hold the
    # staff on the first, walk through, and keep holding for the second.
    s.node("EntryBeamA", "StaticBody2D", ".", {"position": v(672, 160)}, instance=beam)
    s.node("EntryBeamB", "StaticBody2D", ".", {"position": v(704, 160)}, instance=beam)

    # (1,0) the cart yard. Two carts, one plate at the end of the straight
    # line, and a gate on the branch that the plate opens. Park one cart on
    # the plate, then send the other down the branch to the barricade.
    s.node("YardCartA", "CharacterBody2D", ".", {"position": v(840, 160)}, instance=cart)
    s.node("YardCartB", "CharacterBody2D", ".", {"position": v(770, 160)}, instance=cart)
    s.node("YardSwitch", "Node2D", ".", {"position": v(880, 160)}, instance=switch)
    # Starts at the junction, so a cart that turns onto the branch at any
    # speed starts rolling instead of stalling on a flat stretch first.
    s.node("YardSlope", "Area2D", ".", {
        "position": v(880, 238), "size": v(32, 156), "downhill": v(0, 1), "pull": 90.0,
    }, instance=slope)
    # A gentle fall on the straight line, so a cart pushed at walking pace
    # still reaches the plate.
    s.node("YardPlateSlope", "Area2D", ".", {
        "position": v(965, 160), "size": v(160, 40), "downhill": v(1, 0), "pull": 60.0,
    }, instance=slope)
    s.node("YardGate", "StaticBody2D", ".", {
        "position": v(880, 328), "rotation": round(math.pi / 2, 5),
    }, instance=gate)
    s.node("YardBarricade", "StaticBody2D", ".", {"position": v(880, 344)}, instance=barricade)
    s.connect("pressed", "YardPlate", "YardGate", "open")
    s.connect("released", "YardPlate", "YardGate", "close")

    # (1,1) the chasm: ride the second cart across, but a low beam is across
    # the rail first. Stop at it, hold the staff on it to brace it up, and
    # ride on while holding.
    s.node("ChasmCart", "CharacterBody2D", ".", {"position": v(840, 566)}, instance=cart)
    s.node("ChasmBeam", "StaticBody2D", ".", {"position": v(900, 566)}, instance=beam)

    # (2,1) the plate room: two plates, one gate that needs both. The first
    # plate is on the end of the chasm line and has no cart of its own: bring
    # the one you rode over. The second line has a local cart and a rise in
    # it, so that cart needs a strike.
    s.node("PlateCartTwo", "CharacterBody2D", ".", {"position": v(1380, 606)}, instance=cart)
    s.node("PlateRise", "Area2D", ".", {
        "position": v(1490, 606), "size": v(120, 40), "downhill": v(-1, 0), "pull": 30.0,
    }, instance=slope)
    # A rail section lies beyond the pit. Hook its eye bolt from the near
    # edge to drag it across; then the cart can roll over.
    s.node("RailPlank", "Node2D", ".", {"position": v(1512, 606)}, instance=plank)
    s.node("RailPlankRail", "ColorRect", "RailPlank", {
        "offset_left": -24.0, "offset_top": -3.0, "offset_right": 24.0, "offset_bottom": 3.0,
        "color": col(RAIL),
    })
    s.connect("bridged", "RailPlank", "RailGap", "bridge")
    s.node("PlateGate", "StaticBody2D", ".", {
        "position": v(1760, 336), "rotation": round(math.pi / 2, 5), "inputs_required": 2,
    }, instance=gate)
    for plate_name in ("PlateOne", "PlateTwo"):
        s.connect("pressed", plate_name, "PlateGate", "open")
        s.connect("released", plate_name, "PlateGate", "close")

    # (2,0) brace the beam to get north; probe the wall for something hollow.
    # A prop on this side clears the pile in the west wall: the shortcut
    # back to the cart yard, which only opens from here.
    s.node("Beam", "StaticBody2D", ".", {
        "position": v(1760, 150), "rotation": round(math.pi / 2, 5),
    }, instance=beam)
    for i, (x, hollow) in enumerate([(1380, False), (1440, True), (1500, False)]):
        props = {"position": v(x, 218), "script": 'ExtResource("probe")'}
        if hollow:
            props["hollow"] = "true"
        s.node(f"Probe{i}", "Node2D", ".", props)
    # The wall at x=1440 is thin: a cart on the rail below runs up to it. A
    # cover the colour of the wall hides the planks until the spot is probed.
    s.node("WeakWall", "StaticBody2D", ".", {"position": v(1440, 208), "concealed": "true"}, instance=barricade)
    s.node("WeakWallCover", "ColorRect", ".", rect_props(1424, 200, 32, 16, WALL_COLOR))
    s.connect("found", "Probe1", "WeakWallCover", "hide")
    s.connect("found", "Probe1", "WeakWall", "reveal")
    s.node("WeakRail", "ColorRect", ".", rect_props(1437, 224, 6, 76, RAIL))
    s.node("WeakCart", "CharacterBody2D", ".", {
        "position": v(1440, 290), "axis": v(0, 1),
    }, instance=cart)
    s.node("AlcoveReward", "ColorRect", ".", rect_props(1432, 168, 16, 12, (0.8, 0.65, 0.25)))
    s.node("AlcoveLabel", "Label", ".", {
        "offset_left": 1380.0, "offset_top": 178.0, "offset_right": 1500.0,
        "offset_bottom": 200.0, "text": '"TODO: optional reward"',
    })
    s.node("ShortcutRubble", "StaticBody2D", ".", {"position": v(1280, 250), "size": v(32, 32)},
           instance=rubble)
    s.node("ShortcutProp", "StaticBody2D", ".", {"position": v(1330, 284)}, instance=prop)
    s.connect("knocked_out", "ShortcutProp", "ShortcutRubble", "clear")
    # The long way round: a rail comes out of that rubble pile in the cart
    # yard and ends at a plate that opens a nook. Once the pile is cleared,
    # ride the cart on the rail below out of this room, through the wall, and
    # park it on the plate.
    s.node("ShortcutCart", "CharacterBody2D", ".", {"position": v(1600, 250)}, instance=cart)
    s.node("NookGate", "StaticBody2D", ".", {
        "position": v(1216, 286), "rotation": round(math.pi / 2, 5),
    }, instance=gate)
    s.connect("pressed", "NookPlate", "NookGate", "open")
    s.connect("released", "NookPlate", "NookGate", "close")
    s.node("NookReward", "ColorRect", ".", rect_props(1208, 300, 16, 12, (0.8, 0.65, 0.25)))
    s.node("NookLabel", "Label", ".", {
        "offset_left": 1160.0, "offset_top": 258.0, "offset_right": 1270.0,
        "offset_bottom": 280.0, "text": '"TODO: reward"',
    })
    s.node("StairsDown", "ColorRect", ".", rect_props(1720, 40, 80, 50, (0.1, 0.09, 0.09)))
    s.node("StairsLabel", "Label", ".", {
        "offset_left": 1690.0, "offset_top": 96.0, "offset_right": 1850.0,
        "offset_bottom": 119.0, "text": '"(down to the middle galleries)"',
    })

    s.node("Player", "CharacterBody2D", ".", {"position": v(72, 160)}, instance=player)
    s.node("WorldCamera", "Camera2D", ".", {"script": 'ExtResource("camera")'})
    s.node("HudStrip", "CanvasLayer", ".")
    s.node("Strip", "ColorRect", "HudStrip", {
        "offset_top": 336.0, "offset_right": 640.0, "offset_bottom": 360.0,
        "color": col((0.094, 0.078, 0.145)),
    })
    s.node("ClockHud", "CanvasLayer", ".", instance=hud)
    return s


if __name__ == "__main__":
    out = "scenes/world/mine/upper_workings.tscn"
    with open(out, "w") as f:
        f.write(build().text())
    print("wrote", out)
