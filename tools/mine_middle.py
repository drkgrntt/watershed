#!/usr/bin/env python3
"""Generates scenes/world/mine/middle_galleries.tscn: the mine's second
floor, nine connected screens in one scene (so puzzle state persists).

Run: python3 tools/mine_middle.py

Scaffolding, like tools/mine_upper.py: re-running overwrites the scene, so
stop running it once the layout is hand-edited in the Godot editor.
Screen (sx, sy) starts at pixel (sx*640, sy*336).

    (0,0) Landing ------ (1,0) Draught hall ---- (2,0) Two-vent room
      |  (one-way)          | (gate: ring)           | (S)
    (0,1) Loop back ---- (1,1) Dead gallery ---- (2,1) Timber run
      |  (banded)           | (banded gate)          | (rail, pile)
    (0,2) Side gallery   (1,2) Mismatch room --- (2,2) Stairs down
         (optional)          (hidden wall, rail)
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import mine_upper as mu  # noqa: E402
from mine_upper import (Scene, v, col, rect_props, origin, GROUND, WALL_COLOR,  # noqa: E402
                        RAIL, BUFFER, CHASM)

mu.SCREENS = [(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (0, 2), (1, 2), (2, 2)]
mu.LINKS = [
    ((0, 0), "E", 160),     # landing to draught hall
    ((0, 0), "S", 160),     # landing to loop back (one-way pile)
    ((1, 0), "S", 160),     # draught hall to dead gallery (gate)
    ((2, 0), "W", 160),     # two-vent room to draught hall (pile)
    ((1, 1), "E", 230),     # dead gallery to timber run (the rail)
    ((1, 1), "W", 160),     # dead gallery to loop back (banded gate)
    ((1, 1), "S", 480),     # dead gallery to mismatch room (banded gate)
    ((2, 1), "N", 480),     # timber run to two-vent room (pile)
    ((0, 1), "S", 160),     # loop back to side gallery (banded gate)
    ((1, 2), "E", 240),     # mismatch room to stairs (hidden wall)
    ((2, 1), "S", 160),     # timber run to stairs (pile, opened from the stairs side)
    ((0, 2), "E", 160),     # side gallery to mismatch room (the map's drift, a collapse)
]
PACK = "PackedScene"


def P(screen, x, y):
    ox, oy = origin(screen)
    return ox + x, oy + y


def pv(screen, x, y):
    return v(*P(screen, x, y))


def build():
    s = Scene()
    player = s.ext_res("player", PACK, "res://scenes/player/player.tscn")
    hud = s.ext_res("hud", PACK, "res://scenes/ui/clock_hud.tscn")
    spawn = s.ext_res("spawn", "Script", "res://scripts/spawn_point.gd")
    camera = s.ext_res("camera", "Script", "res://scenes/world/world_camera.gd")
    ambient = s.ext_res("ambient", "Script", "res://scripts/room_ambient.gd")
    zone = s.ext_res("zone", "Script", "res://scripts/ambient_zone.gd")
    air = s.ext_res("air", "Script", "res://scenes/world/mine/air_zone.gd")
    probe = s.ext_res("probe", "Script", "res://scripts/probe_point.gd")
    cart = s.ext_res("cart", PACK, "res://scenes/world/mine/rail_cart.tscn")
    switch = s.ext_res("switch", PACK, "res://scenes/world/mine/track_switch.tscn")
    slope = s.ext_res("slope", PACK, "res://scenes/world/mine/rail_slope.tscn")
    barricade = s.ext_res("barricade", PACK, "res://scenes/world/mine/rotten_barricade.tscn")
    plate = s.ext_res("plate", PACK, "res://scenes/world/mine/pressure_plate.tscn")
    gate = s.ext_res("gate", PACK, "res://scenes/world/mine/mine_gate.tscn")
    prop = s.ext_res("prop", PACK, "res://scenes/world/mine/timber_prop.tscn")
    rubble = s.ext_res("rubble", PACK, "res://scenes/world/mine/rubble.tscn")
    beam = s.ext_res("beam", PACK, "res://scenes/world/mine/sagging_beam.tscn")
    shutter = s.ext_res("shutter", PACK, "res://scenes/world/mine/vent_shutter.tscn")
    pull = s.ext_res("pull", PACK, "res://scenes/world/mine/vent_pull.tscn")
    lamp = s.ext_res("lamp", PACK, "res://scenes/world/mine/mine_lamp.tscn")
    lever = s.ext_res("lever", PACK, "res://scenes/world/mine/mine_lever.tscn")

    HALF = round(math.pi / 2, 5)
    # The banded gates and the master lever share this tint, so it is clear
    # they belong together. The one exception to "a trigger and what it
    # changes share a screen": several banded gates, all seen locked, and one
    # banded lever that opens them all.
    BAND = "Color(1, 0.72, 0.3, 1)"

    def label(name, x, y, text, w=200):
        s.node(name, "Label", ".", {
            "offset_left": float(x), "offset_top": float(y),
            "offset_right": float(x + w), "offset_bottom": float(y + 23), "text": f'"{text}"',
        })

    def lamp_at(name, screen, x, y, lit=False, touch=True):
        props = {"position": pv(screen, x, y)}
        if lit:
            props["starts_lit"] = "true"
        if not touch:
            props["touch_to_light"] = "false"
        s.node(name, "Node2D", ".", props, instance=lamp)

    def air_zone(name, cx, cy, w, h, level, draught=None):
        props = {"position": v(cx, cy), "script": 'ExtResource("air")',
                 "size": v(w, h), "level": level}
        if draught:
            props["draught"] = v(*draught)
        s.node(name, "Node2D", ".", props)

    def ambient_zone(name, cx, cy, w, h, level):
        s.node(name, "Node2D", ".", {
            "position": v(cx, cy), "script": 'ExtResource("zone")', "size": v(w, h), "level": level,
        })

    s.node("MiddleGalleries", "Node2D")
    s.node("Ambient", "CanvasModulate", ".", {"script": 'ExtResource("ambient")', "default_level": 2})

    for i, screen in enumerate(mu.SCREENS):
        ox, oy = origin(screen)
        s.node(f"Ground{i}", "ColorRect", ".", rect_props(ox, oy, 640, 336, GROUND))

    # The chasm in the dead gallery (blocks the player, not carts) and its trestle.
    cx, cy, cw, ch = 1020, 352, 64, 304
    s.node("Chasm", "StaticBody2D", ".", {
        "position": v(cx + cw // 2, cy + ch // 2), "collision_layer": 8, "collision_mask": 0,
    })
    s.node("ChasmShape", "CollisionShape2D", "Chasm", {"shape": s.shape(cw, ch)})
    s.node("ChasmVisual", "ColorRect", "Chasm", rect_props(-cw // 2, -ch // 2, cw, ch, CHASM))

    # Plates go in before the carts so carts draw on top of them.
    s.node("HallPlate", "Node2D", ".", {"position": pv((1, 0), 578, 220)}, instance=plate)
    s.node("VentPlateA", "Node2D", ".", {"position": pv((2, 0), 520, 230)}, instance=plate)
    s.node("VentPlateB", "Node2D", ".", {"position": pv((2, 0), 520, 290)}, instance=plate)
    s.node("StairsPlate", "Node2D", ".", {"position": pv((2, 2), 326, 240)}, instance=plate)

    rails = [
        P((1, 0), 430, 217) + (166, 6),              # hall, east chamber
        (720, 563, 1120, 6),                         # dead gallery through the timber run
        (1757, 262, 6, 304),                         # the branch north, into the two-vent room
        P((2, 0), 350, 227) + (190, 6),              # two-vent room, line A
        (1760, 287, 60, 6),                          # two-vent room, line B (off the branch)
        (740, 829, 522, 6),                          # mismatch room, the main line east
        (867, 692, 6, 140),                          # ... north branch (a decoy)
        (967, 829, 6, 159),                          # ... south branch, down past the second switch
        (970, 909, 290, 6),                          # ... the way through: east off the south branch
        (1296, 909, 324, 6),                         # stairs room, from the wall to the plate
    ]
    for i, r in enumerate(rails):
        s.node(f"Rail{i}", "ColorRect", ".", rect_props(*r, RAIL))
    s.node("TrestleDeck", "ColorRect", ".", rect_props(1016, 559, 72, 14, (0.33, 0.24, 0.16)))
    for i in range(5):
        s.node(f"TrestleTie{i}", "ColorRect", ".",
               rect_props(1022 + i * 14, 557, 5, 18, (0.42, 0.3, 0.2)))
    s.node("TrestleRail", "ColorRect", ".", rect_props(1016, 563, 72, 6, RAIL))

    # ---- walls ----------------------------------------------------------
    walls = mu.border_walls()
    walls += [
        P((1, 0), 400, 16) + (12, 128), P((1, 0), 400, 176) + (12, 144),   # hall partition
        P((1, 0), 528, 16) + (12, 96), P((1, 0), 572, 16) + (12, 96),       # hall ring alcove
        P((0, 1), 514, 16) + (12, 128), P((0, 1), 514, 176) + (12, 144),   # loop back partition
        P((2, 0), 540, 16) + (12, 96),                                      # key alcove, west
        P((2, 0), 540, 100) + (19, 12), P((2, 0), 591, 100) + (33, 12),     # ... south, with a gap
        P((2, 2), 480, 16) + (12, 208), P((2, 2), 480, 256) + (12, 64),    # stairs enclosure
    ]
    s.node("Walls", "StaticBody2D", ".")
    for i, (x, y, w, h) in enumerate(walls):
        s.node(f"Shape{i}", "CollisionShape2D", "Walls",
               {"position": v(x + w / 2, y + h / 2), "shape": s.shape(w, h)})
        s.node(f"Visual{i}", "ColorRect", "Walls", rect_props(x, y, w, h, WALL_COLOR))

    buffers = [
        (716, 566, 8, 20),                       # west end of the dead gallery line
        (1840, 566, 8, 20),                      # east end, in the timber run (the straight way)
        (1760, 258, 20, 8),                      # top of the branch, in the two-vent room (the straight way)
        P((2, 0), 534, 230) + (8, 20), P((2, 0), 534, 290) + (8, 20),   # two-vent plates
        P((1, 0), 592, 220) + (8, 20),           # hall plate
        P((2, 2), 340, 240) + (8, 20),           # stairs plate
    ]
    s.node("Buffers", "StaticBody2D", ".")
    for i, b in enumerate(buffers):
        x, y, w, h = b
        s.node(f"Shape{i}", "CollisionShape2D", "Buffers", {"position": v(x, y), "shape": s.shape(w, h)})
        s.node(f"Visual{i}", "ColorRect", "Buffers", rect_props(x - w / 2, y - h / 2, w, h, BUFFER))

    # ---- (0,0) landing --------------------------------------------------
    s.node("Arrival", "Marker2D", ".", {
        "position": v(80, 168), "script": 'ExtResource("spawn")', "id": '&"from_above"',
    })
    s.node("StairsUp", "ColorRect", ".", rect_props(20, 136, 36, 64, (0.1, 0.09, 0.09)))
    label("StairsUpLabel", 12, 204, "(stairs up)", 120)
    s.node("OfficialMap", "ColorRect", ".", rect_props(240, 32, 56, 36, (0.78, 0.72, 0.55)))
    label("OfficialMapLabel", 190, 70, "TODO: official map", 160)
    air_zone("LandingThin", 500, 168, 280, 300, 1, (-1, 0))
    s.node("LandingPile", "StaticBody2D", ".", {"position": v(160, 336), "size": v(32, 32)},
           instance=rubble)

    # ---- (1,0) draught hall --------------------------------------------
    # Chain: prop (either side) -> partition pile -> cart onto the plate ->
    # alcove gate -> ring -> shutter clears the air and the south gate lifts.
    air_zone("HallThin", *P((1, 0), 168, 168), 304, 304, 1, (1, 0))
    s.node("HallPartPile", "StaticBody2D", ".", {"position": pv((1, 0), 406, 160), "size": v(32, 32)},
           instance=rubble)
    s.node("HallPropWest", "StaticBody2D", ".", {"position": pv((1, 0), 330, 100)}, instance=prop)
    s.node("HallPropEast", "StaticBody2D", ".", {"position": pv((1, 0), 450, 100)}, instance=prop)
    s.node("HallCart", "CharacterBody2D", ".", {"position": pv((1, 0), 450, 220)}, instance=cart)
    s.node("HallAlcoveGate", "StaticBody2D", ".", {
        "position": pv((1, 0), 556, 106), "rotation": HALF}, instance=gate)
    s.node("HallRing", "Node2D", ".", {"position": pv((1, 0), 556, 44)}, instance=pull)
    s.node("HallShutter", "Node2D", ".", {"position": pv((1, 0), 300, 28)}, instance=shutter)
    s.node("HallGate", "StaticBody2D", ".", {"position": v(800, 328), "rotation": HALF}, instance=gate)
    s.node("HallPile", "StaticBody2D", ".", {"position": v(1280, 160), "size": v(32, 32)},
           instance=rubble)
    for prop_name in ("HallPropWest", "HallPropEast"):
        s.connect("knocked_out", prop_name, "HallPartPile", "clear")
    s.connect("pressed", "HallPlate", "HallAlcoveGate", "open")
    s.connect("released", "HallPlate", "HallAlcoveGate", "close")
    s.connect("pulled", "HallRing", "HallShutter", "open")
    s.connect("pulled", "HallRing", "HallGate", "open")
    s.connect("opened", "HallShutter", "HallThin", "clear")
    s.connect("closed", "HallShutter", "HallThin", "foul")

    # ---- (2,0) two-vent room -------------------------------------------
    # Chain: flip the switch -> carry the cart onto plate B (and cart A onto
    # plate A) -> shutter purges the pocket and lifts the alcove gate -> the
    # master lever inside.
    air_zone("PocketDead", *P((2, 0), 460, 110), 300, 180, 2)
    s.node("PocketShutter", "Node2D", ".", {
        "position": pv((2, 0), 460, 28), "inputs_required": 2}, instance=shutter)
    s.node("PocketGate", "StaticBody2D", ".", {
        "position": pv((2, 0), 575, 106), "rotation": HALF}, instance=gate)
    s.node("MasterLever", "Node2D", ".", {
        "position": pv((2, 0), 580, 70), "modulate": BAND}, instance=lever)
    s.node("VentCartA", "CharacterBody2D", ".", {"position": pv((2, 0), 380, 230)}, instance=cart)
    s.node("VentSwitch", "Node2D", ".", {
        "position": pv((2, 0), 480, 290),
        "stem_direction": v(0, -1), "branch_direction": v(1, 0)}, instance=switch)
    s.node("VentShortcutProp", "StaticBody2D", ".", {"position": pv((2, 0), 60, 200)}, instance=prop)
    for plate_name in ("VentPlateA", "VentPlateB"):
        s.connect("pressed", plate_name, "PocketShutter", "open")
        s.connect("released", plate_name, "PocketShutter", "close")
    s.connect("opened", "PocketShutter", "PocketDead", "clear")
    s.connect("closed", "PocketShutter", "PocketDead", "foul")
    s.connect("opened", "PocketShutter", "PocketGate", "open")
    s.connect("closed", "PocketShutter", "PocketGate", "close")
    s.connect("knocked_out", "VentShortcutProp", "HallPile", "clear")

    # ---- (0,1) loop back ------------------------------------------------
    air_zone("LoopThin", *P((0, 1), 320, 168), 608, 304, 1, (1, 0))
    s.node("LoopBeam", "StaticBody2D", ".", {"position": pv((0, 1), 520, 160)}, instance=beam)
    s.node("LoopProp", "StaticBody2D", ".", {"position": pv((0, 1), 110, 60)}, instance=prop)
    s.node("SideGate", "StaticBody2D", ".", {
        "position": v(160, 664), "rotation": HALF, "modulate": BAND}, instance=gate)
    s.connect("knocked_out", "LoopProp", "LandingPile", "clear")

    # ---- (1,1) dead gallery --------------------------------------------
    # Chain: prop -> the pile on the rail clears -> ride the cart, bracing
    # the beam, across the chasm in dead air.
    air_zone("GalleryDead", *P((1, 1), 390, 168), 300, 304, 2)
    s.node("GalleryCart", "CharacterBody2D", ".", {"position": pv((1, 1), 120, 230)}, instance=cart)
    s.node("GalleryPile", "StaticBody2D", ".", {"position": pv((1, 1), 200, 230), "size": v(32, 32)},
           instance=rubble)
    s.node("GalleryProp", "StaticBody2D", ".", {"position": pv((1, 1), 160, 150)}, instance=prop)
    s.node("GalleryBeam", "StaticBody2D", ".", {"position": pv((1, 1), 320, 230)}, instance=beam)
    s.node("GalleryGateS", "StaticBody2D", ".", {
        "position": v(1120, 664), "rotation": HALF, "modulate": BAND}, instance=gate)
    s.node("GalleryGateW", "StaticBody2D", ".", {
        "position": v(640, 496), "modulate": BAND}, instance=gate)
    s.connect("knocked_out", "GalleryProp", "GalleryPile", "clear")
    for gate_name in ("GalleryGateS", "GalleryGateW", "SideGate"):
        s.connect("switched_on", "MasterLever", gate_name, "open")

    # ---- (2,1) timber run -----------------------------------------------
    # Chain: prop -> the pile north clears; flip the switch; ride north,
    # bracing the beam, into the two-vent room.
    air_zone("TimberThin", *P((2, 1), 320, 244), 608, 152, 1, (0, -1))
    s.node("TimberSwitch", "Node2D", ".", {
        "position": v(1760, 566), "stem_direction": v(1, 0), "branch_direction": v(0, -1)},
        instance=switch)
    s.node("TimberBeam", "StaticBody2D", ".", {
        "position": pv((2, 1), 480, 120), "rotation": HALF}, instance=beam)
    s.node("TimberProp", "StaticBody2D", ".", {"position": pv((2, 1), 400, 110)}, instance=prop)
    s.node("TimberPile", "StaticBody2D", ".", {"position": v(1760, 336), "size": v(32, 32)},
           instance=rubble)
    s.connect("knocked_out", "TimberProp", "TimberPile", "clear")
    s.node("TimberStairsPile", "StaticBody2D", ".", {"position": v(1440, 672), "size": v(32, 32)},
           instance=rubble)

    # ---- (0,2) side gallery (optional) ----------------------------------
    air_zone("SideThin", *P((0, 2), 320, 168), 608, 304, 1, (0, -1))
    for i in range(6):
        s.node(f"SideTick{i}", "ColorRect", ".", rect_props(*P((0, 2), 156, 60 + i * 18), 8, 2, (0.85, 0.82, 0.7)))
    for i in range(8):
        s.node(f"SideTickE{i}", "ColorRect", ".", rect_props(*P((0, 2), 180 + i * 40, 164), 2, 8, (0.85, 0.82, 0.7)))
    s.node("SideReward", "ColorRect", ".", rect_props(*P((0, 2), 500, 160), 16, 12, (0.8, 0.65, 0.25)))
    # The map's drift: collapsed from the mismatch room, but this side can
    # be opened with the prop, a shortcut into the mismatch room.
    s.node("SideProp", "StaticBody2D", ".", {"position": pv((0, 2), 580, 100)}, instance=prop)
    s.connect("knocked_out", "SideProp", "MapDriftPile", "clear")
    label("SideRewardLabel", *P((0, 2), 450, 180), "TODO: optional reward", 180)

    # ---- (1,2) mismatch room --------------------------------------------
    # Chain: prop -> the pile on the rail clears; probe the four wall ends
    # the rails lead to (one is hollow); set the three switches to route the
    # cart to the hollow one; it rolls on through into the stairs room.
    s.node("MapDriftPile", "StaticBody2D", ".", {"position": v(640, 832), "size": v(32, 32)},
           instance=rubble)
    label("MapDriftLabel", 660, 700, "(the map's drift: a collapse)", 220)
    s.node("MismatchCart", "CharacterBody2D", ".", {"position": v(760, 832)}, instance=cart)
    s.node("MismatchPile", "StaticBody2D", ".", {"position": v(810, 832), "size": v(32, 32)},
           instance=rubble)
    s.node("MismatchProp", "StaticBody2D", ".", {"position": v(810, 780)}, instance=prop)
    s.connect("knocked_out", "MismatchProp", "MismatchPile", "clear")
    s.node("MismatchSwitchA", "Node2D", ".", {
        "position": v(870, 832), "stem_direction": v(1, 0), "branch_direction": v(0, -1)},
        instance=switch)
    s.node("MismatchSwitchB", "Node2D", ".", {
        "position": v(970, 832), "stem_direction": v(1, 0), "branch_direction": v(0, 1)},
        instance=switch)
    s.node("MismatchSwitchC", "Node2D", ".", {
        "position": v(970, 912), "stem_direction": v(0, 1), "branch_direction": v(1, 0)},
        instance=switch)
    # The last stretch falls east, so a cart that makes it round the corners
    # arrives at the wall with speed.
    s.node("MismatchSlope", "Area2D", ".", {
        "position": v(1120, 912), "size": v(240, 40), "downhill": v(1, 0), "pull": 50.0,
    }, instance=slope)
    # Every route ends on a downhill, so a slope no longer gives the answer away.
    for name, x, y, w, h, down in [("North", 870, 760, 40, 120, (0, -1)),
                                   ("East", 1120, 832, 240, 40, (1, 0)),
                                   ("South", 970, 950, 40, 80, (0, 1))]:
        s.node(f"Mismatch{name}Slope", "Area2D", ".", {
            "position": v(x, y), "size": v(w, h), "downhill": v(*down), "pull": 50.0,
        }, instance=slope)
    s.node("WeakWall", "StaticBody2D", ".", {
        "position": v(1280, 912), "rotation": HALF, "concealed": "true"}, instance=barricade)
    s.node("WeakCover", "ColorRect", ".", rect_props(1264, 896, 32, 32, WALL_COLOR))
    for name, x, y, hollow in [("North", 870, 690, False), ("East", 1262, 832, False),
                               ("South", 970, 992, False), ("Real", 1262, 912, True)]:
        props = {"position": v(x, y), "script": 'ExtResource("probe")'}
        if hollow:
            props["hollow"] = "true"
        s.node(f"WallProbe{name}", "Node2D", ".", props)
    s.connect("found", "WallProbeReal", "WeakCover", "hide")
    s.connect("found", "WallProbeReal", "WeakWall", "reveal")

    # ---- (2,2) stairs down ----------------------------------------------
    # Chain: the cart comes through the wall onto the plate -> the gate lifts
    # -> inside, a lever and a ring open the shutter and clear the dead air.
    s.node("StairsSlope", "Area2D", ".", {
        "position": pv((2, 2), 168, 240), "size": v(304, 40), "downhill": v(1, 0), "pull": 50.0,
    }, instance=slope)
    air_zone("StairsDead", *P((2, 2), 558, 168), 132, 304, 2)
    s.node("StairsGate", "StaticBody2D", ".", {"position": pv((2, 2), 486, 240)}, instance=gate)
    s.node("StairsShutter", "Node2D", ".", {
        "position": pv((2, 2), 556, 28), "inputs_required": 2}, instance=shutter)
    s.node("StairsLever", "Node2D", ".", {"position": pv((2, 2), 520, 290)}, instance=lever)
    s.node("StairsRing", "Node2D", ".", {"position": pv((2, 2), 596, 44)}, instance=pull)
    s.node("StairsProp", "StaticBody2D", ".", {"position": pv((2, 2), 120, 100)}, instance=prop)
    s.node("StairsDown", "ColorRect", ".", rect_props(*P((2, 2), 540, 130), 70, 80, (0.1, 0.09, 0.09)))
    label("StairsDownLabel", *P((2, 2), 500, 216), "(down to the flooded levels)", 200)
    s.connect("knocked_out", "StairsProp", "TimberStairsPile", "clear")
    s.connect("pressed", "StairsPlate", "StairsGate", "open")
    s.connect("released", "StairsPlate", "StairsGate", "close")
    s.connect("switched_on", "StairsLever", "StairsShutter", "open")
    s.connect("switched_off", "StairsLever", "StairsShutter", "close")
    s.connect("pulled", "StairsRing", "StairsShutter", "open")
    s.connect("opened", "StairsShutter", "StairsDead", "clear")
    s.connect("closed", "StairsShutter", "StairsDead", "foul")

    # ---- lamps: lit ones mark the way on; the rest are lit by hand or by wiring
    lamp_at("LandingLamp", (0, 0), 590, 128, lit=True)
    lamp_at("HallLampGate", (1, 0), 200, 290, lit=True)
    lamp_at("HallLampEast", (1, 0), 470, 150)
    lamp_at("GalleryLampStart", (1, 1), 90, 190, lit=True)
    lamp_at("GalleryLampFar", (1, 1), 580, 130)
    lamp_at("TimberLampExit", (2, 1), 520, 80, lit=True)
    lamp_at("PocketLamp", (2, 0), 500, 60, touch=False)
    lamp_at("LoopLamp", (0, 1), 300, 230)
    lamp_at("MismatchLampCart", (1, 2), 120, 128, lit=True)
    lamp_at("WallLamp", (1, 2), 590, 200, touch=False)
    lamp_at("StairsLampHand", (2, 2), 180, 190)
    lamp_at("StairsLampDone", (2, 2), 440, 100, touch=False)
    lamp_at("SideLamp", (0, 2), 330, 130)
    lamp_at("MapLamp", (0, 0), 268, 104, lit=True)
    s.connect("opened", "PocketShutter", "PocketLamp", "light")
    s.connect("broken", "WeakWall", "WallLamp", "light")
    s.connect("opened", "StairsShutter", "StairsLampDone", "light")

    s.node("Player", "CharacterBody2D", ".", {"position": v(80, 168)}, instance=player)
    s.node("WorldCamera", "Camera2D", ".", {"script": 'ExtResource("camera")'})
    s.node("HudStrip", "CanvasLayer", ".")
    s.node("Strip", "ColorRect", "HudStrip", {
        "offset_top": 336.0, "offset_right": 640.0, "offset_bottom": 360.0,
        "color": col((0.094, 0.078, 0.145)),
    })
    s.node("ClockHud", "CanvasLayer", ".", instance=hud)
    return s


if __name__ == "__main__":
    out = "scenes/world/mine/middle_galleries.tscn"
    with open(out, "w") as f:
        f.write(build().text())
    print("wrote", out)
