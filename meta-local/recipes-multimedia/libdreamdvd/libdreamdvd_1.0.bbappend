# Match OpenPLi Wrynose image/runtime: libdreamdvd0 git217 02a0e7cb...
# Override-qualified: reporefs.conf has
#   SRCREV:pn-libdreamdvd ??= "${AUTOREV}"
# so a plain SRCREV = pin would be discarded by the override match.
SRCREV:pn-libdreamdvd = "02a0e7cb0c37f98fbbaae087f7f5c010c5c7c9a3"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# GCC 14+ turns implicit function declarations into hard errors.
# move-function-pointer-away-from-header.patch (shipped by OpenPLi) moves the
# liba52 function pointers into a52_dec.c but does not restore prototypes in
# a52dec.h, so main.c's a52_init()/a52_free() calls have no declaration and
# the build dies. Re-add them as extern in the header.
SRC_URI += "file://0001-restore-a52-externs-for-gcc14.patch"
SRC_URI[0001-restore-a52-externs-for-gcc14.patch.sha256sum] = "af90566f1f2dfe4d1b022e70dba1babeacfab43fb6ed8967062f7036a6066b08"
