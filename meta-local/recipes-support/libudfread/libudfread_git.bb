SUMMARY = "UDF reader library"
HOMEPAGE = "https://code.videolan.org/videolan/libudfread"
# COPYING is the LGPL-2.1 text (md5 below); upstream tags it 1.1.2.
LICENSE = "LGPL-2.1-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=4fbd65380cdd255951079008b364516c"

SRC_URI = "git://code.videolan.org/videolan/libudfread.git;protocol=https;branch=master"
# Override-qualified: reporefs.conf has SRCREV:pn-libudfread ??= "${AUTOREV}".
# b3e6936 is exactly 108 commits in, i.e. the "1.1.2-git108+b3e6936a23" the
# wrynose feed ships.
SRCREV:pn-libudfread = "b3e6936a23f8af30a0be63d88f4695bdc0ea26e1"

PV = "1.1.2+git"
# Literal PKGV copied from the wrynose feed entry
# (Depends: libudfread0 (>= 1.1.2-git108+b3e69360+b3e6936a23)), so the
# version enigma2 records in its own Depends matches what the device
# already has installed. b3e6936 is exactly 108 commits in.
#
# Using gittag here instead would make PKGV depend on the fetch/unpack at
# parse time, which is precisely the fragility we removed for dvdauthor.
PKGV = "1.1.2-git108+b3e69360+b3e6936a23"
# No S assignment: wrynose insane.bbclass fatals do_unpack on
# S = "${WORKDIR}/git". The oe-core default S = "${UNPACKDIR}/${BP}"
# resolves to the same place git unpacks to
# (${UNPACKDIR}/${BB_GIT_DEFAULT_DESTSUFFIX}, BB_GIT_DEFAULT_DESTSUFFIX = ${BP}).

# autotools, NOT meson: at b3e6936 upstream only ships configure.ac +
# Makefile.am + bootstrap. Meson support (meson.build /
# meson_options.txt) landed later in 84333f8 (2025-03-29), which is not
# an ancestor of this revision -- `inherit meson` therefore fails in
# do_configure with "neither source directory ... contain a build file
# meson.build". autotools.bbclass runs autoreconf because configure does
# not exist in the tree, then oe_runconf.
inherit autotools pkgconfig
