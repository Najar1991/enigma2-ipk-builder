#!/usr/bin/env bash
# Parse-only bitbake run; auto-BBMASK recipes that fail to parse or have no base recipe.
set -uo pipefail

BD="${BD:?BD not set}"
cd "${1:?openpli-oe-core dir required}"
# shellcheck disable=SC1091
source "$BD/env.source"
cd "$BD"

MAX=60
for i in $(seq 1 "$MAX"); do
  if bitbake -p > /tmp/parse.log 2>&1; then
    echo "PARSE OK (attempt $i)"
    exit 0
  fi
  echo "--- parse attempt $i failed ---"
  grep -E '^ERROR|^Summary' /tmp/parse.log | tail -12 || true

  BAD=$(python3 - <<'PY'
import re
txt = open('/tmp/parse.log', errors='ignore').read()
found = []
# ExpansionError / parse error with explicit recipe path
for pat in (r'ERROR: Unable to parse (\S+\.bb)\b',
            r'ERROR: (\S+\.bb): Error during parse',
            r'ExpansionError during parsing (\S+\.bb)\b'):
    found += re.findall(pat, txt)
# Dangling bbappends: "No recipes in default available for:" followed by paths
if 'No recipes in default available for' in txt:
    for m in re.finditer(r'No recipes in default available for:\s*\n((?:\s+\S+\.bbappend\n)+)', txt):
        for line in m.group(1).splitlines():
            p = line.strip()
            if p.endswith('.bbappend'):
                found.append(p)
# Generic fallback
if not found:
    for line in txt.splitlines():
        if line.startswith('ERROR') and '.bb' in line:
            m = re.search(r'(/\S+\.bb(?:append)?)\b', line)
            if m:
                found.append(m.group(1))
print('\n'.join(dict.fromkeys(found)))
PY
)

  if [ -z "$BAD" ]; then
    echo "::error::parse failed but no recipe path identified"
    tail -60 /tmp/parse.log
    exit 1
  fi

  while IFS= read -r f; do
    [ -n "$f" ] || continue
    rel="${f#*openpli-oe-core/}"
    case "$rel" in
      /*) rel="${rel#/}" ;;
    esac
    echo "BBMASK += \"$rel\"" >> conf/local.conf
    echo "BBMASK += \"$rel\""
  done <<< "$BAD"
done

echo "::error::parse still failing after $MAX masks"
tail -60 /tmp/parse.log
exit 1
