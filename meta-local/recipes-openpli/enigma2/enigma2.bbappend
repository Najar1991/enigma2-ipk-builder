FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Pinned to latest OpenPLi scarthgap enigma2 commit (2026-12-10).
# Must be override-qualified: reporefs.conf sets
#   SRCREV:pn-enigma2 ??= "${AUTOREV}"
# and an override match takes precedence over a plain SRCREV = assignment,
# which is why the plain pin resolved to AUTOINC in run 46766948953.
SRCREV:pn-enigma2 = "99f9db9641f0fe2f5e571d63efe758722fd472f4"

# DmxCSA: replace the userspace SoftCSA descrambler (libdvbcsa in
# csaengine/csasession/servicedvbsoftdecoder, CWs via OSCam DVBAPI
# protocol 3) with the in-kernel dmxcsa module, following the OpenATV
# 8.0-next series (WXbet PR #4093), adapted to this tree. The module
# itself ships from meta-local/recipes-kernel/dmxcsa (prebuilt .ko for
# the multibox 4.4.176 kernel) and only needs loading at boot; enigma2
# watches /sys/module/dmxcsa and shows CW-delay events. Without the
# module the box simply has no software descrambler.
# Must apply BEFORE ram-timeshift-prs.patch (rebased for the removed
# descrambler: RAM timeshift now records the kernel-descrambled stream).
SRC_URI += "file://dmxcsa-kernel-descrambler.patch"

# RAM timeshift + Precise Recovery System (Nov 2026), clean patch on top of SRCREV.
SRC_URI += "file://ram-timeshift-prs.patch"

# Expose the timeshift-synchronisation API that external audio plugins use.
#
# MixAudio's RAM timeshift and stream-clock sync (config.plugins.MixAudio
# .timeshiftMode = "ram") call three methods on the service's
# iTimeshiftService object:
#
#     ts.isTimeshiftMemory()
#     ts.seekTimeshiftDelay(ms)
#     ts.getTimeshiftDelay()
#
# and it hard-refuses to start without them:
#
#     if not hasattr(ts, "getTimeshiftDelay") or not hasattr(ts, "setTimeshiftSyncEnabled"):
#         self.logger.warning("This Enigma2 version has no stream-clock synchronization recovery")
#         return False
#
# ram-timeshift-prs.patch implements setTimeshiftSyncEnabled() and
# getTimeshiftDelay() on eDVBServicePlay, but only declares them in
# servicedvb.h. SWIG builds the Python proxy from lib/service/iservice.h,
# where iTimeshiftService still had the plain OpenPLi set, so none of the
# three ever reached Python:
#
#     openatv 8.1  enigma.pyc: iTimeshiftServicePtr_getTimeshiftDelay, ...
#     our ipk      enigma.pyc: (absent)
#
# That is why pressing pause inside MixAudio does nothing on this image while
# it works on OpenBh/OpenATV. The C++ side was already there; only the
# interface declaration was missing.
#
# This patch adds exactly the upstream OpenATV declarations to
# iTimeshiftService, the matching eRamServicePlay overrides, and the
# eDVBChannel::seekSourcePosition() helper that eRamServicePlay::seekTimeshiftDelay()
# calls. All added lines are byte-identical to openatv/enigma2 master; it does
# not touch a single line of the PRS or RAM ring-buffer logic.
SRC_URI += "file://mixaudio-timeshift-sync.patch"

