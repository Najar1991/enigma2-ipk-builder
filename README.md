# OpenPLi Wrynose enigma2 IPK builder — Native Wrynose + DmxCSA + RAM timeshift + PRS

Builds the `enigma2` and `dmxcsa` packages for **native OpenPLi Wrynose** on
`multibox` (Novaler 4K / Multibox Twin), matching the official Wrynose feed
ABI (**Python 3.14.11**, **glib 1:2.88.4-r1**, **glibc 2.43**) so packages
install and upgrade cleanly via normal `opkg install` / `opkg upgrade` without
`--force-install` or `--force-reinstall`.

Builds run on GitHub Actions only; nothing is installed, flashed, or rebooted
automatically.

## Features (this branch: `native-wrynose`)

- **Native OpenPLi `wrynose` base:** pinned `OpenPLi/openpli-oe-core` commit
  `e3c8bc171268a1517babfed219ecce089d55a267` with all 8 upstream submodules
  pinned (including BitBake `2.18.0`, `openembedded-core`, `meta-openembedded`,
  `meta-qt5`, `meta-clang`, `meta-kodi`, `meta-webkit`, `meta-java`).
- **Python 3.14.11 overlay:** `overlay/python3-3.14.11/` upgrades OE-core's
  `python3` from `3.14.10` to `3.14.11-r0` to match the OpenPLi Wrynose feed.
- **DmxCSA kernel descrambler:** `dmxcsa-kernel-descrambler.patch` replaces the
  userspace SoftCSA engine with the in-kernel `dmxcsa` module (`dmxcsa_2.0.bb`,
  prebuilt `dmxcsa-maxytecmulti-4.4.176.ko` + `/etc/init.d/dmxcsa`).
- **RAM timeshift + PRS + MixAudio SWIG API:** `ram-timeshift-prs.patch` and
  `mixaudio-timeshift-sync.patch`.
- **Mali EGL backend (multibox):** `egl-novaler4k.patch` +
  `maxytec-mali-multibox.bbappend` (`gEGLDC` + `HisiWindowProvider`, no `gFBDC`).
- **Flat `.pyc` layout & opkg compatibility gate:** `.github/scripts/validate-ipks.py`
  and `.github/package-baseline.json` verify every built IPK's control fields,
  version ordering (`>=` feed/device baseline), satisfiability of all versioned
  `Depends`/`Recommends`, Python 3.14.11 / glib 2.88.4 constraints,
  `servicehisilicon` media service provider, and absence of `libc6`.

Install the packages from the same run using standard `opkg`, then reboot:

```sh
opkg install kernel-module-dmxcsa-4.4.176_*.ipk dmxcsa_*.ipk enigma2_*.ipk
reboot
```

> **This branch is the native OpenPLi Wrynose build.** The separate OpenBH
> 6.0.005 / `novaler4k` recipe and workflow live on `main`. Do not mix their
> sources, pins, or patches. See [KNOWN-GOOD-BUILDS.md](KNOWN-GOOD-BUILDS.md)
> for validated revisions, Actions runs, and artifact IDs.

## Pinned native OpenPLi Wrynose configuration

| Input / Component | Pinned value |
|---|---|
| MACHINE / DISTRO | `multibox` / `openpli` |
| `openpli-oe-core` | `wrynose`, commit `e3c8bc171268a1517babfed219ecce089d55a267` |
| BitBake | `2.18.0` (`6e260eb6ab1631607ea414d9ff8ede1155faa5d9`) |
| `openembedded-core` | `1dc4b90903b014a610c753ce0cc65b343a17796b` + Python `3.14.11` overlay |
| `meta-openembedded` | `e720cf76b3437f106682805e21e9dfcd0558d6ea` |
| `enigma2` default SRCREV | `4bdbe5395a1fe56b7976f07d03be909643b8b3cb` (`3.14+git22261+4bdbe530+4bdbe5395a-r0`) |
| `libdreamdvd` default SRCREV | `02a0e7cb0c37f98fbbaae087f7f5c010c5c7c9a3` |
| Media service provider | `enigma2-plugin-systemplugins-servicehisilicon` (`aef44fc650a8d782969d891c04eeeadbfc664518`) |
| `dmxcsa` kernel module | `meta-local/recipes-kernel/dmxcsa/dmxcsa_2.0.bb` (release `2.0.2`, kernel `4.4.176`) |
| Enigma2 patches | `dmxcsa-kernel-descrambler.patch`, `ram-timeshift-prs.patch`, `mixaudio-timeshift-sync.patch`, `egl-novaler4k.patch` |

## Build again

In GitHub, select **Actions → Build OpenPLi Wrynose enigma2 ipk (DmxCSA + RAM timeshift + PRS)**
and dispatch it from `native-wrynose`. Keep the pinned defaults above;
`skip_patch` is only for a deliberate control run without the RAM/PRS +
MixAudio patches (DmxCSA and EGL remain enabled).

Do not use local BitBake for this build.

## Build cache (`sstate`)

The BitBake `sstate-cache` is transported across runs and branches via the
GitHub Release tagged `sstate-cache-multibox` (chunked `sstate-*.tar.part*`
files + verified `manifest.txt` SHA-256). Each run restores the latest snapshot
before BitBake starts and atomically updates `manifest.txt` after a successful
build, keeping subsequent builds short.
