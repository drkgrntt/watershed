#!/usr/bin/env python3
"""Recolour an indexed-colour PNG to the project palette.

Kenney's sheets are palette PNGs, so recolouring means swapping each
palette entry for the nearest colour in assets/palettes/endesga-32-1x.png.
No pixel data is touched. Index 0 (transparent) is left alone.

Usage: tools/recolor_to_palette.py in.png out.png
"""
import struct
import sys
import zlib

PALETTE_HEX = (
    "#be4a2f #d77643 #ead4aa #e4a672 #b86f50 #733e39 #3e2731 #a22633 #e43b44 #f77622 #feae34 "
    "#fee761 #63c74d #3e8948 #265c42 #193c3e #124e89 #0099db #2ce8f5 #ffffff #c0cbdc #8b9bb4 "
    "#5a6988 #3a4466 #262b44 #181425 #ff0044 #68386c #b55088 #f6757a #e8b796 #c28569"
).split()


def to_rgb(h: str) -> tuple:
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def to_lab(rgb: tuple) -> tuple:
    def lin(c):
        c /= 255.0
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(c) for c in rgb)
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    def f(t):
        return t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    fx, fy, fz = f(x), f(y), f(z)
    return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz))


def nearest(rgb: tuple) -> tuple:
    lab = to_lab(rgb)
    best = min(PALETTE_HEX, key=lambda h: sum((a - b) ** 2 for a, b in zip(lab, to_lab(to_rgb(h)))))
    return to_rgb(best)


def main(src: str, dst: str) -> None:
    data = open(src, "rb").read()
    out = bytearray(data[:8])
    i = 8
    while i < len(data):
        length, kind = struct.unpack(">I4s", data[i:i + 8])
        body = data[i + 8:i + 8 + length]
        if kind == b"PLTE":
            new = bytearray()
            for k in range(0, len(body), 3):
                old = tuple(body[k:k + 3])
                mapped = old if k == 0 else nearest(old)
                if mapped != old:
                    print("#%02x%02x%02x -> #%02x%02x%02x" % (old + mapped))
                new += bytes(mapped)
            body = bytes(new)
        out += struct.pack(">I", len(body)) + kind + body
        out += struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)
        i += 12 + length
    open(dst, "wb").write(out)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
