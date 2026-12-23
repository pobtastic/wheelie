#!/usr/bin/env python3
# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
import sys
import os
import argparse
import textwrap
from collections import OrderedDict

try:
    from skoolkit.snapshot import get_snapshot
    from skoolkit import tap2sna
except ImportError:
    SKOOLKIT_HOME = os.environ.get('SKOOLKIT_HOME')
    if not SKOOLKIT_HOME:
        sys.stderr.write('SKOOLKIT_HOME is not set; aborting\n')
        sys.exit(1)
    if not os.path.isdir(SKOOLKIT_HOME):
        sys.stderr.write('SKOOLKIT_HOME={}; directory not found\n'.format(SKOOLKIT_HOME))
        sys.exit(1)
    sys.path.insert(0, SKOOLKIT_HOME)
    from skoolkit.snapshot import get_snapshot
    from skoolkit import tap2sna

WHEELIE_HOME = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD_DIR = '{}/sources'.format(WHEELIE_HOME)
WHEELIE_Z80 = '{}/Wheelie.z80'.format(WHEELIE_HOME)


# The sprite IDs in each block of sprite data, in address order. Each group is
# (block title, colour, description, sprites), and each sprite is (ID, label,
# description). Everything which faces left has bit 6 of its ID set, except for
# the hedgehogs, which are the other way around.
POSITIONS = (
    ('', ''),
    ('_HalfColumn', ', half a column further right'),
    ('_HalfRow', ', half a row higher'),
    ('_HalfRow_HalfColumn',
     ', half a row higher and half a column further right')
)
NUMBERS = ('One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight')
CRASHES = (
    ('Downhill', 'going downhill too fast', range(0x10, 0x14)),
    ('DownhillLonger', 'going downhill too fast, with a longer drop',
     range(0x14, 0x19)),
    ('HitHump', 'hitting a hump', (*range(0x19, 0x20), 0x80)),
    ('JumpTooFast', 'jumping too fast', (0x81, 0x83, 0x82)),
    ('JumpTooSlow', 'jumping too slowly', range(0x84, 0x87)),
    ('Ice', 'slipping on the ice', range(0x88, 0x8F))
)
LEFT = 0x40


def positions(first, count=4):
    return [(first + n, *POSITIONS[n]) for n in range(count)]


def riding(facing):
    sprites = [(0x08 + n, f'_Wheelie_{NUMBERS[n - 1]}',
                f', doing a wheelie (height #N${n:02X} of #N$07)')
               for n in range(1, 8)]
    sprites += [(0x08 - n, f'_FrontDown_{NUMBERS[n - 1]}',
                 f', with the front wheel down (angle #N${n:02X} of #N$06)')
                for n in range(1, 7)]
    sprites.append((0x08, '', ', on level ground'))
    return [(i + facing, *names) for i, *names in sprites]


def crashing(facing):
    sprites = [(0x87, '_OutOfFuel', ', out of fuel')]
    for name, text, ids in CRASHES:
        for n, i in enumerate(ids):
            sprites.append((i, f'_{name}_{NUMBERS[n]}',
                            f', {text} (picture #N${n + 1:02X} of '
                            f'#N${len(ids):02X})'))
    return [(i + facing, *names) for i, *names in sprites]


def bees(first, side):
    # The second frame of each pair should be further right, as the game uses
    # it for the odd half columns, but the ones facing left are further left.
    half = f', half a column further {side}'
    return [
        (first, '', ''),
        (first + 1, '_HalfColumn', half),
        (first + 2, '_WingsDown', ', with its wings down'),
        (first + 3, '_WingsDown_HalfColumn', ', with its wings down' + half)
    ]


