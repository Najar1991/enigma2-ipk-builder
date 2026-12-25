import io
import json
import os
import pathlib
import re
import subprocess
import sys
import tarfile

BASELINE = json.load(open(os.environ["BASELINE"]))
KNOWN = BASELINE["known_versions"]
MINB = BASELINE["min_built_versions"]
MACHINE = os.environ.get("MACHINE", "multibox")
DEPLOY = pathlib.Path(os.environ["DEPLOY"])

NAME_RE = re.compile(r"^[A-Za-z0-9.+_-]+$")
VER_RE = re.compile(r"^[0-9A-Za-z.+~:_-]+$")
ITEM_RE = re.compile(r"^([A-Za-z0-9.+_-]+)(?:\s*\(\s*(<<|<=|=|>=|>>)\s*([^()\s]+)\s*\))?$")


def parse_ver(v):
    epoch = 0
    m = re.match(r"^(\d+):(.*)$", v)
    if m:
        epoch = int(m.group(1))
        v = m.group(2)
    if "-" in v:
        ver, rev = v.rsplit("-", 1)
    else:
        ver, rev = v, ""
    return epoch, ver, rev


def order(c):
    if c == "~":
        return -1
    if c == "":
        return 0
    if c.isdigit():
        return 0
    if c.isalpha():
        return ord(c)
    return 256 + ord(c)


def verrevcmp(val, ref):
    i = j = 0
    while i < len(val) or j < len(ref):
        first = 0
        while (i < len(val) and not val[i].isdigit()) or (
            j < len(ref) and not ref[j].isdigit()
        ):
            vc = order(val[i] if i < len(val) else "")
            rc = order(ref[j] if j < len(ref) else "")
            if vc != rc:
                return vc - rc
            if i < len(val):
                i += 1
            if j < len(ref):
                j += 1
        while i < len(val) and val[i] == "0":
            i += 1
        while j < len(ref) and ref[j] == "0":
            j += 1
        while (
            i < len(val)
            and val[i].isdigit()
            and j < len(ref)
            and ref[j].isdigit()
        ):
            if not first:
                first = ord(val[i]) - ord(ref[j])
            i += 1
            j += 1
        if i < len(val) and val[i].isdigit():
            return 1
        if j < len(ref) and ref[j].isdigit():
            return -1
        if first:
            return first
    return 0


def vcmp(a, b):
    ea, va, ra = parse_ver(a)
    eb, vb, rb = parse_ver(b)
    if ea != eb:
        return ea - eb
    r = verrevcmp(va, vb)
    if r:
        return r
    return verrevcmp(ra, rb)


def satisfies(have, op, need):
    c = vcmp(have, need)
    return {
        ">=": c >= 0,
        ">>": c > 0,
        "=": c == 0,
        "<=": c <= 0,
        "<<": c < 0,
    }[op]


def read_control(ipk):
    with open(ipk, "rb") as f:
        if f.read(8) != b"!<arch>\n":
            raise RuntimeError(f"{ipk}: not an ar archive")
        while True:
            h = f.read(60)
            if len(h) < 60:
                break
            name = h[:16].decode("ascii", "replace").strip().rstrip("/")
            try:
                size = int(h[48:58].decode("ascii").strip())
            except ValueError:
                raise RuntimeError(f"{ipk}: malformed ar header")
            data = f.read(size)
            if size & 1:
                f.read(1)
            if name.startswith("control.tar"):
                if name.endswith(".zst"):
                    raw = subprocess.run(
                        ["zstd", "-dc"], input=data, check=True, capture_output=True
                    ).stdout
                    tf = tarfile.open(fileobj=io.BytesIO(raw), mode="r:")
                else:
                    tf = tarfile.open(fileobj=io.BytesIO(data), mode="r:*")
                with tf:
                    member = next(
                        (
                            m
                            for m in tf.getmembers()
                            if m.isfile() and m.name.lstrip("./") == "control"
                        ),
                        None,
                    )
                    if member is None:
                        raise RuntimeError(f"{ipk}: control file missing")
                    return tf.extractfile(member).read().decode("utf-8", "replace")
        raise RuntimeError(f"{ipk}: control.tar member missing")


def parse_control(text):
    fields = {}
    key = None
    for line in text.splitlines():
        if line[:1] in (" ", "\t") and key:
            fields[key] += " " + line.strip()
        elif ":" in line:
            k, v = line.split(":", 1)
            key = k.strip()
            fields[key] = v.strip()
        else:
            key = None
    return fields


