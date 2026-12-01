#!/usr/bin/env python3
"""Adapt OpenPLi scarthgap meta layers to the wrynose OE base.

Run from the openpli-oe-core checkout root. Idempotent.
"""
import pathlib
import re


def patch_layer_compat():
    # meta-openpli must accept the wrynose base.
    p = pathlib.Path('meta-openpli/conf/layer.conf')
    s = p.read_text()
    s = re.sub(r'LAYERSERIES_COMPAT_openpli-layer\s*=\s*"[^"]+"',
               'LAYERSERIES_COMPAT_openpli-layer = "wrynose scarthgap"', s)
    p.write_text(s)
    print(p, 'patched')

    # Be permissive for the remaining layers.
    for lp in pathlib.Path('.').glob('meta-*/conf/layer.conf'):
        st = lp.read_text()
        m = re.search(r'LAYERSERIES_COMPAT_[^\s=]+\s*=\s*"([^"]*)"', st)
        if not m:
            continue
        compat = m.group(1).split()
        changed = False
        for want in ['wrynose', 'scarthgap']:
            if want not in compat:
                compat.append(want)
                changed = True
        if changed:
            st = re.sub(r'(LAYERSERIES_COMPAT_[^\s=]+\s*=\s*")([^"]*)(")',
                        lambda mm: mm.group(1) + ' '.join(compat) + mm.group(3), st, count=1)
            lp.write_text(st)
            print(lp, 'compat ->', ' '.join(compat))


def patch_wrynose_vars():
    # Wrynose/modern OE renames/removed vars and parse-compat across OpenPLi/BSP layers.
    patterns = ['meta-*/conf/**/*.conf', 'meta-*/conf/**/*.inc',
                'meta-*/recipes-*/**/*.bb', 'meta-*/recipes-*/**/*.bbappend',
                'meta-*/recipes-*/**/*.inc']
    for pat in patterns:
        for f in pathlib.Path('.').glob(pat):
            try:
                st = f.read_text(errors='ignore')
            except Exception:
                continue
            orig = st
            st = st.replace('DISTRO_FEATURES_BACKFILL_CONSIDERED', 'DISTRO_FEATURES_OPTED_OUT')
            st = st.replace('MACHINE_FEATURES_BACKFILL_CONSIDERED', 'MACHINE_FEATURES_OPTED_OUT')
            st = re.sub(r'^TCLIBCAPPEND\s*=\s*""\s*$',
                        '# TCLIBCAPPEND removed in modern OE; TMPDIR used directly', st, flags=re.M)
            # Wrynose: S=${WORKDIR} unsupported; UNPACKDIR defaults to WORKDIR for non-local SRC_URI.
            st = re.sub(r'^S\s*=\s*"\$\{WORKDIR\}"\s*$', 'S = "${UNPACKDIR}"', st, flags=re.M)
            st = re.sub(r"^S\s*=\s*'\$\{WORKDIR\}'\s*$", "S = '${UNPACKDIR}'", st, flags=re.M)
            if st != orig:
                f.write_text(st)
                print(f, 'patched for wrynose compat')


def patch_init_manager():
    # Wrynose packagegroup sanity: init manager must be present in DISTRO_FEATURES.
    for dp in pathlib.Path('meta-openpli/conf/distro').glob('*.conf'):
        ds = dp.read_text(errors='ignore')
        has_sysvinit_mgr = ('VIRTUAL-RUNTIME_init_manager = "sysvinit"' in ds or
                            'VIRTUAL-RUNTIME_init_manager="sysvinit"' in ds)
        has_systemd_mgr = ('VIRTUAL-RUNTIME_init_manager = "systemd"' in ds or
                           'VIRTUAL-RUNTIME_init_manager="systemd"' in ds)
        initm = 'sysvinit' if has_sysvinit_mgr else ('systemd' if has_systemd_mgr else None)
        if initm:
            for target in [dp, pathlib.Path('meta-openpli/conf/distro/openpli-common.conf')]:
                if not target.exists():
                    continue
                ts = target.read_text(errors='ignore')
                torig = ts
                ts = re.sub(r'(DISTRO_FEATURES\s*\??=\s*")((?!.*\b' + re.escape(initm) + r'\b)[^"]*)(")',
                            r'\1' + initm + r' \2\3', ts)
                if ts != torig:
                    target.write_text(ts)
                    print(target, f'added {initm} to DISTRO_FEATURES')

    # Hard fallback for older layout.
    openpli_conf = pathlib.Path('meta-openpli/conf/distro/openpli.conf')
    if openpli_conf.exists():
        for target in [pathlib.Path('meta-openpli/conf/distro/openpli-common.conf'), openpli_conf]:
            if not target.exists():
                continue
            ts = target.read_text(errors='ignore')
            if ('DISTRO_FEATURES' in ts and
                    'sysvinit' not in ts.split('DISTRO_FEATURES')[1].split('\n')[0] and
                    'VIRTUAL-RUNTIME_init_manager' in openpli_conf.read_text(errors='ignore')):
                ts = re.sub(r'(DISTRO_FEATURES\s*\??=\s*")([^"]*)(")', r'\1sysvinit \2\3', ts, count=1)
                target.write_text(ts)
                print(target, 'fallback added sysvinit to DISTRO_FEATURES')


def patch_gittag():
    """Wrynose bitbake expands PKGV during parse; gittag returns None when the
    git checkout is not fetched yet, which is now a fatal ExpansionError.
    Return the same neutral value the upstream gitpkgv class uses instead.
    """
    p = pathlib.Path('meta-openpli/classes/gittag.bbclass')
    if not p.exists():
        print('gittag.bbclass not found, skip')
        return
    s = p.read_text()
    orig = s
    s = s.replace("""                if not os.path.exists(url.localpath):
                    return None
""", """                if not os.path.exists(url.localpath):
                    # Not fetched yet (parse time); neutral value, recomputed later.
                    continue
""")
    if s == orig:
        print('gittag.bbclass already patched or pattern not found')
        return
    p.write_text(s)
    print(p, 'patched (no None return)')


if __name__ == '__main__':
    patch_layer_compat()
    patch_wrynose_vars()
    patch_init_manager()
    patch_gittag()
