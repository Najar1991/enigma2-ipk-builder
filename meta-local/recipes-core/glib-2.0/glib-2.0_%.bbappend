# bitbake 2.20 sstate rejects any installed directory whose name contains
# the full TMPDIR path. glib's build installs gdb auto-load dirs named after
# the absolute work path, which triggers:
#   sstate found a tmpdir path reference in installation directory
#     /usr/share/gdb/auto-load/home/runner/work/.../build/tmp/...
# We ship no debug packages, so drop these dirs after do_install.
do_install:append() {
    rm -rf ${D}${datadir}/gdb
}
