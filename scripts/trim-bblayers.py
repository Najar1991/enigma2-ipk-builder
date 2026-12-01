#!/usr/bin/env python3
"""Trim bblayers.conf to the layers needed for multibox + enigma2.

Usage: trim-bblayers.py BUILD_DIR
"""
import pathlib
import re
import sys

KEEP = (
    'meta-local', 'meta-openembedded/meta-oe', 'meta-openembedded/meta-filesystems',
    'meta-openembedded/meta-multimedia', 'meta-openembedded/meta-networking',
    'meta-openembedded/meta-python', 'meta-openembedded/meta-webserver',
    'meta-openembedded/meta-initramfs', 'openembedded-core/meta', 'meta-openpli',
    'meta-qt5', 'meta-lts-mixins', 'meta-clang', 'meta-maxytec',
)


def main():
    if len(sys.argv) != 2:
        sys.exit('usage: trim-bblayers.py BUILD_DIR')
    bbl = pathlib.Path(sys.argv[1]) / 'conf' / 'bblayers.conf'
    st = bbl.read_text()
    m = re.search(r'^BBLAYERS\s*=\s*"([^"]*)"', st, flags=re.M)
    if not m:
        sys.exit(f'BBLAYERS not found in {bbl}')
    paths = m.group(1).split()
    kept = [x for x in paths if any(k in x for k in KEEP)]
    dropped = [x for x in paths if x not in kept]
    for d in dropped:
        print('dropping', d)
    st = st[:m.start(1)] + ' '.join(kept) + st[m.end(1):]
    bbl.write_text(st)
    print('BBLAYERS now', len(kept), 'layers')


if __name__ == '__main__':
    main()