GROUPS = (
    ('Bee (Right)', 'Bee_Right', 0x46, 'a bee facing right', bees(0x9B, 'right')),
    ('Player (Right)', 'Player_Right', 0x07, 'the player facing right',
     riding(0)),
    ('Bee (Left)', 'Bee_Left', 0x46, 'a bee facing left', bees(0xDB, 'left')),
    ('Player (Left)', 'Player_Left', 0x07, 'the player facing left',
     riding(LEFT)),
    ('Player Crashing (Right)', 'PlayerCrash_Right', 0x07,
     'the player facing right', crashing(0)),
    ('Wallaby (Right)', 'Wallaby_Right', 0x43, 'a wallaby facing right',
     positions(0x8F)),
    ('Wheel (Right)', 'Wheel_Right', 0x45, 'a wheel moving right',
     positions(0x93)),
    ('Hedgehog (Left)', 'Hedgehog_Left', 0x42, 'a hedgehog facing left',
     positions(0x97)),
    ('Finish Flag', 'FinishFlag', 0x47, 'the finish flag',
     positions(0x40, 2)),
    ('Ghostrider', 'Ghostrider', 0x44, 'the ghostrider', positions(0x00, 2)),
    ('Player Crashing (Left)', 'PlayerCrash_Left', 0x07,
     'the player facing left', crashing(LEFT)),
    ('Wallaby (Left)', 'Wallaby_Left', 0x43, 'a wallaby facing left',
     positions(0xCF)),
    ('Wheel (Left)', 'Wheel_Left', 0x45, 'a wheel moving left',
     positions(0xD3)),
    ('Hedgehog (Right)', 'Hedgehog_Right', 0x42, 'a hedgehog facing right',
     positions(0xD7))
)

# What's left of two sprites which were cut from the game. The IDs with bit 5
# set still point to where they started: address, (label, old sprite ID).
LEFTOVERS = {0xC574: ('Right', 0x01), 0xC9FB: ('Left', 0x41)}


def wrap(line):
    """Split a line which is longer than 80 characters."""
    first, *rest = textwrap.wrap(line.strip(), 80, break_long_words=False,
                                 break_on_hyphens=False,
                                 initial_indent=line[:len(line)
                                                     - len(line.lstrip())])
    rest = textwrap.wrap(' '.join(rest), 78, break_long_words=False,
                         break_on_hyphens=False)
    return [first] + ['. ' + text for text in rest]


def number_list(numbers):
    """Format a list of numbers. #N needs brackets before a comma."""
    if len(numbers) == 1:
        return f'#N${numbers[0]:02X}'
    items = [f'#N(${n:02X})' for n in numbers[:-2]]
    items.append(f'#N${numbers[-2]:02X} and #N${numbers[-1]:02X}')
    return ', '.join(items)


def signed(byte):
    return byte - 0x100 if byte & 0x80 else byte


