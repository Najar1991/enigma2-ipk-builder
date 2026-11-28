# Apply the RAM-timeshift + Precise Recovery System changes on top of the
# enigma2 revision that OpenBh 6.0.005 shipped with.
#
# The two upstream PRs (BlackHole/enigma2#155 and #156) were merged into
# Python3.14-Dev on 2026-11-22 and then dropped from the branch history, so
# they cannot be fetched by SHA from the branch tip any more. They are carried
# here as a patch rebased onto the exact revision used by the 6.0.005 image
# (e7c063e19f = "openbh: release 6.0.005"), so the resulting binary links
# against the same libraries the box already has.
#
# FILESEXTRAPATHS is required because meta-local sits outside the enigma2
# recipe's own layer; without it the patch is never found and the build
# silently produces an unpatched enigma2.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Pin the source revision. Upstream sets SRCREV to ${AUTOREV}, which would
# pull Python3.14 HEAD and produce a binary that does not match the firmware
# already on the box. Overriding it keeps the ABI aligned with 6.0.005.
SRCREV = "e7c063e19f765cff314380ea7fb3fbbf7043d4e8"

SRC_URI += "file://ram-timeshift-prs.patch"
