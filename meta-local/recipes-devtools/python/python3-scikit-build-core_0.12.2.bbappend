# scikit-build-core 0.12.2 ships a pyproject.toml classifier
# "Programming Language :: Python :: Free Threading :: 4 - Resilient"
# which the build sysroot's packaging rejects with
#   ValueError: Unknown classifier in field `project.classifiers`
# during do_compile. Drop that single classifier line from the sdist
# before the wheel build. This does not affect functionality - it is
# only metadata.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += "file://0001-remove-free-threading-classifier.patch"
SRC_URI[0001-remove-free-threading-classifier.patch.sha256sum] = "a2aa7ec86fa0d3ab49de639b5f736c19b069c7a877b7c555ddadc768d269deae"
