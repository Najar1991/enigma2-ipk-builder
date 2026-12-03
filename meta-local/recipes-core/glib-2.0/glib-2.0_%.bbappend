# bitbake 2.20 sstate rejects any installed directory whose name contains
# the full TMPDIR path. glib's build installs gdb auto-load dirs named after
# the absolute work path, which triggers:
#   sstate found a tmpdir path reference in installation directory
#     /usr/share/gdb/auto-load/home/runner/work/.../build/tmp/...
# We ship no debug packages, so drop these dirs after do_install.
do_install:append() {
    rm -rf ${D}${datadir}/gdb
}

# meta-openpli's tzdata.bbappend removes the tzdata-posix/tzdata-right
# packages (TZ_PACKAGES:remove), but wrynose's glib.inc still lists
# tzdata-posix in RDEPENDS:${PN}-ptest. With the tzdata append now reaching
# the build tree again, that dependency has no provider and parsing fails:
#   Nothing RPROVIDES 'tzdata-posix' (but glib-2.0.bb RDEPENDS on ...)
# ptests are not enabled for this distro and are never built here, so drop
# the stale runtime dependency rather than re-adding the tzdata package that
# OpenPLi deliberately removed.
RDEPENDS:${PN}-ptest:remove = "tzdata-posix tzdata-right"
