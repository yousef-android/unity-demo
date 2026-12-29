#!/usr/bin/env bash
# Build the Android APK with a locally installed Unity Editor.
# Usage: UNITY=/path/to/Unity ./build.sh    (or let it find the Hub install)
set -euo pipefail
cd "$(dirname "$0")"

if [ -z "${UNITY:-}" ]; then
  for c in "$HOME/Unity/Hub/Editor/6000.7.1f1/Editor/Unity" \
           "/Applications/Unity/Hub/Editor/6000.7.1f1/Unity.app/Contents/MacOS/Unity" \
           "/opt/unity/Editor/Unity"; do
    [ -x "$c" ] && UNITY="$c" && break
  done
fi
[ -n "${UNITY:-}" ] || { echo "Unity 6000.7.1f1 not found; set UNITY=/path/to/Unity"; exit 1; }

ARGS=(-batchmode -nographics -quit -logFile - -projectPath "$PWD"
      -executeMethod BuildScript.PerformBuild -buildTarget Android)

rm -rf build
# Unity needs a /dev/shm bigger than 1 GB. On a small container, give it one.
if [ "$(df -m /dev/shm | awk 'NR==2{print $2}')" -lt 1800 ] && unshare -r -m true 2>/dev/null; then
  exec unshare -r -m sh -c 'mount -t tmpfs -o size=2048M tmpfs /dev/shm; exec "$@"' sh "$UNITY" "${ARGS[@]}"
fi
exec "$UNITY" "${ARGS[@]}"
