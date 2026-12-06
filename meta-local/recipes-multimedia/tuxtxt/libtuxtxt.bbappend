# OpenBh 6.0.005 on the Novaler Multibox 4K ships:
#   libtuxtxt0 / libtuxtxt32bpp0
#   2.0+git91+9319ad40+9319ad4058-r0
#
# The upstream recipe uses SRCREV = "${AUTOREV}". Building against the newer
# git93 revision makes enigma2's generated runtime dependency unsatisfiable on
# the device, forcing an unsafe --force-depends installation. Pin the library
# to the exact revision shipped in the image so the resulting enigma2 IPK can
# be installed normally. This bbappend is injected only for openbh/novaler4k.
#
# unstable-versions.inc sets SRCREV:pn-libtuxtxt ?= "${AUTOREV}". An
# override-qualified assignment takes precedence over a plain SRCREV = line,
# so the pin must use the same pn-libtuxtxt override to avoid resolving to
# AUTOINC again.
SRCREV:pn-libtuxtxt = "9319ad4058f259b0e9a7bf4501aa990fd673f678"
