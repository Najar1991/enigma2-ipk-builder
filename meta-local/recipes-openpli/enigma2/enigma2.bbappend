FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Pinned to latest OpenPLi scarthgap enigma2 commit (2026-11-23).
# Must be override-qualified: reporefs.conf sets
#   SRCREV:pn-enigma2 ??= "${AUTOREV}"
# and an override match takes precedence over a plain SRCREV = assignment,
# which is why the plain pin resolved to AUTOINC in run 46766948953.
SRCREV:pn-enigma2 = "91d32b5c2d4223e4b8f6410dac933bc04200c762"

# RAM timeshift + Precise Recovery System (Nov 2026), clean patch on top of SRCREV.
SRC_URI += "file://ram-timeshift-prs.patch"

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