# ---------------------------------------------------------------------------
# Restore the legacy (pre-PEP3147) .pyc layout that enigma2 requires.
#
# enigma2's lib/python/Makefile.am uses `install_PYTHON`, so AM_PATH_PYTHON
# byte-compiles the modules through automake's lib/py-compile helper. Up to
# automake 1.16.x that helper did:
#
#     py_compile.compile(filepath, filepath + 'c', path)
#
# i.e. it wrote a flat sibling file, Screens/Foo.pyc next to Screens/Foo.py.
# automake 1.18.1 dropped that branch and now always does:
#
#     destpath = importlib.util.cache_from_source
#     py_compile.compile(filepath, destpath(filepath), path)
#
# which is PEP 3147 and writes Screens/__pycache__/Foo.cpython-314.pyc
# (plus .opt-1 and .opt-2 variants). wrynose ships automake 1.18.1, so the
# built ipk ended up with 867 .pyc files in 9 __pycache__ dirs and zero flat
# ones, while the feed image built with automake 1.16 has 292 flat .pyc and
# no __pycache__ at all.
#
# enigma2 only installs StartEnigma.py as a source (FILES:${PN}-src takes the
# rest), so with the __pycache__ layout there is nothing next to the modules
# under /usr/lib/enigma2/python and enigma2 dies immediately:
#
#     File "/usr/lib/enigma2/python/StartEnigma.py", line 3
#       from Tools.Profile import profile, profile_final
#     ModuleNotFoundError: No module named 'Tools.Profile'
#
# Fix it here, in enigma2's own do_install, rather than by patching automake:
# touching automake-native would invalidate the sstate of every autotools
# recipe in the build (including the whole toolchain), which costs hours.
#
# Keep only the unoptimised variant, which is exactly what automake 1.16
# produced and what the running image has, so the shipped layout matches the
# feed's structure. do_install:append runs after autotools_do_install's
# `oe_runmake DESTDIR=${D} install`, i.e. after the byte-compilation.
#
# ---------------------------------------------------------------------------
# Mali EGL backend for the Novaler Multibox 4K (MACHINE=multibox only).
#
# OpenPLi's enigma2 only ships the framebuffer backend (gFBDC), which accepts
# just 720x576/1280x720/1920x1080 canvases and falls back to 720x576 otherwise,
# so 2560x1440 (WQHD/"2K") skins render oversized and clipped. OpenBH proves
# this Hi3798MV200 + Mali-450 hardware should instead render through
# gEGLDC + HisiWindowProvider + libMali.so, scaling the skin canvas into the
# fixed 1080p framebuffer window.
#
# egl-novaler4k.patch is a scoped backport of that backend onto the pinned
# OpenPLi source (lib/gdi/egl + the glue in grc/font/gpixmap/fb and the GUI
# rectangle paths). It was verified to apply cleanly after
# ram-timeshift-prs.patch and mixaudio-timeshift-sync.patch (no shared files).
# The matching Mali headers/pkg-config staging lives in
# meta-local/recipes-bsp/mali/maxytec-mali-multibox.bbappend; this append adds
# the build-time virtual/egl + virtual/libgles2 dependencies and --with-egl.
# Scoped to MACHINE=multibox so every other machine keeps the stock backend.
# ---------------------------------------------------------------------------
EGL_OPENPLI_ENABLED = "${@'1' if d.getVar('MACHINE') == 'multibox' else '0'}"

SRC_URI:append = " ${@'file://egl-novaler4k.patch' if d.getVar('EGL_OPENPLI_ENABLED') == '1' else ''}"

DEPENDS:append = " ${@'virtual/egl virtual/libgles2' if d.getVar('EGL_OPENPLI_ENABLED') == '1' else ''}"
# virtual/egl + virtual/libgles2 are build-time targets only. The concrete
# runtime package (maxytec-mali-multibox, SONAME libMali.so) is recorded by
# normal shlibdeps scanning; never list the virtual names in RDEPENDS.

EXTRA_OECONF:append = " ${@'--with-egl' if d.getVar('EGL_OPENPLI_ENABLED') == '1' else ''}"

do_install:append:class-target() {
	pyroot="${D}${libdir}/enigma2/python"
	if [ -d "$pyroot" ]; then
		find "$pyroot" -type d -name __pycache__ | while read -r cachedir; do
			parent=`dirname "$cachedir"`
			for f in "$cachedir"/*.cpython-*.pyc; do
				[ -f "$f" ] || continue
				case "$f" in
					*.opt-1.pyc|*.opt-2.pyc) continue ;;
				esac
				base=`basename "$f"`
				base="${base%%.cpython-*}"
				cp -f "$f" "$parent/$base.pyc"
			done
			rm -rf "$cachedir"
		done
	fi
}
