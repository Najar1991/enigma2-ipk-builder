# Same failure as python3-maturin-native (run 47322841526), now hit by
# python3-uv-build-native (run 47374350297):
#
#   error: failed to run custom build command for `zstd-sys v2.0.15+zstd.1.5.7`
#   thread 'main' panicked at .../zstd-sys-2.0.15+zstd.1.5.7/build.rs:60:10:
#   Can't probe for zstd in pkg-config: Could not run
#   `PKG_CONFIG_ALLOW_SYSTEM_LIBS=1 PKG_CONFIG_ALLOW_SYSTEM_CFLAGS=1
#    pkg-config --static --libs --cflags libzstd`
#   The pkg-config command could not be found.
#
# meta-lts-mixins' cargo_common.bbclass exports ZSTD_SYS_USE_PKG_CONFIG="1",
# which makes zstd-sys' build.rs probe pkg-config instead of vendoring the C
# sources. That needs two things: the pkg-config binary, and zstd-native staged
# into the sysroot so libzstd.pc exists. DEPENDS += "zstd" pulls in zstd-native
# for the -native variant (native.bbclass maps it) and inherit pkgconfig adds
# pkgconfig-native plus the PKG_CONFIG_* exports.
#
# Copied verbatim from upstream meta-lts-mixins branch wrynose/rust,
# recipes-devtools/python/python3-uv-build_0.10.%.bbappend (commit c1bbed2).
inherit pkgconfig

DEPENDS += "zstd"
