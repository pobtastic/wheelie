# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
"""HtmlWriter helpers for Wheelie: pictures of the level sections."""

from skoolkit.graphics import Frame, Udg
from skoolkit.skoolhtml import HtmlWriter


class WheelieHtmlWriter(HtmlWriter):
    """Draw the level sections from the data in the game."""

    SECTIONS = 0x8960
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
