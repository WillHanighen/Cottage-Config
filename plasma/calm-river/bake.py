#!/usr/bin/env python3
"""Bake the locally owned Calm River artwork into wallpaper textures."""

import ctypes
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

WATER_BOX = (512, 1056, 1664, 1440)
FRAME_WIDTH, FRAME_HEIGHT = 384, 128
COLUMNS, ROWS = 8, 5


def read_texture(package):
    data = package.read_bytes()
    if data[:12] != b"\x08\x00\x00\x00PKGV0001":
        raise ValueError("Expected the Calm River PKGV0001 scene archive")
    count, = struct.unpack_from("<I", data, 12)
    entries = {}
    position = 16
    for _ in range(count):
        length, = struct.unpack_from("<I", data, position)
        position += 4
        name = data[position:position + length]
        position += length
        entries[name] = struct.unpack_from("<2I", data, position)
        position += 8
    offset, length = entries[b"materials/wallhaven-546507.tex"]
    texture = data[position + offset:position + offset + length]
    if not texture.startswith(b"TEXV0005\0TEXI0001\0") or texture[46:55] != b"TEXB0002\0":
        raise ValueError("Expected the original Calm River texture format")
    fmt, _, _, _, width, height = struct.unpack_from("<6I", texture, 18)
    image_count, _, stride, rows, compression, unpacked, stored = struct.unpack_from("<7I", texture, 55)
    if (fmt != 0 or image_count != 1 or compression != 1 or
            unpacked != stride * rows * 4 or not (0 < width <= stride <= 4096) or
            not (0 < height <= rows <= 4096) or 83 + stored > len(texture)):
        raise ValueError("Unexpected Calm River texture dimensions or encoding")
    pixels = ctypes.create_string_buffer(unpacked)
    decompress = ctypes.CDLL("liblz4.so.1").LZ4_decompress_safe
    decompress.argtypes = (ctypes.c_char_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_int)
    if decompress(texture[83:83 + stored], pixels, stored, unpacked) != unpacked:
        raise ValueError("Could not decompress the Calm River texture")
    return Image.frombytes("RGBA", (stride, rows), pixels.raw).crop((0, 0, width, height)).convert("RGB")


def bake_water(artwork):
    water = artwork.crop(WATER_BOX).resize((FRAME_WIDTH, FRAME_HEIGHT), Image.Resampling.LANCZOS)
    pixels = np.asarray(water)
    y, x = np.indices((FRAME_HEIGHT, FRAME_WIDTH))
    mask = Image.new("L", water.size)
    polygon = [(371, 332), (418, 343), (445, 353), (416, 368), (379, 392),
               (437, 407), (495, 450), (222, 450), (252, 420), (324, 397),
               (355, 379), (367, 363), (351, 347)]
    ImageDraw.Draw(mask).polygon(
        [(round((px * 3.2 - WATER_BOX[0]) / 3), round((py * 3.2 - WATER_BOX[1]) / 3))
         for px, py in polygon], fill=255
    )
    alpha = np.asarray(mask.filter(ImageFilter.GaussianBlur(3))).astype(float)
    edge = np.minimum.reduce([x, FRAME_WIDTH - 1 - x, y, FRAME_HEIGHT - 1 - y])
    alpha = (alpha * np.clip(edge / 8, 0, 1)).astype(np.uint8)
    frames = COLUMNS * ROWS
    atlas = Image.new("RGBA", (COLUMNS * FRAME_WIDTH, ROWS * FRAME_HEIGHT))
    for frame in range(frames):
        phase = 2 * np.pi * frame / frames
        offset = (0.5 + 1.6 * y / FRAME_HEIGHT) * np.sin(y * 0.27 + x * 0.032 - phase * 2)
        target = np.clip(x + offset, 0, FRAME_WIDTH - 1.001)
        left = target.astype(int)
        fraction = (target - left)[..., None]
        rgb = pixels[y, left] * (1 - fraction) + pixels[y, left + 1] * fraction
        ripple = Image.fromarray(np.dstack((rgb.astype(np.uint8), alpha)))
        atlas.paste(ripple, (frame % COLUMNS * FRAME_WIDTH, frame // COLUMNS * FRAME_HEIGHT))
    return atlas


def main():
    workshop, destination = map(Path, sys.argv[1:])
    destination.mkdir(parents=True, exist_ok=True)
    artwork = read_texture(workshop / "scene.pkg")
    if artwork.size != (2560, 1440):
        raise ValueError("Calm River atlas expects the original 2560 × 1440 artwork")
    artwork.save(destination / "river.jpg", quality=93, subsampling=0)
    bake_water(artwork).save(destination / "water.png", compress_level=4)


if __name__ == "__main__":
    main()
