# Known-good enigma2 builds

Reference record. OpenPLi Wrynose (`multibox`) and OpenBH 6.0.005 (`novaler4k`)
are separate targets with separate ABIs: keep their recipes, patches, and
workflows on their own branches.

## OpenPLi Wrynose — native builder (`native-wrynose`)

- Git branch: `native-wrynose`
- Base: native `OpenPLi/openpli-oe-core` `wrynose` at
  `e3c8bc171268a1517babfed219ecce089d55a267` (8 pinned submodules, BitBake
  `2.18.0`, `openembedded-core` `1dc4b909...`, `meta-openembedded` `e720cf76...`)
- Python overlay: `overlay/python3-3.14.11/` (`python3` `3.14.11-r0`, matching
  the OpenPLi Wrynose feed)
- ABI targets: `libpython3.14-1.0=3.14.11-r0`, `libglib-2.0-0=1:2.88.4-r1`,
  `libc6=2.43+git0+124e9adcd4-r1` (build-only, never shipped)
- Default inputs: `MACHINE=multibox`, `DISTRO=openpli`, `enigma2`
  `4bdbe5395a1fe56b7976f07d03be909643b8b3cb`, `libdreamdvd`
  `02a0e7cb0c37f98fbbaae087f7f5c010c5c7c9a3`
- Media service provider: `enigma2-plugin-systemplugins-servicehisilicon`
  (`aef44fc650a8d782969d891c04eeeadbfc664518`, provides
  `virtual-enigma2-mediaservice`)
- Required patches: `dmxcsa-kernel-descrambler.patch`,
  `ram-timeshift-prs.patch`, `mixaudio-timeshift-sync.patch`, and
  `egl-novaler4k.patch` in `meta-local/recipes-openpli/enigma2/files/`
- Package validation: `.github/scripts/validate-ipks.py` against
  `.github/package-baseline.json` (verifies clean `opkg` upgradeability without
  `--force-install` / `--force-reinstall`)
- Status: pending first green GitHub Actions run and on-box verification.

## OpenPLi Wrynose — legacy hybrid build (superseded, validated on receiver)

- Git branch / workflow revision: `openpli-rambuffer` at
  `87dcf7ee154a76043510bdf1017e252c1a8bed0a`
- GitHub Actions run: [47421631368](https://github.com/Najar1991/enigma2-ipk-builder/actions/runs/47421631368) — **success**
- Artifact: `openpli-wrynose-enigma2-multibox-47421631368`
  (artifact ID `15907128179`)
- Inputs: `MACHINE=multibox`, `DISTRO=openpli`, enigma2
  `91d32b5c2d4223e4b8f6410dac933bc04200c762`, libdreamdvd
  `02a0e7cb0c37f98fbbaae087f7f5c010c5c7c9a3`
- Build base: legacy hybrid oe-core/meta-openembedded `wrynose` + BitBake `2.20`
  + OpenPLi `scarthgap` commit `6532db69c52c019169a5488bfd5fcd67815655f7`
  (replaced by `native-wrynose` above to eliminate feed/opkg version
  mismatches and upgrade Python to `3.14.11`).
- Receiver validation: RAM timeshift/PRS and Pause inside MixAudio confirmed.

## OpenBH 6.0.005 / novaler4k

- Git branch / workflow revision: `main` at
  `d311770c7038d113df042555c6d0c4e69e56d16b`
- GitHub Actions run: [46283154664](https://github.com/Najar1991/enigma2-ipk-builder/actions/runs/46283154664) — **success**
- Artifact: `enigma2-ipk-novaler4k-46283154664`
  (artifact ID `15325122705`)
- Inputs: `MACHINEBUILD=novaler4k`, `DISTRO=openbh`, enigma2
  `e7c063e19f765cff314380ea7fb3fbbf7043d4e8`, libdreamdvd
  `6a2043e2ae8ad26e431a4fa3fbbbf9000b3f990f` (git228).
- Build environment: `build-enviroment` commit
  `b624360e5217787b8ef089575182f6a1fdd2d4e5`.
- Required patch: `meta-local/recipes-local/enigma2/files/ram-timeshift-prs.patch`.
- GitHub artifact archive SHA-256:
  `2d2b27dab22d93350eff2ffba4c30f5c46bbda39b15cd58313ae7e6c4ea6ff5dc`.

## Keep these results reproducible

1. Run the matching GitHub Actions workflow from the matching branch and retain
   the pinned defaults above.
2. Do not substitute a moving `AUTOREV`, change the enigma2/library revisions,
   or mix OpenPLi patches into the OpenBH build (or vice versa) without treating
   it as a new build and validating it again.
3. These workflows build packages only. They do not install, flash, or reboot a
   receiver. Do not use local BitBake for these builds.
4. The separate IPAudioPro `MultiContentEntryRectangle` compatibility shim is
   a device-side plugin change, not part of either successful build. Do not fold
   it into the Enigma2 patches.
