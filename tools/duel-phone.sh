#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$repo_dir"

if command -v adb >/dev/null 2>&1; then
  adb=adb
elif [[ -x /c/Bin/platform-tools/adb.exe ]]; then
  adb=/c/Bin/platform-tools/adb.exe
else
  echo "ADB not found. Add it to PATH or install Android platform-tools." >&2
  exit 1
fi

# Keep Git Bash from translating the Android path into a Windows path.
export MSYS_NO_PATHCONV=1
if ! "$adb" get-state >/dev/null; then
  echo "Connect your phone with ADB first (adb devices lists available devices)." >&2
  exit 1
fi

app=org.love2d.android
game_dir=/sdcard/Android/data/org.love2d.android/files/games/lovegame
echo "Stopping LÖVE..."
"$adb" shell am force-stop "$app"
echo "Copying Duel to the phone..."
"$adb" push duel/. "$game_dir/"
echo "Starting Duel..."
"$adb" shell am start -n "$app/.GameActivity"
echo "Done."
