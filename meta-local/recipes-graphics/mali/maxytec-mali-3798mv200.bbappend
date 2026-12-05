# EGL/GLES2 headers + pkg-config files for the Novaler Multibox 4K.
#
# maxytec-mali-utgard.inc ships only libMali.so (plus the libEGL/libGLESv1_CM/
# libGLESv2 symlinks onto it) and says outright "The driver is missing EGL/GLES
# headers and pkgconfig files". mesa is in its DEPENDS but that never reaches
# enigma2's sysroot (enigma2 only depends on virtual/egl + virtual/libgles2 =
# this recipe), so configure's PKG_CHECK_MODULES([egl]/[glesv2]) would fail.
#
# Without this, --with-egl cannot be turned on for multibox at all:
# configure.ac hard-errors with "--with-egl was given, but egl and/or glesv2
# were not found".
#
# This mirrors egl-gles-extras/meta-local's abcom-mali-3798mv200.bbappend
# (machine-pulse4k), which solves the identical problem for the same
# HiSilicon Hi3798MV200 + Mali-450 "Utgard" family. The vendor headers come
# from the same HiSilicon SDK drop and their eglplatform.h defines
# EGLNativeWindowType as fbdev_window* - the ABI HisiWindowProvider hands to
# eglCreateWindowSurface().
#
# The device's own libMali.so (20190104 drop, sha256 0528e2fc...) exports
# __egl_platform_window_valid_fbdev / __egl_platform_get_window_size_fbdev,
# i.e. the same fbdev window ABI as the SDK drop's driver, so the headers are
# ABI-correct for this binary even though the driver builds differ.
#
# Only EGL, GLES, GLES2 and KHR are staged: libMali is GLES 2.0 only (no GLES3
# core symbols) and configure.ac turns HAVE_GLES3 on whenever GLES3/gl3.h
# exists.
#
# Everything below is conditional on MACHINEBUILD=novaler4k. For every other
# machine build of this layer the recipe stays exactly as upstream: no extra
# fetch, no extra headers/.pc files, mesa dependency untouched.
EGL_MALI_MACHINEBUILDS = "novaler4k"
EGL_MALI_ENABLED = "${@bb.utils.contains('MACHINEBUILD', d.getVar('EGL_MALI_MACHINEBUILDS').split(), '1', '0', d)}"

SRC_URI:append = "${@' https://source.mynonpublic.com/dags/hisi3798mv200-opengl-20200915.tar.gz;name=eglheaders' if d.getVar('EGL_MALI_ENABLED') == '1' else ''}"
SRC_URI[eglheaders.sha256sum] = "95f4ecd9c90f07075dd24493baa4a440d6140007d33e9238fc37de111ae2c574"

# mesa is what maxytec-mali's DEPENDS pulls in; it never reaches enigma2's
# sysroot, and its egl.pc/glesv2.pc would compete with the vendor ones if it
# ever did. Nothing in this recipe compiles, so dropping it is safe.
DEPENDS:remove = "${@' mesa' if d.getVar('EGL_MALI_ENABLED') == '1' else ''}"

do_install:append() {
    [ "${EGL_MALI_ENABLED}" = "1" ] || return 0

    for d in EGL GLES GLES2 KHR; do
        install -d ${D}${includedir}/$d
        for f in ${UNPACKDIR}/usr/include/$d/*.h; do
            install -m 0644 "$f" ${D}${includedir}/$d/
        done
    done

    install -d ${D}${libdir}/pkgconfig
    cat > ${D}${libdir}/pkgconfig/egl.pc <<EOF
prefix=${prefix}
exec_prefix=${exec_prefix}
libdir=${libdir}
includedir=${includedir}

Name: EGL
Description: Mali Utgard fbdev EGL
Version: 1.4
Libs: -L${libdir} -lEGL
Cflags: -I${includedir}
EOF

    cat > ${D}${libdir}/pkgconfig/glesv2.pc <<EOF
prefix=${prefix}
exec_prefix=${exec_prefix}
libdir=${libdir}
includedir=${includedir}

Name: GLESv2
Description: Mali Utgard GLESv2
Version: 2.0
Libs: -L${libdir} -lGLESv2
Cflags: -I${includedir}
EOF
}

# The recipe's FILES:${PN} = "${libdir} ..." would otherwise swallow the .pc
# files into the main package; move them to -dev together with the headers.
# (${includedir}/* in FILES:${PN}-dev already matches the header subdirs, but
# they are listed explicitly so the intent is obvious.)
FILES:${PN}:remove = "${@' ${libdir}/pkgconfig' if d.getVar('EGL_MALI_ENABLED') == '1' else ''}"
FILES:${PN}-dev:append = "${@' ${includedir}/EGL ${includedir}/GLES ${includedir}/GLES2 ${includedir}/KHR ${libdir}/pkgconfig/egl.pc ${libdir}/pkgconfig/glesv2.pc' if d.getVar('EGL_MALI_ENABLED') == '1' else ''}"
