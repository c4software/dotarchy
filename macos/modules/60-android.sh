#!/usr/bin/env bash
# Android : CLI, adb/fastboot du SDK, Java, Gradle, scrcpy.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
need_brew mise gum

# Comme sous Omarchy, une source par outil : adb et fastboot sont ceux du SDK
# (~/Library/Android/sdk, celui d'Android Studio), le reste vient de mise.
sdk=~/Library/Android/sdk
ln -sfn "$sdk/platform-tools/adb" ~/.local/bin/adb
ln -sfn "$sdk/platform-tools/fastboot" ~/.local/bin/fastboot

mise use -g android-cli@latest
mise use -g java@temurin-21 gradle@latest
mise use -g "github:Genymobile/scrcpy[filter_bins=scrcpy]@latest"
mise set -g 'ADB={{env.HOME}}/Library/Android/sdk/platform-tools/adb'

cp "$MACOS_DIR/../omarchy-post-install/bin/android-desktop-mode" ~/.local/bin/

[ -x "$sdk/platform-tools/adb" ] \
  || echo "SDK absent : installer Android Studio (JetBrains Toolbox), adb marchera ensuite sans relancer ce module."
