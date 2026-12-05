# OpenPLi Wrynose enigma2 IPK builder — RAM timeshift + PRS

Builds **only** the `enigma2` package for OpenPLi Wrynose on `multibox`
(Novaler 4K / Multibox Twin). Builds run on GitHub Actions; nothing is installed,
flashed, or rebooted automatically.

> **This branch is the OpenPLi build.** The separate OpenBH 6.0.005 / `novaler4k`
> recipe and workflow are on `main`. Do not mix their sources, pins, or patches.
> See [KNOWN-GOOD-BUILDS.md](KNOWN-GOOD-BUILDS.md) for the validated revisions,
> successful Actions runs, and artifact IDs for both targets.

## Validated OpenPLi build

The following exact combination completed successfully in GitHub Actions and
was installed on the receiver:

| Input | Pinned value |
|---|---|
| MACHINE / DISTRO | `multibox` / `openpli` |
| enigma2 | `91d32b5c2d4223e4b8f6410dac933bc04200c762` |
| libdreamdvd | `02a0e7cb0c37f98fbbaae087f7f5c010c5c7c9a3` |
| oe-core / meta-openembedded | `wrynose` |
| BitBake | `2.20` |
| OpenPLi core | `scarthgap`, commit `6532db69c52c019169a5488bfd5fcd67815655f7` |
| RAM timeshift + PRS patch | `meta-local/recipes-openpli/enigma2/files/ram-timeshift-prs.patch` |
| MixAudio timeshift-sync API patch | `meta-local/recipes-openpli/enigma2/files/mixaudio-timeshift-sync.patch` |

The receiver validation confirmed RAM timeshift/PRS and Pause inside MixAudio
work. Keep the MixAudio API patch: upstream RAM timeshift alone does not expose
the methods MixAudio needs through the Python service interface.

## Build again

In GitHub, select **Actions → Build OpenPLi Wrynose enigma2 ipk (RAM timeshift + PRS)**
and run it from the `openpli-rambuffer` branch. Keep the pinned defaults above;
`skip_patch` is only for a deliberate control build without the RAM/PRS patch.

The workflow produces an IPK artifact only. It does not install it. Do not use
local BitBake for this build. Before installing a future package, verify the
artifact and its target; do not assume an OpenBH package is interchangeable with
OpenPLi.

## OpenBH build

The known-good OpenBH target is separate: OpenBH 6.0.005, `novaler4k`, its own
pinned build environment, enigma2 source revision, and RAM/PRS patch. The
OpenBH workflow and recipe are on `main`; consult the known-good build record
rather than copying OpenPLi settings into it.
