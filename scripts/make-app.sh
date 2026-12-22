#!/usr/bin/env bash
# Builds a release binary and wraps it in build/NudgeHound.app, menu bar only.
# With NUDGEHOUND_SIGN_ID set to a Developer ID identity's SHA1 (security find-identity -v -p codesigning),
# the app is signed with it and the hardened runtime; without it (CI) it is ad-hoc signed.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
app="${root}/build/NudgeHound.app"

make_icon() {
  local iconset
  iconset="$(mktemp -d)/AppIcon.iconset"
  mkdir -p "${iconset}" "${app}/Contents/Resources"
  for size in 16 32 128 256 512; do
    sips -z "${size}" "${size}" "${root}/packaging/nudgehound-icon.png" --out "${iconset}/icon_${size}x${size}.png" >/dev/null
    sips -z $((size * 2)) $((size * 2)) "${root}/packaging/nudgehound-icon.png" --out "${iconset}/icon_${size}x${size}@2x.png" >/dev/null
  done
  iconutil -c icns "${iconset}" -o "${app}/Contents/Resources/AppIcon.icns"
  rm -r "$(dirname "${iconset}")"
}

swift build --package-path "${root}" -c release --product NudgeHound
bin_dir="$(swift build --package-path "${root}" -c release --show-bin-path)"

rm -rf "${app:?}"
mkdir -p "${app}/Contents/MacOS"
cp "${bin_dir}/NudgeHound" "${app}/Contents/MacOS/NudgeHound"
cp "${root}/support/Info.plist" "${app}/Contents/Info.plist"
make_icon
plutil -lint "${app}/Contents/Info.plist"

if [[ -n "${NUDGEHOUND_SIGN_ID:-}" ]]; then
  codesign --force --options runtime --timestamp --sign "${NUDGEHOUND_SIGN_ID}" "${app}"
else
  echo "NUDGEHOUND_SIGN_ID is not set: ad-hoc signing (privacy grants may reset on every rebuild)"
  codesign --force --sign - "${app}"
fi
codesign --verify --strict "${app}"
echo "Built ${app}"
