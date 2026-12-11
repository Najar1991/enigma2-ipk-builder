SUMMARY = "dmxcsa - in-kernel CSA-ALT descrambler"
DESCRIPTION = "The dmxcsa kernel module for the box, taken prebuilt from the \
dmxcsa-modules release, and the init script that loads it at boot. \
For OpenPLi multibox (Hi3798MV200, kernel 4.4.176): the \
dmxcsa-maxytecmulti-4.4.176.ko asset (byte-identical to the \
dmxcsa-novaler4k-4.4.176 asset), vermagic \
'4.4.176 SMP mod_unload ARMv7 p2v8'. \
Enigma2 side: dmxcsa-kernel-descrambler.patch in the enigma2 recipe."
SECTION = "kernel/modules"
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-or-later;md5=fed54355545ffd980b814dab4a3b312c"

inherit module-base kernel-module-split update-rc.d

# The module is built per box and kernel by oe-alliance-kernels; this
# builder only targets the multibox 4.4.176 kernel, so the kernel
# version and asset name are pinned instead of being probed from the
# kernel staging dir (which would need virtual/kernel built first).
DMXCSA_RELEASE ?= "2.0-preview5"
DMXCSA_BOX ?= "maxytecmulti"
DMXCSA_KERNEL_VERSION ?= "4.4.176"
KERNEL_VERSION = "${DMXCSA_KERNEL_VERSION}"

SRC_URI = "https://github.com/oe-alliance-kernels/dmxcsa-modules/releases/download/${DMXCSA_RELEASE}/dmxcsa-${DMXCSA_BOX}-${DMXCSA_KERNEL_VERSION}.ko;downloadfilename=dmxcsa.ko \
           file://dmxcsa.init"

S = "${UNPACKDIR}"

# The release ships no checksums to pin against; the .ko is the
# upstream prebuilt, already stripped.
BB_STRICT_CHECKSUM = "ignore"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install() {
	install -d ${D}${nonarch_base_libdir}/modules/${KERNEL_VERSION}/extra
	install -m 0644 ${UNPACKDIR}/dmxcsa.ko ${D}${nonarch_base_libdir}/modules/${KERNEL_VERSION}/extra/dmxcsa.ko
	install -d ${D}${sysconfdir}/init.d
	install -m 0755 ${UNPACKDIR}/dmxcsa.init ${D}${sysconfdir}/init.d/dmxcsa
}

# the module goes into kernel-module-dmxcsa-<kernel version>, the init script
# into ${PN}, which pulls the module in
KERNEL_MODULES_META_PACKAGE = "${PN}"

INITSCRIPT_NAME = "dmxcsa"
INITSCRIPT_PARAMS = "start 66 S ."

# update-rc.d starts it only for the running runlevel, never for S
pkg_postinst:${PN}() {
if [ -z "$D" ] && [ -x /etc/init.d/dmxcsa ]; then
	/etc/init.d/dmxcsa start
fi
}

INSANE_SKIP:${PN} += "already-stripped"