class Wheelie:
    POINTERS = 0xBE00
    SPRITES = 0xC500
    END = 0xE53C
    END_OF_COLUMN = 0xFF
    END_OF_SPRITE = 0x80

    def __init__(self, snapshot):
        self.snapshot = snapshot
        self.sprite_ids = {}
        for sprite_id in range(0x100):
            address = self.address(self.POINTERS + sprite_id * 2)
            self.sprite_ids.setdefault(address, []).append(sprite_id)

    def address(self, addr):
        return self.snapshot[addr] + self.snapshot[addr + 0x01] * 0x100

    def get_columns(self, addr):
        """Read a sprite in the same way as $692C.

        Returns a list of (address, x, y, number of characters), one for each
        column, and the address of the terminator.
        """
        columns = []
        x = y = 0
        while True:
            x += signed(self.snapshot[addr])
            y += signed(self.snapshot[addr + 1])
            start = addr
            addr += 10
            count = 1
            while self.snapshot[addr] != self.END_OF_COLUMN:
                addr += 8
                count += 1
            columns.append((start, x, y, count))
            # The next offset is from the last character drawn.
            y += count - 1
            addr += 1
            if self.snapshot[addr] == self.END_OF_SPRITE:
                return columns, addr

    def get_graphics(self):
        lines = []
        addr = self.SPRITES
        for title, label, colour, text, sprites in GROUPS:
            names = {i: (label + suffix, text + extra)
                     for i, suffix, extra in sprites}
            lines.append(f'b ${addr:04X} Graphics: {title}')
            first = True
            while names or addr in LEFTOVERS:
                if addr in LEFTOVERS:
                    addr = self.get_leftovers(lines, addr)
                    continue
                sprite_id = next(i for i in self.sprite_ids[addr]
                                 if i in names)
                name, description = names.pop(sprite_id)
                addr = self.get_sprite(lines, addr, sprite_id, name,
                                       description, colour, first)
                first = False
            lines.append('')
        if addr != self.END:
            raise ValueError(f'Finished at ${addr:04X}')
        lines.append(f'u ${addr:04X}')
        return '\n'.join(lines) + '\n'

    def get_sprite(self, lines, addr, sprite_id, name, description, colour,
                   first):
        columns, end = self.get_columns(addr)
        label = f'@ ${addr:04X} label=Graphics_{name}'
        if first:
            lines.append(label)
            if addr == self.SPRITES:
                lines += [
                    f'D ${addr:04X} Sprites are drawn by #R$692C, which finds'
                    ' them using #R$BE00.',
                    '. Each one is made of columns of characters:',
                    '. #TABLE(default,centre,centre)',
                    '. { =h Bytes | =h Meaning }',
                    '. { #N$02 | How far to move across and down for this'
                    ' column }',
                    '. { #N($08) for each character | Pixel data, from top to'
                    ' bottom }',
                    '. { #N$01 | #N$FF for the end of the column }',
                    '. TABLE#',
                    '. The last column is followed by #N$80 for the end of the'
                    ' sprite. Moves are from',
                    '. the last character drawn, or from the sprite\'s'
                    ' position for the first column.'
                ]
            else:
                lines += wrap(f'D ${addr:04X} See #R$C500 for the format.')
        ids = self.sprite_ids[addr]
        whole = [i for i in ids if not i & 0x20]
        half = [i for i in ids if i & 0x20]
        note = f'Sprite{"s" * (len(whole) > 1)} {number_list(whole)}: '
        note += f'{description}.'
        if half:
            note += (f' Sprite{"s" * (len(half) > 1)} {number_list(half)}'
                     f' use{"s" * (len(half) == 1)} the same data, but half a'
                     ' row higher.')
        lines += wrap(f'N ${addr:04X} {note}')
        left = min(c[1] for c in columns)
        top = min(c[2] for c in columns)
        width = max(c[1] for c in columns) - left + 1
        height = max(c[2] + c[3] for c in columns) - top
        lines += [
            f'N ${addr:04X} #UDGTABLE(default,centre)',
            f'. {{ #SPRITE(${sprite_id:02X},${colour:02X},$08,${12 + left:02X},'
            f'${8 + top:02X},${width:02X},${height:02X})'
            f'(sprite-{sprite_id:02x}) }}',
            '. UDGTABLE#'
        ]
        if not first:
            lines.append(label)
        for n, (start, _, _, count) in enumerate(columns, 1):
            lines.append(f'  ${start:04X},$02 Column #N${n:02X}: '
                         f'{self.get_move(start)}.')
            lines.append(f'  ${start + 2:04X},$08 #UDG(#PC,${colour:02X})')
            if count > 1:
                lines.append(f'L ${start + 2:04X},$08,${count:02X}')
            lines.append(f'  ${start + 2 + count * 8:04X},$01 End of the'
                         ' column.')
        lines.append(f'  ${end:04X},$01 End of the sprite.')
        return end + 1

    def get_move(self, addr):
        moves = []
        for value, more, less, unit in (
                (signed(self.snapshot[addr]), 'right', 'left', 'column'),
                (signed(self.snapshot[addr + 1]), 'down', 'up', 'row')):
            if value:
                moves.append(f'{more if value > 0 else less} '
                             f'#N${abs(value):02X} {unit}'
                             f'{"s" * (abs(value) > 1)}')
        return 'move ' + ' and '.join(moves) if moves else "don't move"

    def get_leftovers(self, lines, addr):
        """The end of an old sprite: part of one column, then a whole one."""
        side, old_id = LEFTOVERS[addr]
        start = self.address(self.POINTERS + (old_id | 0x20) * 2)
        if side == 'Right':
            lines += wrap(
                f'N ${addr:04X} Unused. This is the end of a sprite which was'
                ' cut from the game. The player sprites are stored in order of'
                ' angle, and there were once two more before #R$C594, which'
                ' were probably even steeper. They were sprites #N$00 and'
                ' #N($01), with mirror images at #N$40 and #N$41.')
            lines += wrap(
                f'N ${addr:04X} Those IDs were reused for the #R$D977(ghostrider)'
                ' and the #R$D929(finish flag), and the bees were stored over'
                ' the old data. The bees are smaller, so the last #N$20 bytes'
                ' of each side survived.')
            lines += wrap(
                f'N ${addr:04X} The pointers in #R$BE00 give this away. Adding'
                ' #N$20 to a player sprite ID should give the same pointer, but'
                ' #N($20), #N($21), #N$60 and #N$61 were never updated. They'
                ' still point to where the old sprites started. Each one was'
                ' #N$4A bytes long, which is the same as #R$C594.')
        else:
            lines += wrap(
                f'N ${addr:04X} Unused. This is the end of the sprite which'
                f' started at #R$C9B5(#N${start:04X}), and is a mirror image of'
                ' the data at #R$C574. See there for the explanation.')
        # The top left-hand character (or right-hand, for the mirror image)
        # has lost its first five lines, so blank those out.
        partial, below = addr - 5, addr + 3
        above, last = addr + 14, addr + 22
        if side == 'Right':
            udgs = (partial, above, below, last)
        else:
            udgs = (above, partial, last, below)
        specs = ';'.join(f'${udg:04X}' for udg in udgs)
        lines += [
            f'N ${addr:04X} What survives of the picture:',
            '. #UDGTABLE(default,centre)',
            f'. {{ #PUSHS #POKES${partial:04X},$00,$05',
            f'. #UDGARRAY$02,$07,$04({specs})(cut-sprite-{side.lower()})',
            '. #POPS }',
            '. UDGTABLE#',
            f'@ ${addr:04X} label=Graphics_CutPlayer_{side}',
            f'  ${addr:04X},$03 The last three lines of a character.',
            f'  ${below:04X},$08 #UDG(#PC,$07)',
            f'  ${addr + 11:04X},$01 End of the column.',
            f'  ${addr + 12:04X},$02 Last column: {self.get_move(addr + 12)}.',
            f'  ${above:04X},$08 #UDG(#PC,$07)',
            f'L ${above:04X},$08,$02',
            f'  ${addr + 30:04X},$01 End of the column.',
            f'  ${addr + 31:04X},$01 End of the sprite.'
        ]
        return addr + 32