def parse_dep_field(field, value, pkg, errors):
    items = []
    if not value:
        return items
    seen = set()
    for raw in value.split(","):
        item = raw.strip()
        if not item:
            errors.append(f"{pkg}: {field} has an empty item")
            continue
        alts = []
        for alt in item.split("|"):
            alt = alt.strip()
            if not alt:
                errors.append(f"{pkg}: {field} has an empty alternative in {item!r}")
                continue
            m = ITEM_RE.match(alt)
            if not m:
                errors.append(f"{pkg}: {field} malformed item {alt!r}")
                continue
            n, op, ver = m.groups()
            if not NAME_RE.match(n):
                errors.append(f"{pkg}: {field} malformed name {n!r}")
                continue
            if op:
                if not VER_RE.match(ver):
                    errors.append(f"{pkg}: {field} malformed version {ver!r} for {n}")
                    continue
                if any(x in ver for x in ("AUTOINC", "None", "${")):
                    errors.append(f"{pkg}: {field} unresolved version {ver!r} for {n}")
                    continue
            alts.append((n, op, ver))
        if not alts:
            continue
        key = tuple(alts)
        if key in seen:
            continue
        seen.add(key)
        items.append(alts)
    return items


def main():
    errors = []
    shipped = {}
    parsed = {}
    for ipk in sorted(pathlib.Path("out").glob("*.ipk")):
        try:
            text = read_control(ipk)
        except Exception as exc:
            errors.append(str(exc))
            continue
        f = parse_control(text)
        pkg = f.get("Package", "").strip()
        ver = f.get("Version", "").strip()
        arch = f.get("Architecture", "").strip()
        if not pkg or not NAME_RE.match(pkg):
            errors.append(f"{ipk}: invalid/missing Package {pkg!r}")
            continue
        if pkg in shipped:
            errors.append(f"{ipk}: duplicate Package {pkg} (also {shipped[pkg]})")
        if (
            not ver
            or not VER_RE.match(ver)
            or any(x in ver for x in ("AUTOINC", "None", "${"))
        ):
            errors.append(f"{ipk}: invalid/unresolved Version {ver!r} for {pkg}")
        if not arch:
            errors.append(f"{ipk}: missing Architecture for {pkg}")
        elif arch not in ("all", MACHINE):
            errors.append(
                f"{ipk}: unexpected Architecture {arch!r} for {pkg} (expected all or {MACHINE})"
            )
        shipped[pkg] = ver
        parsed[pkg] = f

    if "enigma2" not in shipped:
        errors.append("missing required package enigma2")
    if "dmxcsa" not in shipped:
        errors.append("missing required package dmxcsa")
    if not any(p.startswith("kernel-module-dmxcsa") for p in shipped):
        errors.append("missing required kernel-module-dmxcsa package")
    if any(p == "libc6" or p.startswith("libc6-") for p in shipped):
        errors.append("artifact must not ship libc6 (would replace the installed C library)")

    provider = "enigma2-plugin-systemplugins-servicehisilicon"
    if provider not in shipped:
        errors.append(f"missing {provider} (preferred media service provider)")
    else:
        prov = parsed[provider].get("Provides", "")
        prov_names = [x.strip().split()[0] for x in prov.split(",") if x.strip()]
        if "virtual-enigma2-mediaservice" not in prov_names:
            errors.append(f"{provider} does not Provide virtual-enigma2-mediaservice")

    built = {}
    if DEPLOY.is_dir():
        for ipk in sorted(DEPLOY.rglob("*.ipk")):
            try:
                f = parse_control(read_control(ipk))
                pkg = f.get("Package", "").strip()
                ver = f.get("Version", "").strip()
                if pkg and ver:
                    built.setdefault(pkg, set()).add(ver)
            except Exception as exc:
                print(f"WARN: could not read deploy ipk {ipk}: {exc}", file=sys.stderr)
    else:
        errors.append(f"deploy directory not found: {DEPLOY}")
    for pkg, ver in shipped.items():
        built.setdefault(pkg, set()).add(ver)

    for pkg, want in (
        ("libpython3.14-1.0", "3.14.11-r0"),
        ("libglib-2.0-0", "1:2.88.4-r1"),
        ("libc6", "2.43+git0+124e9adcd4-r1"),
    ):
        got = sorted(built.get(pkg, set()))
        if not got:
            errors.append(f"built package missing from deploy: {pkg}")
        elif want not in got:
            errors.append(f"built {pkg} version {got}, expected {want}")

    availability = {}
    for n in set(KNOWN) | set(built) | set(shipped):
        vs = set(KNOWN.get(n, []))
        vs |= built.get(n, set())
        if n in shipped:
            vs.add(shipped[n])
        if vs:
            availability[n] = sorted(vs)

    versioned_strict = 0
    versioned_rec = 0
    for pkg, f in parsed.items():
        if pkg in MINB:
            if vcmp(shipped[pkg], MINB[pkg]) < 0:
                errors.append(
                    f"{pkg}: built version {shipped[pkg]} is older than baseline "
                    f"{MINB[pkg]} (normal upgrade/install would be a downgrade)"
                )
            elif pkg in (
                "enigma2",
                "dmxcsa",
                "kernel-module-dmxcsa-4.4.176",
            ):
                print(f"built {pkg} {shipped[pkg]} >= baseline {MINB[pkg]}")
        if "Provides" in f:
            for raw in f["Provides"].split(","):
                raw = raw.strip()
                if raw and not ITEM_RE.match(raw):
                    errors.append(f"{pkg}: Provides malformed item {raw!r}")
        for field in ("Depends", "Pre-Depends", "Recommends"):
            if field not in f:
                continue
            items = parse_dep_field(field, f[field], pkg, errors)
            strict = field in ("Depends", "Pre-Depends")
            for alts in items:
                if not any(op for _, op, _ in alts):
                    continue
                if any(op == "" for _, op, _ in alts):
                    continue
                ok = False
                detail = []
                for n, op, ver in alts:
                    avail = availability.get(n, [])
                    good = [v for v in avail if satisfies(v, op, ver)]
                    if good:
                        ok = True
                    detail.append(f"{n} {op} {ver}: match={good[:2]} avail={avail[-3:]}")
                if strict:
                    versioned_strict += 1
                    if not ok:
                        errors.append(
                            f"{pkg}: {field} versioned dependency unsatisfiable: "
                            f"{alts} ({'; '.join(detail)})"
                        )
                else:
                    versioned_rec += 1
                    if not ok:
                        errors.append(
                            f"{pkg}: {field} versioned dependency unsatisfiable: "
                            f"{alts} ({'; '.join(detail)})"
                        )

    if "enigma2" in parsed:
        dep_items = parse_dep_field(
            "Depends", parsed["enigma2"].get("Depends", ""), "enigma2", errors
        )
        flat = [alt for alts in dep_items for alt in alts]

        def find_dep(name):
            return [(op, ver) for n, op, ver in flat if n == name]

        py = find_dep("libpython3.14-1.0")
        if not py:
            errors.append("enigma2 Depends missing libpython3.14-1.0")
        elif not any(
            (op in (">=", ">>") and vcmp(ver, "3.14.11") >= 0)
            or (op == "=" and vcmp(ver, "3.14.11") == 0)
            for op, ver in py
        ):
            errors.append(
                f"enigma2 libpython3.14-1.0 constraint does not require 3.14.11: {py}"
            )
        else:
            print(f"enigma2 python constraint OK: {py}")

        gl = find_dep("libglib-2.0-0")
        if not gl:
            errors.append("enigma2 Depends missing libglib-2.0-0")
        elif not any(
            (op in (">=", ">>") and vcmp(ver, "2.88.4") >= 0)
            or (op == "=" and vcmp(ver, "2.88.4") == 0)
            for op, ver in gl
        ):
            errors.append(f"enigma2 libglib-2.0-0 constraint does not require 2.88.4: {gl}")
        else:
            print(f"enigma2 glib constraint OK: {gl}")

        lc = find_dep("libc6")
        if not lc:
            errors.append("enigma2 Depends missing libc6")
        else:
            print(f"enigma2 libc6 constraint: {lc}; known={KNOWN.get('libc6', [])}")

    if "dmxcsa" in parsed:
        dmx_deps = parse_dep_field(
            "Depends", parsed["dmxcsa"].get("Depends", ""), "dmxcsa", errors
        )
        flat_dmx = [n for alts in dmx_deps for n, op, ver in alts]
        if "kernel-module-dmxcsa-4.4.176" not in flat_dmx:
            errors.append("dmxcsa Depends missing kernel-module-dmxcsa-4.4.176")

    print(
        f"checked {len(shipped)} shipped packages, {len(built)} built package names, "
        f"{versioned_strict} versioned strict deps, {versioned_rec} versioned recommends"
    )
    if errors:
        print("PACKAGE CHECK ERRORS:", file=sys.stderr)
        for e in errors:
            print(" -", e, file=sys.stderr)
        return 1
    print("PACKAGE CHECKS OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
