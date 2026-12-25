FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Pin to the exact revision shipped by the OpenPLi Wrynose feed
# (1.0+git14+68eedb20+68eedb242e-r0). reporefs.conf sets
# SRCREV:pn-hotplug-e2-helper ??= "${AUTOREV}".
SRCREV:pn-hotplug-e2-helper = "68eedb242efc29289c71e0d2694bf47795df3c7f"

# gcc 15 / C23 fixes: add the missing <ctype.h>/<unistd.h> includes and
# replace the undeclared, undefined err() calls with fprintf(stderr, ...).
SRC_URI += "file://0001-hotplug-e2-helper-missing-includes.patch"
