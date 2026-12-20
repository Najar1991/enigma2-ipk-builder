# Known-good enigma2 builds

Reference record as of **2026-12-20**. These are separate targets with separate
ABIs: keep their recipes, patches, and workflows on their own branches.

## OpenATV 8.0-next — WQHD EGL validated on the receiver

- Git branch / workflow revision: `openatv-8.0-prs` at `4415238`
- GitHub Actions run: [50556067734](https://github.com/Najar1991/enigma2-ipk-builder/actions/runs/50556067734) — **success**
- Artifact: `openatv-8.0-next-enigma2-novaler4k`
  (artifact ID `17337652986`)
- Inputs: `MACHINE=multibox`, `MACHINEBUILD=novaler4k`, `DISTRO=openatv`,
  enigma2 `ce26fe9251cc5a6a24ee59d7f2b28b3d0d6eea3a` (8.0-next)
- Build base: oe-alliance/build-enviroment `6.0`, with `ENABLE_E2EGL=1` and
  `E2EGL_GLES_DISTROS="openatv"`.
- Required patches: `0001-openatv-prs-drain-refill-timed-pause.patch`,
  `0002-openatv-seekbar-show-milliseconds.patch`, and
  `0003-openatv-hisilicon-wqhd-canvas.patch` in
  `meta-local/recipes-openatv/enigma2/files/`.
- IPK: `enigma2_8.0.1+git36451+ce26fe90+ce26fe9251-r1_novaler4k.ipk`,
  SHA-256 `887d74fba5225e48670474fd967998933b4d2dfcfcbfd3eee6641f99492fffc9`.
- Receiver validation: installed on the Novaler Multibox 4K with the Aglare
  WQHD skin (2560x1440 canvas). EGL/GLES is active (`/dev/mali` and
  `/usr/lib/libMali.so` mapped, `e2egl` OSD capture socket present); the
  captured 1920x1080 output contains the full WQHD canvas with no right-edge
  clipping, and the main menu renders completely. PRS and TimeshiftSync
  markers remain in the binary.
- Why patch 0003 is required: this HiSilicon fb0 rejects
  `FBIOPUT_VSCREENINFO` for 2560x1440, and `fbClass` retains the rejected mode
  in `screeninfo`. Without the patch, `eglCreateWindowSurface` receives the
  unsupported 2560x1440 window size, fails with `EGL_BAD_ALLOC`, and OpenATV
  falls back from GLES. The patch keeps the logical canvas at the skin
  resolution while creating the EGL window at the native 1920x1080
  framebuffer, so `gEGLDC` scales the canvas into it like OpenPLi.

## OpenPLi Wrynose — validated on the receiver

- Git branch / workflow revision: `openpli-rambuffer` at
  `87dcf7ee154a76043510bdf1017e252c1a8bed0a`
- GitHub Actions run: [47421631368](https://github.com/Najar1991/enigma2-ipk-builder/actions/runs/47421631368) — **success**
- Artifact: `openpli-wrynose-enigma2-multibox-47421631368`
  (artifact ID `15907128179`, expires **2026-12-19**)
- Inputs: `MACHINE=multibox`, `DISTRO=openpli`, enigma2
  `91d32b5c2d4223e4b8f6410dac933bc04200c762`, libdreamdvd
  `02a0e7cb0c37f98fbbaae087f7f5c010c5c7c9a3`
- Build base: oe-core/meta-openembedded `wrynose`, BitBake `2.20`, OpenPLi
  `scarthgap` commit `6532db69c52c019169a5488bfd5fcd67815655f7`.
- Required patches: `ram-timeshift-prs.patch` and
  `mixaudio-timeshift-sync.patch` in
  `meta-local/recipes-openpli/enigma2/files/`.
- Receiver validation: RAM timeshift/PRS work, and the user confirmed Pause
  inside MixAudio works.
- GitHub artifact archive SHA-256:
  `1403be9cec6ff9920e6fb9f979b024a86c8ccaba6429bbf25ca10ebf1dcbb7d1`.

## OpenBH 6.0.005 / novaler4k

- Git branch / workflow revision: `main` at
  `d311770c7038d113df042555c6d0c4e69e56d16b`
- GitHub Actions run: [46283154664](https://github.com/Najar1991/enigma2-ipk-builder/actions/runs/46283154664) — **success**
- Artifact: `enigma2-ipk-novaler4k-46283154664`
  (artifact ID `15325122705`, expires **2026-12-13**)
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
   the pinned defaults above. The successful artifacts expire on the dates
   shown; rerun the workflow from its pinned source if an artifact is needed
   after expiry.
2. Do not substitute a moving `AUTOREV`, change the enigma2/library revisions,
   or mix OpenPLi patches into the OpenBH build (or vice versa) without treating
   it as a new build and validating it again.
3. These workflows build packages only. They do not install, flash, or reboot a
   receiver. Do not use local BitBake for these builds.
4. The separate IPAudioPro `MultiContentEntryRectangle` compatibility shim is
   a device-side plugin change, not part of either successful build. It has not
   yet been runtime-verified; do not fold it into the Enigma2 patches.
