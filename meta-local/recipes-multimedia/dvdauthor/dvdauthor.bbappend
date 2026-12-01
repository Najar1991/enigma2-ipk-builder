# Pin dvdauthor to the exact revision + version shipped by the OpenPLi
# Wrynose multibox feed (http://novaler.homelinux.com/feeds/wrynose/):
#   dvdauthor 0.7.2-git416+fe8fe350+fe8fe3578f-r0
#
# Why this is needed
# -----------------
# 1. meta-openpli dvdauthor.bb declares no SRCREV and relies on
#      SRCREV:pn-dvdauthor ??= "${AUTOREV}"   (conf/distro/reporefs.conf)
#    AUTOREV requires a live `git ls-remote` at parse time. When that
#    cannot run, the recipe becomes unparseable, the auto-masker hides
#    it, and enigma2 reports "Nothing RPROVIDES 'dvdauthor'".
#
# 2. dvdauthor.bb also inherits gittag and sets
#      PV = "git"
#      PKGV = "${GITPKGVTAG}"
#    GITPKGVTAG is evaluated by gittag.get_git_pkgv(), which walks
#    FetchData internals that changed in bitbake 2.20. Making PKGV a
#    literal removes that class from this recipe's critical path
#    entirely, so the package version is deterministic and identical to
#    what the device feed already ships.
#
# Resulting package version: 0.7.2-git416+fe8fe350+fe8fe3578f-r0
# which is byte-identical to the feed's dvdauthor entry.

# Override-qualified: reporefs.conf has SRCREV:pn-dvdauthor ??= "${AUTOREV}".
SRCREV:pn-dvdauthor = "fe8fe3578f95f34889e7ed17591d02dceb4f42ed"

# Do not let gittag compute the version; use the feed's exact value.
PKGV = "0.7.2-git416+fe8fe350+fe8fe3578f"
