# enigma2 ipk builder — RAM timeshift + Precise Recovery System

Builds **only** the `enigma2` package (`.ipk`) for OpenBh 6.0 / `novaler4k`,
carrying the two upstream PRs that were merged on 2026-11-22 and later dropped
from the branch history:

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

Actions → **Build enigma2 ipk (RAM timeshift + PRS)** → Run workflow.

Set `skip_patch: true` for a control run that produces a stock 6.0.005 package —
useful to prove the toolchain works before attributing any failure to the patch.

## Output

`enigma2-ipk-novaler4k-<run_id>` artifact containing `enigma2_*.ipk`.

The `libdreamdvd` pin is important: the stock recipe uses `${AUTOREV}` and
would generate a dependency on git233, while OpenBh 6.0.005 / the device feed
only has git228. The pin makes the built `.ipk` dependency match what the box
already has, so no manual repacking of the control file is needed.

Install on the box with `opkg install --force-reinstall <file>.ipk`.
**Keep the working firmware zip on hand first** — a bad `enigma2` binary means a
black screen and a USB reflash.
