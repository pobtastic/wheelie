#!/usr/bin/env python3
# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
"""Render Wheelie's level sections, and an example of each level.

The sections are stored at $8960. Every level starts and finishes with the
first one, and $6500 picks the rest at random. There's no fixed map of a
level, so the examples are made by running $6500 with a fixed random number
seed for each level, which gives the same result on every build.

The terrain is drawn from the pattern numbers at $8000 and the patterns at
$7C00, with the colours chosen in the same way as $6700. The objects are
drawn by the game's own routine at $716E, in their starting positions.

Writes section-01.png to section-33.png (in "locations"), then level-map.dzi
plus PNG tiles, into each images directory.
"""
import argparse
import math
import os
import shutil
import sys

import numpy as np
from PIL import Image
from skoolkit import ROM48, read_bin_file
from skoolkit.simulator import Simulator
from skoolkit.snapshot import get_snapshot

NAME = 'level-map'
SECTION_DIR = 'locations'
TILE_SIZE = 512

SECTIONS = 0x8960
SECTION_COUNT = 33
LEVEL_BUFFER = 0x9E00
OBJECTS = 0xFA00
LEVEL_NAMES = 0xBBA0
MARKER = 0x32

LEVELS = 8
LEVEL_SECTIONS = 12
COLUMNS = 32
ROWS = 5
BLOCK = 32
# The playarea starts from the third character row of the level.
TOP = 16

TITLE_H = 32
GAP = 16
TITLE_EVERY = 2048

PC = 24
STOP = 0x0000
MAX_STEPS = 5000000

COLOURS = np.array([
    (0, 0, 0), (0, 0, 197), (197, 0, 0), (197, 0, 197),
    (0, 198, 0), (0, 198, 198), (197, 198, 0), (205, 198, 205),
    (0, 0, 0), (0, 0, 255), (255, 0, 0), (255, 0, 255),
    (0, 255, 0), (0, 255, 255), (255, 255, 0), (255, 255, 255)
], dtype=np.uint8)


def ink(attr):
    return COLOURS[(attr & 7) + (8 if attr & 0x40 else 0)]


def paper(attr):
    return COLOURS[((attr >> 3) & 7) + (8 if attr & 0x40 else 0)]


def run(memory, start):
    """Call a routine, and return once it does."""
    memory[0xFFFD] = STOP % 256
    memory[0xFFFE] = STOP // 256
    simulator = Simulator(memory, {'PC': start, 'SP': 0xFFFD})
    for _ in range(MAX_STEPS):
        simulator.run()
        if simulator.registers[PC] == STOP:
            return
    raise RuntimeError('$%04X did not return' % start)


def terrain_colour(pattern):
    """The attribute which $6700 uses for a pattern number."""
    if pattern < 0x0F or pattern >= 0x90:
        return 4
    if pattern < 0x3D:
        return 5
    if pattern < 0x51:
        return 6
    if pattern < 0x6F:
        return 2
    return 3


def draw_block(memory, number):
    """Draw a terrain block. The game only uses every other pixel line."""
    pixels = np.zeros((BLOCK, BLOCK, 3), np.uint8)
    for row in range(4):
        for cell in range(4):
            first = 0x8000 + number * 32 + cell * 8 + row
            patterns = (memory[first], memory[first + 4])
            # Both halves share the attribute of the last one to scroll on.
            colour = ink(terrain_colour(patterns[1]))
            for half, pattern in enumerate(patterns):
                x = cell * 8 + half * 4
                for line in range(4):
                    bits = memory[0x7C00 + pattern * 4 + line]
                    for bit in range(4):
                        if bits & (8 >> bit):
                            pixels[row * 8 + line * 2, x + bit] = colour
    return pixels


class Terrain:
    def __init__(self, memory):
        self.memory = memory
        self.blocks = {}

    def draw(self, rows):
        for number in {n for row in rows for n in row}:
            if number not in self.blocks:
                self.blocks[number] = draw_block(self.memory, number)
        return np.vstack([np.hstack([self.blocks[n] for n in row])
                          for row in rows])


def section_rows(memory, index):
    base = SECTIONS + index * ROWS * COLUMNS
    return [memory[base + r * COLUMNS:base + (r + 1) * COLUMNS]
            for r in range(ROWS)]


