# zlib 1.3.2 was moved from https://zlib.net/ into /fossils/. The pinned
# oe-core recipe still points at the old URL, which now returns a 404 page
# that bitbake caches as tarball and then rejects with a checksum mismatch.
# Point directly at the fossils copy (same sha256 the recipe expects).
SRC_URI = "https://zlib.net/fossils/${BP}.tar.gz \
           file://run-ptest \
           "
SRC_URI[sha256sum] = "bb329a0a2cd0274d05519d61c667c062e06990d72e125ee2dfa8de64f0119d16"
