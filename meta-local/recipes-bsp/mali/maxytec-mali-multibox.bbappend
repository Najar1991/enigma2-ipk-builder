# EGL/GLES2 headers and pkg-config metadata for OpenPLi's Novaler Multibox 4K
# (MACHINE=multibox). The driver package installs libMali.so and its EGL/GLES
# symlinks, but no development headers or .pc files, so enigma2's EGL configure
# checks cannot succeed without this append.
#
# OpenPLi's 20261118 libMali.so was inspected directly (archive SHA-256
# b3c6d0cb134b807820ff0e677222b3041ceb44a9d1b5f3db797b7719459b4083).
# It exports __egl_platform_window_valid_fbdev and
# __egl_platform_get_window_size_fbdev, the same fbdev-window ABI used by
# BlackHole's HisiWindowProvider. Only EGL/GLES/GLES2/KHR headers are staged;
# the driver is GLES 2.0, so GLES3 headers must not be advertised.
EGL_MALI_ENABLED = "${@'1' if d.getVar('MACHINE') == 'multibox' else '0'}"

SRC_URI:append = "${@' https://source.mynonpublic.com/dags/hisi3798mv200-opengl-20200915.tar.gz;name=eglheaders' if d.getVar('EGL_MALI_ENABLED') == '1' else ''}"
SRC_URI[eglheaders.sha256sum] = "95f4ecd9c90f07075dd24493baa4a440d6140007d33e9238fc37de111ae2c574"

# mesa is not needed by this binary-only recipe and its development files must
# not compete with the vendor EGL/GLES headers in enigma2's sysroot.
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

FILES:${PN}:remove = "${@' ${libdir}/pkgconfig' if d.getVar('EGL_MALI_ENABLED') == '1' else ''}"
FILES:${PN}-dev:append = "${@' ${includedir}/EGL ${includedir}/GLES ${includedir}/GLES2 ${includedir}/KHR ${libdir}/pkgconfig/egl.pc ${libdir}/pkgconfig/glesv2.pc' if d.getVar('EGL_MALI_ENABLED') == '1' else ''}"
