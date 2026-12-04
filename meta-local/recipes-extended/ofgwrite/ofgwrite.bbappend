# gcc 15 defaults to -std=gnu23 (C23), where `bool` is a keyword.
# ofgwrite's flashcp.c still does:
#
#   typedef int bool;
#   #define true 1
#   #define false 0
#
# (flashcp.c:48), which C23 forbids:
#
#   flashcp.c:48:13: error: 'bool' cannot be defined via 'typedef'
#   flashcp.c:48:13: note: 'bool' is a keyword with '-std=c23' onwards
#   make: *** [<builtin>: flashcp.o] Error 1
#
# (ofgwrite do_compile, run 47194727795). This is the same class of
# toolchain drift that broke glibc/libdreamdvd earlier: the source is old,
# the compiler moved on.
#
# Pin the C dialect to gnu17 instead of patching upstream sources. The
# Makefile passes CFLAGS straight to the compiler for every object
# (`.cpp.o: $(CC) $(CFLAGS) -c $< -o $@`), and CFLAGS is what bitbake
# supplies, so this reaches all of SRC and SRC_BUSYBOX.
#
# Verified with gcc 15.2.0 against oe-alliance/ofgwrite master:
#   - default (gnu23): flashcp.c fails with the exact error above
#   - -std=gnu17: flashcp.c clean, and all 22 other .c files in SRC are
#     clean too, so this does not merely move the failure elsewhere.
#
# gnu17 is also what the rest of the layer already uses for this kind of
# fix (rdist, postfix, mcpp, openl2tp, pgpool2 all do `CFLAGS +=
# "-std=gnu17"`).
CFLAGS:append = " -std=gnu17"

# gcc 15's -Wformat-security + OE's -Werror=format-security is the second
# C23-era breakage in this recipe (the first was the bool typedef). After
# -std=gnu17 fixed flashcp.c, run 47239971009 failed one file later:
#
#   busybox/libbb/wfopen.c:46:38: error: format not a string literal and no
#   format arguments [-Werror=format-security]
#       bb_error_msg_and_die(bb_msg_memory_exhausted);
#
# bb_error_msg_and_die() is declared with __attribute__((format(printf,1,2))),
# and bb_msg_memory_exhausted is a `const char[]` ("out of memory", see
# busybox/libbb/messages.c:25), not a literal - so the compiler cannot prove
# the format string has no % specifiers. Upstream busybox later changed these
# call sites to bb_error_msg_and_die("%s", bb_msg_memory_exhausted), but this
# tree vendors busybox at a fixed ref, and the same shape appears in
# xfuncs_printf.c (4x), copyfd.c (2x) and libarchive/decompress_unxz.c (1x),
# so a source patch would touch 4 files.
#
# Downgrade only this one diagnostic instead: it stays visible as a warning
# and every other -Werror in the build still fails hard.
#
# Verified with gcc 15.2.0 on oe-alliance/ofgwrite master using OE's exact
# flag set (-Os -D_FORTIFY_SOURCE=2 -Wformat -Wformat-security
# -Werror=format-security): wfopen.c is 1 error without this and 0 with it.
# The ordering works because CFLAGS:append places the -Wno-error after
# OE's -Werror=format-security on the command line.
CFLAGS:append = " -Wno-error=format-security"
