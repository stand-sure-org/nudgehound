#!/usr/bin/env bash
# Builds a release binary and wraps it in build/NudgeHound.app, menu bar only.
# With NUDGEHOUND_SIGN_ID set to a Developer ID identity's SHA1 (security find-identity -v -p codesigning),
# the app is signed with it and the hardened runtime; without it (CI) it is ad-hoc signed.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
app="${root}/build/NudgeHound.app"

swift build --package-path "${root}" -c release --product NudgeHound
bin_dir="$(swift build --package-path "${root}" -c release --show-bin-path)"

rm -rf "${app:?}"
mkdir -p "${app}/Contents/MacOS"
cp "${bin_dir}/NudgeHound" "${app}/Contents/MacOS/NudgeHound"
cp "${root}/support/Info.plist" "${app}/Contents/Info.plist"
plutil -lint "${app}/Contents/Info.plist"

if [[ -n "${NUDGEHOUND_SIGN_ID:-}" ]]; then
  codesign --force --options runtime --timestamp --sign "${NUDGEHOUND_SIGN_ID}" "${app}"
else
  echo "NUDGEHOUND_SIGN_ID is not set: ad-hoc signing (privacy grants may reset on every rebuild)"
  codesign --force --sign - "${app}"
fi
codesign --verify --strict "${app}"
echo "Built ${app}"
