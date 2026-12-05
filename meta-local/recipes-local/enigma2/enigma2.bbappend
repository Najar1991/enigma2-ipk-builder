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

# ---------------------------------------------------------------------------
# EGL/GLES2 backend for the Novaler Multibox 4K (MACHINEBUILD=novaler4k,
# MACHINE=multibox).
#
# The enigma2 binary in Novaler's own 6.0.005 image for this exact box is
# built WITH the GPU backend: it contains gEGLDC and HisiWindowProvider and no
# gFBDC at all, and its /usr/lib/enigma.info says e2egl=True. A build with the
# plain oe-alliance settings instead gets gFBDC, whose constructor accepts only
# 720x576 / 1280x720 / 1920x1080 and otherwise falls back to 720x576 - so a
# 2560x1440 skin (Aglare WQHD and friends) is drawn at the wrong size and its
# elements overlap/get clipped.
#
# Three things are needed, none of which upstream enables for "multibox":
#   1. configure.ac's HiSilicon/Mali case lists (multiboxpro is there, multibox
#      is not) -> egl-hisi-multibox.patch.
#   2. an egl.pc/glesv2.pc + EGL headers in enigma2's sysroot, because
#      maxytec-mali-3798mv200 ships only libMali.so and no pkg-config files
#      (see meta-local/recipes-graphics/mali/maxytec-mali-3798mv200.bbappend).
#   3. --with-egl plus the virtual/egl + virtual/libgles2 build dependencies.
#
# --enable-egl-canvas-scaling is deliberately NOT passed: Novaler's own image
# does not use it either (its enigma.info has wqhdskin=False and the binary has
# no canvas-scaling code). HisiWindowProvider reports canResizeWindow()=false,
# so gEGLDC::updatePhysicalSize() already scales any canvas into the fixed
# 1080p window - a 1440p skin included. Adding canvas scaling on top would
# change the rendering path away from what the shipped image does.
# ---------------------------------------------------------------------------

# Only this MACHINEBUILD gets the GPU backend; every other build of this layer
# stays byte-for-byte what it was.
EGL_ENIGMA2_MACHINEBUILDS = "novaler4k"

EGL_ENIGMA2_ENABLED = "${@bb.utils.contains('MACHINEBUILD', d.getVar('EGL_ENIGMA2_MACHINEBUILDS').split(), '1', '0', d)}"

SRC_URI += "${@'file://egl-hisi-multibox.patch' if d.getVar('EGL_ENIGMA2_ENABLED') == '1' else ''}"

DEPENDS:append = " ${@'virtual/egl virtual/libgles2' if d.getVar('EGL_ENIGMA2_ENABLED') == '1' else ''}"
# Do not add virtual/egl or virtual/libgles2 to RDEPENDS: these are build-time
# virtual targets. The Mali library's SONAME is libMali.so, so normal shlibdeps
# scanning records the concrete runtime package automatically when needed.

# The recipe's EXTRA_OECONF only passes --with-egl when "e2egl" is in
# MACHINE_FEATURES, which upstream never sets for novaler4k. Pass it directly
# instead of adding a machine feature that would also change the image-level
# package selection (zram, animationsetup plugin, skins1440, ...).
EXTRA_OECONF:append = " ${@'--with-egl' if d.getVar('EGL_ENIGMA2_ENABLED') == '1' else ''}"
