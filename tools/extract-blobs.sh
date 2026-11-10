#!/bin/bash
# Copies the recovery blobs listed in recovery-blobs.txt from an extracted
# stock vendor partition into recovery/root. A line "src:dst" copies src
# to dst instead (for libraries the recovery linker only finds in lib64/).
# Usage: extract-blobs.sh <extracted vendor dir, e.g. .../parts/vendor>
set -e
SRC="${1:?vendor dir}"; T="$(cd "$(dirname "$0")/.." && pwd)"
miss=0
while read -r f; do
  [ -z "$f" ] || [ "${f:0:1}" = "#" ] && continue
  src="${f%%:*}"; dst="${f#*:}"   # "src:dst" copies to another path
  s="$SRC/${src#vendor/}"
  if [ -f "$s" ]; then install -D -m "$( [ -x "$s" ] && echo 755 || echo 644 )" "$s" "$T/recovery/root/$dst"
  else echo "missing: $f"; miss=1; fi
done < "$T/tools/recovery-blobs.txt"
exit $miss
