#!/usr/bin/env python3
"""
Neutralise a broken perl one-liner in the pinned oe-alliance-core base-files
bbappend so bitbake can build an ipk-only target.

The mountboot branch tries to inject a /boot line into /etc/fstab with a perl
one-liner containing a literal \n. BitBake expands that \n into a real newline
before perl sees the program, so perl dies at parse time:

    Scalar found where operator expected at -e line 2, near ";}continue{print or die qq(-p destination: $!"

A sed replacement was tried first but bitbake's escaping of \t produced:

    sed: -e expression #1, char 18: unterminated `s' command

For an ipk-only build the /boot injection is irrelevant: base-files only
supplies files for the rootfs image, not for the enigma2 package. Neutralising
the command leaves the normal fstab substitution intact:

    perl -i -pe 's:(\@rootfs\@):rootfs\t:s' ${D}${sysconfdir}/fstab

which resolves @rootfs@ to the "rootfs" label used by OpenBh images.
"""
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

found = False
for i, line in enumerate(lines):
    if "export BOOTFS_BLOCK" in line and ("perl" in line or "sed" in line):
        print("BEFORE:", line.rstrip())
        # A bare comment breaks the surrounding shell if-block parser in
        # bitbake's pysh. Use a valid no-op shell command instead.
        lines[i] = "        : # /boot fstab injection disabled for ipk-only build\n"
        print("AFTER :", lines[i].rstrip())
        found = True
        break

if not found:
    sys.exit("ERROR: mountboot line not found in " + path)

with open(path, "w", encoding="utf-8") as f:
    f.writelines(lines)

print("OK: base-files fstab injection neutralised")
