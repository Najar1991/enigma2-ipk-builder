# zlib 1.3.2 was moved from https://zlib.net/ into /fossils/. The pinned
# oe-core recipe still points at the old URL, which now returns a 404 page
# that bitbake caches as a tarball and then rejects with a checksum mismatch.
# Ship the exact upstream tarball locally (verified sha256 below) so the
# build never depends on zlib.net being up or on its file being unchanged.
# FILESEXTRAPATHS is needed because meta-local sits outside oe-core's
# recipes-core/zlib directory; otherwise bitbake cannot find this file.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI = "file://zlib-1.3.2.tar.gz \
           file://run-ptest \
           "
SRC_URI[sha256sum] = "bb329a0a2cd0274d05519d61c667c062e06990d72e125ee2dfa8de64f0119d16"
