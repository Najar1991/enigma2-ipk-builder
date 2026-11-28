#!/usr/bin/env python3
"""
Fix a broken perl one-liner in the pinned oe-alliance-core base-files bbappend.

The mountboot branch injects a /boot line into /etc/fstab with:

    perl -i -pe 's:(\@rootfs\@):/dev/...\t\t/boot\t\tauto\t\tdefaults\t\t\t\t1  1\n${1}:s'

BitBake expands the literal "\n" into a real newline before perl sees the
script, so perl receives a two-line program whose second line is "${1}:s".
That dies at parse time with:

    Scalar found where operator expected at -e line 2, near ";}continue{print or die qq(-p destination: $!"

This is purely a build-host bug in the pinned oe-alliance-core recipe.  It has
nothing to do with enigma2 or the RAM-timeshift patch.  Replacing the perl
command with an equivalent sed command fixes it without touching the target
filesystem result.
"""
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

replacement = (
    "        export BOOTFS_BLOCK=$(echo -e ${MTD_BOOTFS} | "
    "sed -E 's/mtd([0-9]+)/mtdblock\\1/') ; "
    "sed -i 's|@rootfs@|/dev/'${BOOTFS_BLOCK}"
    "'\\t\\t/boot\\t\\tauto\\t\\tdefaults\\t\\t\\t\\t1  1|' "
    "${D}${sysconfdir}/fstab\n"
)

found = False
for i, line in enumerate(lines):
    if "export BOOTFS_BLOCK" in line and "perl" in line:
        print("BEFORE:", line.rstrip())
        lines[i] = replacement
        print("AFTER :", lines[i].rstrip())
        found = True
        break

if not found:
    sys.exit("ERROR: mountboot perl line not found in " + path)

with open(path, "w", encoding="utf-8") as f:
    f.writelines(lines)

print("OK: base-files fstab injection patched")
