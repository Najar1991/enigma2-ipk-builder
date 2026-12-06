# OpenBh 6.0.005 on the Novaler Multibox 4K ships:
#   libtuxtxt32bpp0 2.0+git91+9319ad40+9319ad4058-r0
#
# libtuxtxt32bpp0 is NOT built by the libtuxtxt recipe (see the sibling
# libtuxtxt.bbappend); it comes from tuxtxt-enigma2, a separate recipe over
# the same oe-alliance/tuxtxt repository. Pinning only libtuxtxt therefore
# left this one at the newer AUTOREV (git93) while libtuxtxt0 matched the
# device (git91) - an asymmetric dependency set that opkg rejects on install
# (observed in run 47609148557: libtuxtxt0 satisfied, libtuxtxt32bpp0 not).
#
# unstable-versions.inc sets SRCREV:pn-tuxtxt-enigma2 ?= "${AUTOREV}". An
# override-qualified assignment takes precedence over a plain SRCREV = line,
# so the pin must use the same pn-tuxtxt-enigma2 override to avoid resolving
# to AUTOINC again. Injected only for openbh/novaler4k, like its sibling.
SRCREV:pn-tuxtxt-enigma2 = "9319ad4058f259b0e9a7bf4501aa990fd673f678"
