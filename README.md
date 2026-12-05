# OpenBH 6.0.005 enigma2 IPK builder — RAM timeshift + PRS

Builds **only** the `enigma2` package (`.ipk`) for OpenBH 6.0.005 / `novaler4k`.
Builds run on GitHub Actions; nothing is installed, flashed, or rebooted
automatically.

> **This `main` branch is the OpenBH build.** The separate OpenPLi Wrynose /
> `multibox` recipe and workflow are on `openpli-rambuffer`. Do not mix their
> sources, pins, or patches. See
> [KNOWN-GOOD-BUILDS.md](KNOWN-GOOD-BUILDS.md) for both validated targets.

This carries the two upstream PRs that were merged on 2026-11-22 and later
dropped from the branch history:

- [BlackHole/enigma2#155](https://github.com/BlackHole/enigma2/pull/155) — Precise Recovery System (PRS)
- [BlackHole/enigma2#156](https://github.com/BlackHole/enigma2/pull/156) — RAM (in-memory) timeshift

## Why a patch instead of a git pin

Both PRs report `merged: true`, but their commits are absent from
`Python3.14`, `Python3.14-Dev`, `Python3.14-Dev0`, `Developer`, `master`,
`Python3.13` and `Python3.12`. The branch was rewritten after the merge, so the
code can only be reached through `refs/pull/156/head` (`1169b0bdac`), which is
not guaranteed to survive. It is therefore carried here as a patch rebased onto
`e7c063e19f` — the exact revision OpenBh 6.0.005 shipped with — so the resulting
binary links against the same libraries the box already runs.

## Pinned inputs

| item | value |
|---|---|
| build-enviroment | `b624360e5217787b8ef089575182f6a1fdd2d4e5` (2026-10-24) |
| enigma2 source | `e7c063e19f765cff314380ea7fb3fbbf7043d4e8` (openbh 6.0.005) |
| MACHINEBUILD | `novaler4k` → MACHINE `multibox` |
| libdreamdvd | `6a2043e2ae8ad26e431a4fa3fbbbf9000b3f990f` (git228, matches device) |

## Running it

In GitHub, select **Actions → Build enigma2 ipk (RAM timeshift + PRS)** and run
the workflow from `main`, keeping the pinned defaults above. The workflow builds
an IPK artifact only; it does not install it. Do not use local BitBake for this
build, and do not treat its OpenBH package as interchangeable with OpenPLi.

Set `skip_patch: true` for a control run that produces a stock 6.0.005 package —
useful to prove the toolchain works before attributing any failure to the patch.

## Output

`enigma2-ipk-novaler4k-<run_id>` artifact containing `enigma2_*.ipk`.

The `libdreamdvd` pin is important: the stock recipe uses `${AUTOREV}` and
would generate a dependency on git233, while OpenBh 6.0.005 / the device feed
only has git228. The pin makes the built `.ipk` dependency match what the box
already has, so no manual repacking of the control file is needed.

## OpenPLi build

The known-good OpenPLi target is separate: Wrynose, `multibox`, its own pinned
enigma2/library revisions, and both the RAM/PRS and MixAudio timeshift-sync
patches. Its workflow and recipe are on `openpli-rambuffer`; consult the
known-good build record instead of copying OpenBH settings into it.
