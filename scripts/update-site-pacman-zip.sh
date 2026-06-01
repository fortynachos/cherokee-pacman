#!/usr/bin/env bash
# Copy patched pacman/pacman.6h from cherokee-pacman into the GitHub Pages pacman.zip.
#
# Usage:
#   ./scripts/update-site-pacman-zip.sh ~/Projects/r12ngames.github.io

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <path-to-r12ngames.github.io>" >&2
  exit 1
fi

SITE_REPO="$(cd "$1" && pwd)"
CHEROKEE_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PATCHED_6H="$CHEROKEE_ROOT/pacman/pacman.6h"
SITE_ZIP="$SITE_REPO/pacman.zip"

if [[ ! -f "$PATCHED_6H" ]]; then
  echo "Missing patched ROM: $PATCHED_6H" >&2
  exit 1
fi

if [[ ! -f "$SITE_ZIP" ]]; then
  echo "Missing site zip: $SITE_ZIP" >&2
  exit 1
fi

python3 - "$PATCHED_6H" "$SITE_ZIP" <<'PY'
import sys, zipfile, hashlib, os

patched_path, zip_path = sys.argv[1:3]
patched = open(patched_path, "rb").read()
new_path = zip_path + ".new"

if patched[0x6B4:0x6B6] != bytes([0xFE, 0x43]):
    raise SystemExit(f"Unexpected patch bytes at 0x6B4: {patched[0x6B4:0x6B6].hex()} (expected fe43)")

if patched[0xFFE:0x1000] != bytes([0xBB, 0x4A]):
    raise SystemExit(
        f"Unexpected checksum bytes at 0xFFE: {patched[0xFFE:0x1000].hex()} (expected bb4a). "
        "Pull latest cherokee-pacman master before deploying."
    )

def pac_checksum(rom):
    c = 0
    for h in range(0x30):
        l = 0
        while True:
            c = (c + rom[(h << 8) | l]) & 0xFF
            l = (l + 2) & 0xFF
            if l >= 2:
                continue
            break
    if c != 0:
        return False
    for h in range(0x30):
        ll = 1
        while True:
            c = (c + rom[(h << 8) | ll]) & 0xFF
            ll = (ll + 2) & 0xFF
            if ll >= 2:
                continue
            break
    return c == 0

with zipfile.ZipFile(zip_path, "r") as zin, zipfile.ZipFile(new_path, "w", zipfile.ZIP_DEFLATED) as zout:
    replaced = False
    for item in zin.infolist():
        data = patched if item.filename.lower() == "pacman/pacman.6h" else zin.read(item.filename)
        if item.filename.lower() == "pacman/pacman.6h":
            replaced = True
        zout.writestr(item, data)

if not replaced:
    raise SystemExit("pacman/pacman.6h not found inside pacman.zip")

os.replace(new_path, zip_path)

with zipfile.ZipFile(zip_path) as z:
    data = z.read("pacman/pacman.6h")

print(f"Updated: {zip_path}")
print(f"  6h md5:     {hashlib.md5(data).hexdigest()}")
print(f"  patch @6b4: {data[0x6B4:0x6B6].hex()} (expect fe43)")
print(f"  csum bytes: {data[0xFFE:0x1000].hex()} (expect bb4a)")
PY

echo
echo "Next steps:"
echo "  cd $SITE_REPO"
echo "  git add pacman.zip"
echo "  git commit -m 'Update pacman.zip with intro bonus digit fix'"
echo "  git push"
