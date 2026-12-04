# gcc 15 added -Wtemplate-body and enabled it as an ERROR by default. It fires
# on Region2D.hh, a 2003-era CRTP template in the y4mdenoise tool:
#
#   Region2D.hh:439:34: error: 'class Region2D<INDEX, SIZE>' has no member
#   named 'DoesContainPoint' [-Wtemplate-body]
#   Region2D.hh:446:29: error: 'class Region2D<INDEX, SIZE>' has no member
#   named 'Begin'
#   Region2D.hh:446:54: error: 'class Region2D<INDEX, SIZE>' has no member
#   named 'End'
#
# (18 occurrences, mjpegtools do_compile, run 47239971009)
#
# The code is not wrong. Region2D is the base of the CRTP pair
# (BitmapRegion2D : public Region2D<INDEX,SIZE>), and DoesContainPoint(),
# Begin() and End() are declared in the derived class. Under the old
# one-phase lookup the names were resolved at instantiation time and this
# worked; -Wtemplate-body now flags them at parse time, where the derived
# members are not visible yet.
#
# Downgrade only this diagnostic to a warning rather than using
# -fpermissive, which would also suppress genuine errors across the whole
# tree. Warnings stay visible.
#
# Verified with g++ 15.2.0 against mjpegtools 2.2.1 from sourceforge:
#   - default flags:      18 errors in Region2D.hh (reproduces CI exactly)
#   - -Wno-error=template-body: full `make -j8` completes, rc=0, 0 errors
CXXFLAGS:append = " -Wno-error=template-body"
