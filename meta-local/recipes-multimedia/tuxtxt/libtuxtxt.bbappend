# Pin libtuxtxt to the exact revision shipped by the OpenPLi Wrynose feed:
#   libtuxtxt32bpp0 2.0+git82+14027950+1402795d66-r0
# git ls-remote https://github.com/OpenPLi/tuxtxt.git refs/heads/master:
#   1402795d660955757d87967b8ff1e3790625f9c1
#
# reporefs.conf has SRCREV:pn-libtuxtxt ??= "${AUTOREV}". With AUTOREV the
# checkout is a bare git with no COPYING file, so do_populate_lic fails with
# "LIC_FILES_CHKSUM points to an invalid file .../git/libtuxtxt/COPYING".
# Override-qualified assignment is required because an override match beats
# a plain SRCREV = line.
SRCREV:pn-libtuxtxt = "1402795d660955757d87967b8ff1e3790625f9c1"
