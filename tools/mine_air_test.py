#!/usr/bin/env python3
"""Generates scenes/world/mine/air_vent_test.tscn: one dim screen with three
foul patches, each cleared a different way (hooked ring, struck lever, a cart
resting on a plate). A test bed, like the upper_workings_* rooms.

Run: python3 tools/mine_air_test.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from mine_upper import Scene, v, rect_props, WALL_COLOR, GROUND, RAIL, BUFFER  # noqa: E402

PACK = "PackedScene"


def build():
    s = Scene()
    player = s.ext_res("player", PACK, "res://scenes/player/player.tscn")
    hud = s.ext_res("hud", PACK, "res://scenes/ui/clock_hud.tscn")
    cam = s.ext_res("camera", "Script", "res://scenes/world/world_camera.gd")
    air = s.ext_res("air", "Script", "res://scenes/world/mine/air_zone.gd")
    ambient = s.ext_res("ambient", "Script", "res://scripts/room_ambient.gd")
    zone = s.ext_res("zone", "Script", "res://scripts/ambient_zone.gd")
    shutter = s.ext_res("shutter", PACK, "res://scenes/world/mine/vent_shutter.tscn")
    pull = s.ext_res("pull", PACK, "res://scenes/world/mine/vent_pull.tscn")
    lever = s.ext_res("lever", PACK, "res://scenes/world/mine/mine_lever.tscn")
    cart = s.ext_res("cart", PACK, "res://scenes/world/mine/rail_cart.tscn")
    plate = s.ext_res("plate", PACK, "res://scenes/world/mine/pressure_plate.tscn")

    s.node("AirVentTest", "Node2D")
    s.node("Ambient", "CanvasModulate", ".", {"script": 'ExtResource("ambient")'})
    s.node("LitZone", "Node2D", ".", {
        "position": v(83, 168), "script": 'ExtResource("zone")', "size": v(134, 300), "level": 0,
    })
    s.node("Ground", "ColorRect", ".", rect_props(0, 0, 640, 336, GROUND))

    walls = [(0, 0, 640, 16), (0, 320, 640, 16), (0, 0, 16, 336), (624, 0, 16, 336)]
    s.node("Walls", "StaticBody2D", ".")
    for i, (x, y, w, h) in enumerate(walls):
        s.node(f"Shape{i}", "CollisionShape2D", "Walls",
               {"position": v(x + w / 2, y + h / 2), "shape": s.shape(w, h)})
        s.node(f"Visual{i}", "ColorRect", "Walls", rect_props(x, y, w, h, WALL_COLOR))

    # Three patches, west to east. The draught leans the flame up toward the
    # shutter in the north wall.
    patches = [("AirOne", 210, 120, 1), ("AirTwo", 330, 120, 2), ("AirThree", 485, 150, 1)]
    for name, cx, w, level in patches:
        props = {"position": v(cx, 168), "script": 'ExtResource("air")',
                 "size": v(w, 304), "level": level}
        if level == 1:
            props["draught"] = v(0, -1)
        s.node(name, "Node2D", ".", props)

    s.node("ShutterOne", "Node2D", ".", {"position": v(230, 28)}, instance=shutter)
    s.node("ShutterTwo", "Node2D", ".", {"position": v(330, 28)}, instance=shutter)
    s.node("ShutterThree", "Node2D", ".", {"position": v(485, 28)}, instance=shutter)

    # One: hook the ring.   Two: strike the lever.   Three: park the cart.
    s.node("Ring", "Node2D", ".", {"position": v(190, 48)}, instance=pull)
    s.node("Lever", "Node2D", ".", {"position": v(262, 120)}, instance=lever)
    s.node("Rail", "ColorRect", ".", rect_props(440, 247, 100, 6, RAIL))
    s.node("Stop", "StaticBody2D", ".", {"position": v(534, 250)})
    s.node("StopShape", "CollisionShape2D", "Stop", {"shape": s.shape(8, 20)})
    s.node("StopVisual", "ColorRect", "Stop", rect_props(-4, -10, 8, 20, BUFFER))
    s.node("Plate", "Node2D", ".", {"position": v(520, 250)}, instance=plate)
    s.node("Cart", "CharacterBody2D", ".", {"position": v(455, 250)}, instance=cart)

    for sig_src, sig, dst, method in [
        ("Ring", "pulled", "ShutterOne", "open"),
        ("Lever", "switched_on", "ShutterTwo", "open"),
        ("Lever", "switched_off", "ShutterTwo", "close"),
        ("Plate", "pressed", "ShutterThree", "open"),
        ("Plate", "released", "ShutterThree", "close"),
        ("ShutterOne", "opened", "AirOne", "clear"),
        ("ShutterOne", "closed", "AirOne", "foul"),
        ("ShutterTwo", "opened", "AirTwo", "clear"),
        ("ShutterTwo", "closed", "AirTwo", "foul"),
        ("ShutterThree", "opened", "AirThree", "clear"),
        ("ShutterThree", "closed", "AirThree", "foul"),
    ]:
        s.connect(sig, sig_src, dst, method)

    s.node("Player", "CharacterBody2D", ".", {"position": v(60, 168)}, instance=player)
    s.node("WorldCamera", "Camera2D", ".", {"script": 'ExtResource("camera")'})
    s.node("ClockHud", "CanvasLayer", ".", instance=hud)
    return s


if __name__ == "__main__":
    out = "scenes/world/mine/air_vent_test.tscn"
    with open(out, "w") as f:
        f.write(build().text())
    print("wrote", out)
