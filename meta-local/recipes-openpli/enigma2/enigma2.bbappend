FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Pinned to latest OpenPLi scarthgap enigma2 commit (2026-11-23).
SRCREV = "91d32b5c2d4223e4b8f6410dac933bc04200c762"

# RAM timeshift + Precise Recovery System (Nov 2026), clean patch on top of SRCREV.
SRC_URI += "file://ram-timeshift-prs.patch"
