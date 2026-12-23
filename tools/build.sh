#!/usr/bin/env bash
set -euo pipefail
version=1.0.0
code=1
sha=$(git rev-parse HEAD)
apk="PerfectJump-v$version-debug.apk"
out="$PWD/build"
mkdir -p "$out/reports"
touch "$out/.gdignore"
report="$out/reports/build.txt"
printf 'version=%s\nversion_code=%s\ncommit=%s\n' "$version" "$code" "$sha" >"$report"
trap 'if (( $? != 0 )); then echo "build=FAIL" >>"$report"; fi' EXIT
test "$sha" = "${GITHUB_SHA:-$sha}"
test -z "$(git status --porcelain --untracked-files=no)"
tools="${ANDROID_HOME:?}/build-tools/36.1.0"
test -s "$ANDROID_HOME/platforms/android-36/android.jar"
test -s addons/godot-sqlite/gdsqlite.gdextension
sha256sum -c third_party/checksums.sha256
cmp addons/godot-sqlite/LICENSE.md third_party/licenses/godot-sqlite.md
test "$(godot --version | cut -d. -f1-3)" = 4.7.2
java -version 2>&1 | grep -E 'version "21[.]'
godot --version >>"$report"
java -version >>"$report" 2>&1
run_check() {
  local log="$out/reports/$1.log"
  shift
  timeout 240 "$@" 2>&1 | tee "$log"
  if grep -Eq 'SCRIPT ERROR:|^ERROR:|Parse Error:' "$log"; then exit 1; fi
}
run_check import godot --headless --import
run_check tests godot --headless -s tests/suite.gd
grep -q '^PERFECT_JUMP_TESTS_OK' "$out/reports/tests.log"
run_check crash python3 tools/crash_test.py
grep -q '^CRASH_RECOVERY_OK' "$out/reports/crash.log"
echo 'tests=PASS' >>"$report"
run_check export godot --headless --export-debug Android "$out/$apk"
cd "$out"
test -s "$apk"
unzip -tq "$apk"
for notice in ../LICENSE ../third_party/licenses/*; do
  unzip -p "$apk" "assets/${notice#../}" | cmp - "$notice"
done
echo 'notices=PASS' >>"$report"
unzip -Z1 "$apk" >reports/contents.txt
for abi in arm64-v8a x86_64; do
  grep -q "^lib/$abi/libgdsqlite.*so$" reports/contents.txt
  grep -q "^lib/$abi/libgodot_android.so$" reports/contents.txt
done
grep -qx 'assets/.godot/extension_list.cfg' reports/contents.txt
"$tools/zipalign" -c -P 16 4 "$apk"
"$tools/aapt" dump badging "$apk" >reports/manifest.txt
grep -F "package: name='com.afjdevs.perfectjump' versionCode='$code' versionName='$version'" reports/manifest.txt
"$tools/aapt" dump xmltree "$apk" AndroidManifest.xml >reports/manifest-tree.txt
grep -E 'screenOrientation.*0x1$' reports/manifest-tree.txt
"$tools/aapt" dump permissions "$apk" >reports/permissions.txt
if grep -Eq 'android.permission.INTERNET|com.android.vending.BILLING' reports/permissions.txt; then exit 1; fi
"$tools/apksigner" verify --verbose --print-certs "$apk" | tee reports/signature.txt
grep -q 'Verified using v2 scheme .*: true' reports/signature.txt
sha256sum "$apk" | tee "$apk.sha256"
sha256sum -c "$apk.sha256"
{
  echo "apk=$apk"
  echo "bytes=$(stat -c %s "$apk")"
  echo "sha256=$(cut -d' ' -f1 "$apk.sha256")"
  echo 'signature=PASS'
  echo 'build=PASS'
} >>"$report"
cat "$report"
