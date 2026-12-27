# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
"""HtmlWriter helpers for Wheelie: pictures of the levels and their sections.

There's no fixed map of a level, as $6500 picks the sections at random. The
pictures of the levels are made by running $6500 with a fixed random number
seed for each level, which gives the same result on every build. The objects
are drawn by the game's own routine at $716E, in their starting positions.
"""

from skoolkit import ROM48, read_bin_file
from skoolkit.graphics import Frame, Udg
from skoolkit.simulator import Simulator
from skoolkit.skoolhtml import HtmlWriter

PC = 24
STOP = 0x0000
MAX_STEPS = 5000000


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


class WheelieHtmlWriter(HtmlWriter):
    """Draw the levels and their sections from the data in the game."""

    SECTIONS = 0x8960
    LEVEL_BUFFER = 0x9E00
    LEVEL_SECTIONS = 12
    OBJECTS = 0xFA00
    TERRAIN = 0x8000
    PATTERNS = 0x7C00
    COLUMNS = 32
    ROWS = 5

    @staticmethod
    def _terrain_colour(pattern):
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

    def _terrain_udg(self, block, column, row):
        """One character of a terrain block, made from two patterns."""
        address = self.TERRAIN + block * 32 + column * 8 + row
        left = self.snapshot[address]
        right = self.snapshot[address + 4]
        data = [0] * 8
        # The game only uses every other pixel line.
        for line in range(4):
            high = self.snapshot[self.PATTERNS + left * 4 + line] & 15
            low = self.snapshot[self.PATTERNS + right * 4 + line] & 15
            data[line * 2] = high * 16 + low
        # Both halves share the attribute of the last one to scroll on.
        return Udg(self._terrain_colour(right), data)

    def draw_section(self, cwd, number):
        """#CALL(draw_section(number)) - draw a level section (from 1)."""
        base = self.SECTIONS + (number - 1) * self.ROWS * self.COLUMNS
        udgs = []
        for y in range(self.ROWS * 4):
            start = base + y // 4 * self.COLUMNS
            udgs.append([
                self._terrain_udg(self.snapshot[start + x // 4], x % 4, y % 4)
                for x in range(self.COLUMNS * 4)
            ])
        fname = '{ImagePath}/locations/section-%02d' % number
        return self.handle_image(Frame(udgs), fname, cwd,
                                 'Section %d' % number)

    def _build_level(self, level):
        """Return a copy of the memory with a level built by $6500."""
        memory = list(self.snapshot)
        memory[0:0x4000] = read_bin_file(ROM48)
        # A different place in the random numbers at $7900 for each level.
        seed = 0x7900 + (level - 1) * 0x55
        memory[0x781E] = seed % 256
        memory[0x781F] = seed // 256
        # $7200 moves on to the next level before it places the objects.
        memory[0x7820] = (level - 2) % 256
        run(memory, 0x6500)
        if memory[0x7820] != level - 1:
            raise ValueError('level %d was not built' % level)
        return memory

    def _level_terrain(self, memory):
        """The terrain of a level, as an array of characters."""
        udgs = []
        for y in range(self.ROWS * 4):
            row = []
            for s in range(self.LEVEL_SECTIONS):
                start = (self.LEVEL_BUFFER + (s // 8) * self.ROWS * 256
                         + y // 4 * 256 + (s % 8) * self.COLUMNS)
                row.extend(
                    self._terrain_udg(memory[start + x // 4], x % 4, y % 4)
                    for x in range(self.COLUMNS * 4))
            udgs.append(row)
        return udgs

    def _draw_object(self, memory, udgs, section, address):
        """Draw an object on an empty screen, then copy it to the level."""
        work = memory[:]
        work[0x4000:0x5B00] = [0] * 0x1B00
        blank = [0x80] + [0] * 7
        work[self.OBJECTS:self.OBJECTS + 64] = (
            work[address:address + 8] + blank * 7)
        work[0x783E] = self.OBJECTS % 256
        work[0x783F] = self.OBJECTS // 256
        # Put the object four blocks from the left-hand side.
        column = work[address + 6]
        work[0x7817] = (column - 4) % 256
        work[0x7819] = 0
        work[0x781B] = 0
        work[0x781C] = 0x00
        work[0x781D] = 0xB2
        work[0x7825] = 0
        run(work, 0x716E)
        left = (section * self.COLUMNS + column % self.COLUMNS - 4) * 4
        for cell in range(512):
            attr = work[0x5800 + cell]
            if attr == 0:
                continue
            y, x = divmod(cell, 32)
            start = 0x4000 + (y // 8) * 0x800 + (y % 8) * 32 + x
            # The playarea starts from the third character row of the level.
            udgs[y + 2][left + x] = Udg(
                attr & 0x7F, work[start:start + 0x800:0x100])

    def draw_level(self, cwd, level):
        """#CALL(draw_level(level)) - draw an example of a level (from 1)."""
        def level_udgs():
            memory = self._build_level(level)
            udgs = self._level_terrain(memory)
            for section in range(self.LEVEL_SECTIONS):
                for n in range(8):
                    address = self.OBJECTS + section * 64 + n * 8
                    if memory[address] & 0x80 == 0:
                        self._draw_object(memory, udgs, section, address)
            return udgs

        fname = '{ImagePath}/levels/level-%d' % level
        return self.handle_image(Frame(level_udgs), fname, cwd,
                                 'Level %d' % level)
