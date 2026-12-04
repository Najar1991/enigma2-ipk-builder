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
