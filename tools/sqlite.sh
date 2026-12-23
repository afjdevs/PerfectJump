#!/usr/bin/env bash
set -euo pipefail
archive=${1:-}
if [[ -z "$archive" ]]; then
  archive=$(mktemp)
  trap 'unlink "$archive"' EXIT
  curl -fLsS --retry 3 https://github.com/2shady4u/godot-sqlite/releases/download/v4.9/addons.zip -o "$archive"
fi
echo "95e91b72fe32984a84edaf6357a78753661f37a170cb362f5b948e0ede7c2cb0  $archive" | sha256sum -c -
unzip -qo "$archive" 'addons/godot-sqlite/bin/libgdsqlite.android.*.so' \
 'addons/godot-sqlite/bin/libgdsqlite.linux.*.so' 'addons/godot-sqlite/gdsqlite.gdextension*' 'addons/godot-sqlite/LICENSE.md'
# Initialize the extension at engine startup, before the first asset scan.
# Late loading on an empty 4.7.2 headless cache can abort at editor shutdown.
mkdir -p .godot
extension=res://addons/godot-sqlite/gdsqlite.gdextension
if ! grep -Fqx "$extension" .godot/extension_list.cfg 2>/dev/null; then
  printf '%s\n' "$extension" >>.godot/extension_list.cfg
fi
cmp addons/godot-sqlite/LICENSE.md third_party/licenses/godot-sqlite.md
sha256sum -c third_party/checksums.sha256
