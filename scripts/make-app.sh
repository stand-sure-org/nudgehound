#!/usr/bin/env bash
# Builds a release binary and wraps it in build/NudgeHound.app, ad-hoc signed, menu bar only.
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
codesign --force --sign - "${app}"
echo "Built ${app}"
