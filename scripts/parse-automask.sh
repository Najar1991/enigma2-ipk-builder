#!/usr/bin/env bash
# Parse-only bitbake run; auto-BBMASK any recipe that fails to parse.
# Rationale: we build wrynose oe-core with OpenPLi scarthgap layers; a handful of
# recipes in those layers are unparseable under wrynose and are irrelevant to enigma2.
set -uo pipefail

BD="${BD:?BD not set}"
cd "${1:?openpli-oe-core dir required}"
# shellcheck disable=SC1091
source "$BD/env.source"
cd "$BD"

MAX=40
for i in $(seq 1 "$MAX"); do
  if bitbake -p > /tmp/parse.log 2>&1; then
    echo "PARSE OK (attempt $i)"
    exit 0
  fi
  echo "--- parse attempt $i failed ---"
  grep -E '^ERROR' /tmp/parse.log | tail -6 || true

  BAD=$(python3 - <<'PY'
import re
txt = open('/tmp/parse.log', errors='ignore').read()
found = []
for pat in (r'ERROR: Unable to parse (\S+\.bb)\b',
            r'ERROR: (\S+\.bb): Error during parse'):
    found += re.findall(pat, txt)
if not found:
    for line in txt.splitlines():
        if line.startswith('ERROR') and '.bb' in line:
            m = re.search(r'(/\S+\.bb)\b', line)
            if m:
                found.append(m.group(1))
print('\n'.join(dict.fromkeys(found)))
PY
)

  if [ -z "$BAD" ]; then
    echo "::error::parse failed but no recipe path identified"
    tail -40 /tmp/parse.log
    exit 1
  fi

  while IFS= read -r f; do
    [ -n "$f" ] || continue
    rel="${f#*openpli-oe-core/}"
    case "$rel" in
      /*|"$f") rel="$f" ;;
    esac
    echo "BBMASK += \"$rel\"" >> conf/local.conf
    echo "BBMASK += \"$rel\""
  done <<< "$BAD"
done

echo "::error::parse still failing after $MAX masks"
tail -60 /tmp/parse.log
exit 1
