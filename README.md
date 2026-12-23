Wheelie disassembly
===================

A disassembly of the [Spectrum](https://en.wikipedia.org/wiki/ZX_Spectrum)
version of
[Wheelie](https://en.wikipedia.org/wiki/Microsphere_(software_company)),
created using [SkoolKit](https://skoolkit.ca).

Decide which number base you prefer and then click the corresponding link below
to browse the latest release:

* [Wheelie disassembly](https://pobtastic.github.io/wheelie/) (hexadecimal; mirror [here](https://skoolkit.arcadegeek.co.uk/wheelie/))
* [Wheelie disassembly](https://pobtastic.github.io/wheelie/dec/) (decimal; mirror [here](https://skoolkit.arcadegeek.co.uk/wheelie/dec/))

To build the current development version of the disassembly, first obtain
[SkoolKit](https://github.com/skoolkid/skoolkit). Then:

    $ skool2html.py -H sources/wheelie.skool

This builds the hexadecimal version. For decimal, use `-D` instead of `-H`.

To build an assembly language source file that can be fed to an assembler:

    $ skool2asm.py -H sources/wheelie.skool > wheelie.asm

Disclaimer
----------

You will need to own the original game in order to disassemble the game code.

1983 [Microsphere](https://en.wikipedia.org/wiki/Microsphere_(software_company))
