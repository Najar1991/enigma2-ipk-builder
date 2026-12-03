# scikit-build-core 0.12.2 ships a pyproject.toml classifier
# "Programming Language :: Python :: Free Threading :: 4 - Resilient"
# which the build sysroot's packaging rejects with
#   ValueError: Unknown classifier in field `project.classifiers`
# during do_compile. Drop that single classifier line from the sdist
# before the wheel build. This does not affect functionality - it is
# only metadata.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += "file://0001-remove-free-threading-classifier.patch"
SRC_URI[0001-remove-free-threading-classifier.patch.sha256sum] = "f2859d5cce963cea8ae7a8e2df343bea5b88b2658982d19c13f499ed00197c7e"
