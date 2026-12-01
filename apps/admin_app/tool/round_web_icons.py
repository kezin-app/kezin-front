#!/usr/bin/env python3
"""Derives the rounded-tile web icons from the full-bleed Figma exports.

Reads web/icons/Icon-maskable-512.png (the export of the `Admin` variant of
Brand/AppIcon) and writes web/icons/Icon-192.png and Icon-512.png with
rounded corners (radius 22 %) and web/favicon.png at 32 px. The maskable
files stay full bleed. Usage: round_web_icons.py <web-dir>
"""
import os
import struct
import sys
import zlib

RADIUS = 22.0  # percent of the side


def read_png(path):
    data = open(path, "rb").read()
    pos, idat, w, h = 8, b"", 0, 0
    while pos < len(data):
        n, tag = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if tag == b"IHDR":
            w, h, depth, ctype = struct.unpack(">IIBB", body[:10])
            assert depth == 8 and ctype == 6, "expects 8-bit RGBA"
        elif tag == b"IDAT":
            idat += body
        pos += 12 + n
    raw = zlib.decompress(idat)
    stride, bpp = w * 4, 4
    rows, prev = [], bytearray(stride)
    for y in range(h):
        f = raw[y * (stride + 1)]
        line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c = prev[i - bpp] if i >= bpp else 0
            if f == 1:
                line[i] = (line[i] + a) & 255
            elif f == 2:
                line[i] = (line[i] + b) & 255
            elif f == 3:
                line[i] = (line[i] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[i] = (line[i] + pr) & 255
        rows.append(line)
        prev = line
    return w, h, rows


def write_png(path, w, h, rows):
    def chunk(tag, body):
        c = struct.pack(">I", len(body)) + tag + body
        return c + struct.pack(">I", zlib.crc32(tag + body) & 0xFFFFFFFF)

    raw = b"".join(b"\x00" + bytes(r) for r in rows)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def resize(w, h, rows, size):
    """Box filter, exact for the integer ratios used here."""
    k = w // size
    out = []
    for oy in range(size):
        line = bytearray()
        for ox in range(size):
            acc = [0, 0, 0, 0]
            for dy in range(k):
                r = rows[oy * k + dy]
                for dx in range(k):
                    i = (ox * k + dx) * 4
                    for c in range(4):
                        acc[c] += r[i + c]
            line += bytes(v // (k * k) for v in acc)
        out.append(line)
    return out


def round_corners(size, rows, ss=4):
    r = size * RADIUS / 100
    out = []
    for y, row in enumerate(rows):
        line = bytearray(row)
        for x in range(size):
            hit = 0
            for sy in range(ss):
                for sx in range(ss):
                    px, py = x + (sx + .5) / ss, y + (sy + .5) / ss
                    cx = min(max(px, r), size - r)
                    cy = min(max(py, r), size - r)
                    if (px - cx) ** 2 + (py - cy) ** 2 <= r * r:
                        hit += 1
            i = x * 4 + 3
            line[i] = line[i] * hit // (ss * ss)
        out.append(line)
    return out


def main():
    web = sys.argv[1]
    w, h, rows = read_png(os.path.join(web, "icons/Icon-maskable-512.png"))
    for size in (512, 192, 32):
        if size == 512:
            small = rows
        elif size == 192:
            _, _, small = read_png(os.path.join(web, "icons/Icon-maskable-192.png"))
        else:
            small = resize(w, h, rows, 32)
        rounded = round_corners(size, small)
        path = "favicon.png" if size == 32 else f"icons/Icon-{size}.png"
        write_png(os.path.join(web, path), size, size, rounded)


main()