def run(subcommand):
    if not os.path.isdir(BUILD_DIR):
        os.mkdir(BUILD_DIR)
    if not os.path.isfile(WHEELIE_Z80):
        tap2sna.main(('-d', BUILD_DIR, '@{}/wheelie.t2s'.format(WHEELIE_HOME)))
    wheelie = Wheelie(get_snapshot(WHEELIE_Z80))
    ctlfile = '{}/{}.ctl'.format(BUILD_DIR, subcommand)
    ctl = getattr(wheelie, methods[subcommand][0])()
    with open(ctlfile, 'wt') as f:
        f.write(ctl)


###############################################################################
# Begin
###############################################################################
methods = OrderedDict((
    ('graphics', ('get_graphics', 'Graphics (50432-58683)')),
))
subcommands = '\n'.join('  {} - {}'.format(k, v[1]) for k, v in methods.items())
parser = argparse.ArgumentParser(
    usage='%(prog)s SUBCOMMAND',
    description="Produce a ctl file snippet for \"Wheelie\". SUBCOMMAND must be one of:\n\n{}".format(
        subcommands),
    formatter_class=argparse.RawTextHelpFormatter,
    add_help=False
)
parser.add_argument('subcommand', help=argparse.SUPPRESS, nargs='?')
namespace, unknown_args = parser.parse_known_args()
if unknown_args or namespace.subcommand not in methods:
    parser.exit(2, parser.format_help())
run(namespace.subcommand)
