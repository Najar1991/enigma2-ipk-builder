FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# OpenATV 8.0-next already provides RAM timeshift, the first PRS implementation,
# and the native EGL/GLES (gEGLDC) backend with HiSilicon window provider. The
# workflow enables ENABLE_E2EGL=1 so enigma2 builds with --with-egl and the
# e2egl/skins1440 machine features.
# This patch changes only the corruption path: let the existing timeshift
# buffer drain, then pause for the measured deficit when input resumes.
SRC_URI:append:openatv = " \
    file://0001-openatv-prs-drain-refill-timed-pause.patch \
    file://0002-openatv-seekbar-show-milliseconds.patch \
    file://0003-openatv-hisilicon-wqhd-canvas.patch \
"
