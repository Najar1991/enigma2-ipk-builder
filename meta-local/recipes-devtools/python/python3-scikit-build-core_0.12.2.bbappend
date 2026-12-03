# scikit-build-core 0.12.2 ships a pyproject.toml classifier
# "Programming Language :: Python :: Free Threading :: 4 - Resilient"
# which the build sysroot's packaging rejects with
#   ValueError: Unknown classifier in field `project.classifiers`
# during do_compile. Drop that single classifier line from the sdist
# before the wheel build. This does not affect functionality - it is
# only metadata.
SRC_URI += "file://0001-remove-free-threading-classifier.patch"
