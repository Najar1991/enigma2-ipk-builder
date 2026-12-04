FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Unversioned on purpose: the upstream recipe sets
#   PV = "1.0+git"
#   PKGV = "1.0+git${GITPKGV}"
# so a version-qualified filename such as hotplug-e2-helper_1.0+git.bbappend
# would never match PV at parse time.
#
# gcc 15 / C23 turns implicit function declarations into a hard error, and this
# 2007-era tree never included <ctype.h> for isspace(), <unistd.h> for close(),
# or any declaration at all for the (nonexistent) err() it calls. See the patch
# header for the full analysis and the gcc 15.2.0 verification.
SRC_URI += "file://0001-hotplug-e2-helper-missing-includes.patch"
