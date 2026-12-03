SUMMARY = "UDF reader library"
HOMEPAGE = "https://code.videolan.org/videolan/libudfread"
LICENSE = "LGPL-2.1-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=4fbd65380cdd255951079008b364516c"

SRC_URI = "git://code.videolan.org/videolan/libudfread.git;protocol=https;branch=master"
# Override-qualified: reporefs.conf has SRCREV:pn-libudfread ??= "${AUTOREV}".
SRCREV:pn-libudfread = "b3e6936a23f8af30a0be63d88f4695bdc0ea26e1"

PV = "1.1.2+git"
# No S assignment: wrynose insane.bbclass fatals do_unpack on
# S = "${WORKDIR}/git". The oe-core default S = "${UNPACKDIR}/${BP}"
# resolves to the same place git unpacks to
# (${UNPACKDIR}/${BB_GIT_DEFAULT_DESTSUFFIX}, BB_GIT_DEFAULT_DESTSUFFIX = ${BP}).

inherit meson pkgconfig
