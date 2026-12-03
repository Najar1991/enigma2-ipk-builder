# meta-openpli's glibc_2.%.bbappend carries four patches written against
# glibc 2.39 (scarthgap). Three of them still apply cleanly to wrynose's
# glibc 2.43; 0006 does not, and it fails in the worst possible way.
#
# 0006-PATCH-remove-arc4random-implementation.patch
# -------------------------------------------------
# It removes glibc's arc4random so that `passwd` works on kernel 3.x, where
# the getrandom syscall does not exist and glibc aborts with
#   Fatal glibc error: cannot get entropy for arc4random
# (kernel < 3.17; see OpenPLi commit 49e90d7d01, cherry-picked from
# oe-alliance 048f9053af).
#
# Two independent reasons it is wrong for this build:
#
#  1. This machine runs kernel 4.4.176 (the feed ships kernel-4.4.176 and
#     getrandom exists since 3.17), so the bug it works around cannot
#     happen here.
#  2. glibc 2.43 already handles the ENOSYS case itself. stdlib/arc4random.c
#     does:
#       l = TEMP_FAILURE_RETRY (__getrandom_nocancel (p, n, 0));
#       ...
#       else if (l < 0 && errno == ENOSYS)
#         break; /* No syscall, so fallback to /dev/urandom.  */
#     so even on a kernel without getrandom it falls back to /dev/urandom
#     instead of aborting.
#
# Worse, on 2.43 the patch applies only PARTIALLY, which is more dangerous
# than failing outright:
#   - malloc/malloc.c hunk #1 (drop `#include <not-cancel.h>`) SUCCEEDS
#   - malloc/malloc.c hunk #2 (rename __getrandom_nocancel_nostatus to
#     __getrandom) FAILS, because 2.43 renamed the helper to
#     __getrandom_nocancel_nostatus_direct
#   - benchtests/Makefile hunk #1 FAILS, because 2.43 added bsearch and
#     random-lock to stdlib-benchset
#   - sysdeps/powerpc/powerpc64/power8/Makefile and
#     sysdeps/unix/sysv/linux/nios2/libc.abilist no longer exist
# so quilt rejects the patch after having already stripped the include that
# declares __getrandom_nocancel_nostatus_direct (an inline function defined
# in sysdeps/unix/sysv/linux/not-cancel.h). The build dies in do_patch with:
#   Applying patch 0006-PATCH-remove-arc4random-implementation.patch
#   Hunk #1 FAILED at 244.
#   Hunk #2 FAILED at 3139.
#   Patch 0006-... does not apply (enforce with -f)
#
# The official OpenPLi wrynose feed does not patch glibc at all: its
# libc6 is 2.43+git0+562cd7badd and the wrynose branches of openpli-oe-core
# only carry glibc_2.33.bbappend. Dropping this patch therefore also brings
# the build sysroot in line with the libc6 the device already runs.
#
# glibc is only built as a build-time dependency here (bitbake enigma2 does
# not package or ship libc6), so the remaining three patches are kept as-is:
# they apply cleanly and change nothing that ships.
SRC_URI:remove = "file://0006-PATCH-remove-arc4random-implementation.patch"
