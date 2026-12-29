# A date and time window for FireRed

A small example of the H700 mGBA core's date and time, added to the game built from
[pret/pokefirered](https://github.com/pret/pokefirered). Press START and the top left corner shows the
handheld's date and time, with seconds.

- With another core, another emulator or a real cartridge the window does not appear.
- It is not shown in the Safari Zone, which uses that corner.
- Checked on a computer (the PC and ARM builds of the core). **Not yet run on a handheld.**

This folder holds only our change to one source file. It contains no game and no game files.

## Build

You need a Linux computer, the packages in pret's INSTALL.md, and agbcc.

    git clone https://github.com/pret/pokefirered
    git clone https://github.com/pret/agbcc
    (cd agbcc && ./build.sh && ./install.sh ../pokefirered)
    cd pokefirered
    git checkout ce6406d8c2eaf46d543c8a2606de0c3cb1951982
    git apply /path/to/clock.patch
    make -j8 firered

Play `pokefirered.gba` with the H700 mGBA core. How the core's registers work is in [the guide](../../README.md).

The patch is under the PolyForm Noncommercial License 1.0.0 (LICENSE.txt). The game source belongs to its owners.
