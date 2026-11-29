# The OpenBh 6.0.005 image on the box ships libdreamdvd0
#   1.1+git228+6a2043e0+6a2043e2ae-r0
#
# The upstream recipe uses SRCREV = "${AUTOREV}", so a rebuild picks the
# current master (git233 at the time of writing). enigma2 links against
# libdreamdvd, and the auto-generated runtime dependency then becomes
#   libdreamdvd0 (>= 1.1+git233+...)
# which opkg cannot satisfy from the device feed.
#
# Pin the library to the exact revision the image shipped with. There are no
# header or ABI changes between git228 and git233 (only Dream Amlogic audio /
# clock fixes), and the built enigma2 binary only imports symbols that are
# present in the device's git228 library.
SRCREV = "6a2043e2ae8ad26e431a4fa3fbbbf9000b3f990f"
