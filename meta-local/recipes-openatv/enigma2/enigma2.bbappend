FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# OpenATV 8.0 already provides RAM timeshift and the first PRS implementation.
# This patch changes only the corruption path: let the existing timeshift
# buffer drain, then pause for the measured deficit when input resumes.
SRC_URI:append:openatv = " \
    file://0001-openatv-prs-drain-refill-timed-pause.patch \
    file://0002-openatv-seekbar-show-milliseconds.patch \
    file://0003-openatv-timeshift-show-milliseconds.patch \
    file://skin_user_Aglare.xml \
"

do_install:append:openatv() {
    install -D -m 0644 ${WORKDIR}/skin_user_Aglare.xml \
        ${D}${datadir}/enigma2/skin_user_Aglare.xml
}
