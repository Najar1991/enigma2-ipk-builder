# meta-lts-mixins forces cargo to link against system libraries instead of
# vendoring the C sources. Its cargo_common.bbclass does:
#
#   export ZSTD_SYS_USE_PKG_CONFIG="1"
#
# so zstd-sys' build.rs calls
#   pkg_config::Config::new().statik(true).probe("libzstd")
# and panics when the probe fails:
#
#   Can't probe for zstd in pkg-config: Could not run
#   `PKG_CONFIG_ALLOW_SYSTEM_LIBS=1 PKG_CONFIG_ALLOW_SYSTEM_CFLAGS=1
#    pkg-config --static --libs --cflags libzstd`
#   The pkg-config command could not be found.
#
# (python3-maturin-native do_compile, run 47322841526)
#
# Two things are missing for that to work: the pkg-config binary itself, and
# zstd-native staged into the sysroot so that libzstd.pc exists. DEPENDS +=
# "zstd" pulls in zstd-native for the -native variant (native.bbclass maps it),
# and inherit pkgconfig adds pkgconfig-native and exports the PKG_CONFIG
# variables. zstd's install-pc rule does install libzstd.pc.
#
# This is exactly what upstream does: meta-lts-mixins branch wrynose/rust
# carries recipes-devtools/python/python3-maturin_1.12.%.bbappend containing
# these same two lines (commit c1bbed2).
#
# Version-qualified with a % so it binds to the 1.12.4 recipe.
DEPENDS += "zstd"

inherit pkgconfig