def level_rows(memory):
    rows = []
    for r in range(ROWS):
        row = []
        for s in range(LEVEL_SECTIONS):
            base = (LEVEL_BUFFER + (s // 8) * ROWS * 256 + r * 256
                    + (s % 8) * COLUMNS)
            row.extend(memory[base:base + COLUMNS])
        rows.append(row)
    return rows


def seed(level):
    """A different place in the random numbers at $7900 for each level."""
    return 0x7900 + (level - 1) * 0x55


def build_level(memory, level):
    memory = memory[:]
    start = seed(level)
    memory[0x781E] = start % 256
    memory[0x781F] = start // 256
    # $7200 moves on to the next level before it places the objects.
    memory[0x7820] = (level - 2) % 256
    run(memory, 0x6500)
    if memory[0x7820] != level - 1:
        raise ValueError('level %d was not built' % level)
    return memory


def draw_objects(memory, image):
    """Draw each object on an empty screen, then copy it to the level."""
    count = 0
    for s in range(LEVEL_SECTIONS):
        for n in range(8):
            address = OBJECTS + s * 64 + n * 8
            if memory[address] & 0x80:
                continue
            work = memory[:]
            work[0x4000:0x5B00] = [0] * 0x1B00
            blank = [0x80] + [0] * 7
            work[OBJECTS:OBJECTS + 64] = work[address:address + 8] + blank * 7
            work[0x783E] = OBJECTS % 256
            work[0x783F] = OBJECTS // 256
            # Put the object four blocks from the left-hand side.
            column = work[address + 6]
            work[0x7817] = (column - 4) % 256
            work[0x7819] = 0
            work[0x781B] = 0
            work[0x781C] = 0x00
            work[0x781D] = 0xB2
            work[0x7825] = 0
            run(work, 0x716E)
            left = (s * COLUMNS + column % COLUMNS - 4) * BLOCK
            for cell in range(512):
                attr = work[0x5800 + cell]
                if attr == 0:
                    continue
                cy, cx = divmod(cell, 32)
                x, y = left + cx * 8, TOP + cy * 8
                for line in range(8):
                    bits = work[0x4000 + (cy // 8) * 0x800 + line * 256
                                + (cy % 8) * 32 + cx]
                    for bit in range(8):
                        image[y + line, x + bit] = (
                            ink(attr) if bits & (128 >> bit) else paper(attr))
            count += 1
    return count


def level_name(memory, level):
    base = LEVEL_NAMES + (level - 1) * 28
    text = ''.join(chr(c) for c in memory[base + 1:base + 28])
    return ' '.join(text.split()), memory[base]


def draw_text(memory, image, text, x, y, colour):
    for i, char in enumerate(text):
        glyph = memory[0x3C00 + ord(char) * 8:0x3C08 + ord(char) * 8]
        for line, bits in enumerate(glyph):
            for bit in range(8):
                if bits & (128 >> bit):
                    px, py = x + (i * 8 + bit) * 2, y + line * 2
                    image[py:py + 2, px:px + 2] = colour


def compose(memory, terrain):
    width = LEVEL_SECTIONS * COLUMNS * BLOCK
    height = ROWS * BLOCK
    pitch = TITLE_H + height + GAP
    canvas = np.zeros((LEVELS * pitch, width, 3), np.uint8)
    for level in range(1, LEVELS + 1):
        built = build_level(memory, level)
        image = terrain.draw(level_rows(built))
        count = draw_objects(built, image)
        name, _ = level_name(memory, level)
        top = (level - 1) * pitch
        title = 'LEVEL %d: %s' % (level, name)
        for x in range(8, width, TITLE_EVERY):
            draw_text(memory, canvas, title, x, top + 8, COLOURS[15])
        canvas[top + TITLE_H:top + TITLE_H + height] = image
        print('level %d: %s, %d objects' % (level, name, count), flush=True)
    return Image.fromarray(canvas)


def write_sections(memory, terrain, dest):
    folder = os.path.join(dest, SECTION_DIR)
    os.makedirs(folder, exist_ok=True)
    for index in range(SECTION_COUNT):
        image = Image.fromarray(terrain.draw(section_rows(memory, index)))
        image.save(os.path.join(folder, 'section-%02d.png' % (index + 1)))


def write_dzi(image, dest):
    width, height = image.size
    max_level = math.ceil(math.log2(max(width, height)))
    files_dir = os.path.join(dest, NAME + '_files')
    if os.path.isdir(files_dir):
        shutil.rmtree(files_dir)
    with open(os.path.join(dest, NAME + '.dzi'), 'w') as handle:
        handle.write(
            '<?xml version="1.0" encoding="UTF-8"?>\n'
            '<Image xmlns="http://schemas.microsoft.com/deepzoom/2008"\n'
            '       Format="png" Overlap="0" TileSize="%d">\n'
            '  <Size Width="%d" Height="%d"/>\n'
            '</Image>\n' % (TILE_SIZE, width, height)
        )

    written = 0
    for level in range(max_level, -1, -1):
        level_dir = os.path.join(files_dir, str(level))
        os.makedirs(level_dir)
        lw, lh = image.size
        for ty in range(math.ceil(lh / TILE_SIZE)):
            for tx in range(math.ceil(lw / TILE_SIZE)):
                x, y = tx * TILE_SIZE, ty * TILE_SIZE
                tile = image.crop((x, y, min(x + TILE_SIZE, lw),
                                   min(y + TILE_SIZE, lh)))
                tile.save(os.path.join(level_dir, '%d_%d.png' % (tx, ty)))
                written += 1
        image = image.resize((math.ceil(lw / 2), math.ceil(lh / 2)),
                             Image.Resampling.BOX)
    return written


def main(argv):
    parser = argparse.ArgumentParser(
        description="Render Wheelie's level sections and Deep Zoom map.")
    parser.add_argument('snapshot', help='Wheelie Z80/SNA snapshot')
    parser.add_argument('dest', nargs='+',
                        help='HTML images directory (repeat to copy)')
    args = parser.parse_args(argv)

    memory = list(get_snapshot(args.snapshot))
    memory[0:0x4000] = list(read_bin_file(ROM48))
    terrain = Terrain(memory)
    image = compose(memory, terrain)
    print('image %dx%d' % image.size, flush=True)

    for dest in args.dest:
        os.makedirs(dest, exist_ok=True)
        write_sections(memory, terrain, dest)
        tiles = write_dzi(image, dest)
    print('wrote %d sections and %d tiles' % (SECTION_COUNT, tiles), flush=True)


if __name__ == '__main__':
    main(sys.argv[1:])
