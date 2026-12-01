# Pin dvdauthor to the exact revision shipped by the OpenPLi Wrynose
# multibox feed (http://novaler.homelinux.com/feeds/wrynose/):
#   dvdauthor 0.7.2-git416+fe8fe350+fe8fe3578f-r0
#
# Why this is needed: upstream meta-openpli dvdauthor.bb declares no SRCREV
# and relies on
#   SRCREV:pn-dvdauthor ??= "${AUTOREV}"   (conf/distro/reporefs.conf)
# AUTOREV needs a live `git ls-remote` at parse time. Under a shallow /
# sandboxed / offline parse that fails, the recipe becomes unparseable, the
# auto-masker hides it, and enigma2's RDEPENDS then reports
#   Nothing RPROVIDES 'dvdauthor'
# Pinning makes it deterministic and matches the device feed revision.
SRCREV = "fe8fe3578f95f34889e7ed17591d02dceb4f42ed"
