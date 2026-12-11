# OpenPLi Wrynose enigma2 IPK builder — DmxCSA + RAM timeshift + PRS

Builds the `enigma2` package (plus the `dmxcsa` kernel-module package) for
OpenPLi Wrynose on `multibox` (Novaler 4K / Multibox Twin). Builds run on
GitHub Actions; nothing is installed, flashed, or rebooted automatically.

## DmxCSA kernel descrambler (this branch)

`dmxcsa-kernel-descrambler.patch` replaces the userspace SoftCSA descrambler
(libdvbcsa, OSCam DVBAPI protocol 3) with the in-kernel `dmxcsa` module,
following the OpenATV 8.0-next series. There is no SoftCSA engine in the
resulting `enigma2` binary anymore. The module ships as a separate ipk
(`meta-local/recipes-kernel/dmxcsa`): a prebuilt
`dmxcsa-maxytecmulti-4.4.176.ko` (vermagic `4.4.176 SMP mod_unload ARMv7 p2v8`,
matching the multibox kernel) plus an init script that loads it once the
DVB demux node appears.

Install both ipks from the same run, then reboot:

```sh
opkg install kernel-module-dmxcsa-4.4.176_*.ipk dmxcsa_*.ipk enigma2_*.ipk
reboot
```

Without the module loaded, the image has no software descrambler (CW-delay
settings under Menu → SoftCam/CI → DmxCSA Settings are hidden). The RAM/PRS
patch in this branch is rebased for the removed descrambler: RAM timeshift
records the kernel-descrambled stream directly. This combination has not
yet been validated on the receiver — see KNOWN-GOOD-BUILDS.md once a run
and an on-box test succeed.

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
| DmxCSA patch (this branch) | `meta-local/recipes-openpli/enigma2/files/dmxcsa-kernel-descrambler.patch` |
| dmxcsa kernel module | `meta-local/recipes-kernel/dmxcsa/dmxcsa_2.0.bb` (release `2.0-preview5`) |
| RAM timeshift + PRS patch | `meta-local/recipes-openpli/enigma2/files/ram-timeshift-prs.patch` |
| MixAudio timeshift-sync API patch | `meta-local/recipes-openpli/enigma2/files/mixaudio-timeshift-sync.patch` |

The receiver validation confirmed RAM timeshift/PRS and Pause inside MixAudio
work. Keep the MixAudio API patch: upstream RAM timeshift alone does not expose
the methods MixAudio needs through the Python service interface.

## Build again

In GitHub, select **Actions → Build OpenPLi Wrynose enigma2 ipk (DmxCSA + RAM timeshift + PRS)**
and run it from the `dmxcsa-openpli` branch. Keep the pinned defaults above;
`skip_patch` is only for a deliberate control build without the RAM/PRS patch
(the DmxCSA patch and kernel module still build in that case).

The workflow produces an IPK artifact only. It does not install it. Do not use
local BitBake for this build. Before installing a future package, verify the
artifact and its target; do not assume an OpenBH package is interchangeable with
OpenPLi.

## Build cache (sstate)

The BitBake sstate directory is transported between runs as a workflow
**artifact** named `sstate-openpli-<machine>` (a plain tar of
`openpli-oe-core/sstate-cache`, retention 14 days, newest one kept), not via
`actions/cache`. The cache service was measured failing in three ways in the
December 2026 runs (47421631368, 47667641847, 47707064376):

- saves died with `zstd: error 70 ... No space left on device` because the
  cache tarball is staged on `/`, where the disk-space maximizer leaves only
  ~1.3 GB free — while the step still reported success;
- the prune step's cache deletions returned 403 (token lacked
  `actions: write`) and were nevertheless counted as pruned;
- actions/cache is scoped to the branch that wrote it, so runs on any other
  branch can never restore it.

The artifact route streams straight from the workspace volume, is visible
from every branch, and restores the newest snapshot regardless of which
branch produced it. The first run on a workflow without a prior
`sstate-openpli-*` artifact still builds cold; every following run restores
the snapshot and only rebuilds what changed. Legacy `sstate-openpli-wrynose-*`
actions/cache snapshots are deleted best-effort by the prune step and
otherwise expire on their own.

## OpenBH build

The known-good OpenBH target is separate: OpenBH 6.0.005, `novaler4k`, its own
pinned build environment, enigma2 source revision, and RAM/PRS patch. The
OpenBH workflow and recipe are on `main`; consult the known-good build record
rather than copying OpenPLi settings into it.
