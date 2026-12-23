#!/usr/bin/env bash
# GitHub-hosted Ubuntu runner with Java 21 and Android command-line tools.
set -euo pipefail
: "${ANDROID_HOME:?}" "${JAVA_HOME:?}" "${RUNNER_TEMP:?}" "${GITHUB_PATH:?}"
bin="$RUNNER_TEMP/godot"
mkdir -p "$bin"
sdkmanager --sdk_root="$ANDROID_HOME" 'platform-tools' 'platforms;android-36' 'build-tools;36.1.0'
base=https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable
curl -fsSL --retry 3 "${base}_linux.x86_64.zip" -o "$bin/editor.zip"
curl -fsSL --retry 3 "${base}_export_templates.tpz" -o "$bin/templates.zip"
(
  cd "$bin"
  sha512sum -c <<'SUMS'
9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65  editor.zip
ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079  templates.zip
SUMS
  unzip -qo editor.zip
  mv Godot_v4.7.2-stable_linux.x86_64 godot
  chmod +x godot
  templates="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.7.2.stable"
  mkdir -p "$templates"
  unzip -qjo templates.zip 'templates/android_*' 'templates/version.txt' -d "$templates"
)
echo "$bin" >> "$GITHUB_PATH"
config="${XDG_CONFIG_HOME:-$HOME/.config}/godot"
mkdir -p "$config"
cat >"$config/editor_settings-4.7.tres" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
SETTINGS
bash tools/sqlite.sh
