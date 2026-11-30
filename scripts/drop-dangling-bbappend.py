#!/usr/bin/env python3
import glob, os, re, sys

root = sys.argv[1] if len(sys.argv) > 1 else '.'
# Build index of available .bb basenames (without .bb)
bbs = []
for bb in glob.glob(os.path.join(root, 'meta-*', '**', '*.bb'), recursive=True):
    bbs.append(os.path.basename(bb)[:-3])  # strip .bb

def matches(bbappend_base, bb_base):
    # bbappend_base like "python3_3.12.%" or "mesa_%" or "e2fsprogs_1.47.0"
    pat = '^' + re.escape(bbappend_base).replace('%', '.*') + '$'
    return re.match(pat, bb_base) is not None

removed = 0
for ba in glob.glob(os.path.join(root, 'meta-*', '**', '*.bbappend'), recursive=True):
    base = os.path.basename(ba)[:-9]  # strip .bbappend
    # A bbappend matches if any bb matches its pattern
    if any(matches(base, b) for b in bbs):
        continue
    print('DANGLING', ba)
    os.remove(ba)
    removed += 1
print(f'removed={removed}')
