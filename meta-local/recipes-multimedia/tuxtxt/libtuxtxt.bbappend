# Pin libtuxtxt to the exact revision shipped by the OpenPLi Wrynose feed:
#   libtuxtxt32bpp0 2.0+git82+14027950+1402795d66-r0
# git ls-remote https://github.com/OpenPLi/tuxtxt.git refs/heads/master:
#   1402795d660955757d87967b8ff1e3790625f9c1
#
# reporefs.conf has SRCREV:pn-libtuxtxt ??= "${AUTOREV}". With AUTOREV the
# checkout has no COPYING file, so do_populate_lic fails with
# "LIC_FILES_CHKSUM points to an invalid file .../libtuxtxt/COPYING".
# Override-qualified assignment is required because an override match beats
# a plain SRCREV = line.
SRCREV:pn-libtuxtxt = "1402795d660955757d87967b8ff1e3790625f9c1"

# bitbake 2.20: git repos unpack to ${UNPACKDIR}/${BP} (BB_GIT_DEFAULT_DESTSUFFIX),
# not ${WORKDIR}/git. The base recipe's `S = "${WORKDIR}/git/libtuxtxt"` is
# rewritten by the compat step to ${UNPACKDIR}/git/libtuxtxt, which does not
# exist. Point S at the real location: the repo root + its libtuxtxt/ subdir.
S = "${UNPACKDIR}/${BP}/libtuxtxt"
