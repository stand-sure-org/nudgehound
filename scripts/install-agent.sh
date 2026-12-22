#!/usr/bin/env bash
# Builds NudgeHound, copies it to ~/Applications and installs its launchd agent with pyxis.
# Usage: PYXIS_SIGN_ID=<sha1> scripts/install-agent.sh   (security find-identity -v -p codesigning)
# The Developer ID identity signs NudgeHound.app (via make-app.sh); pyxis only verifies it (existing-bundle mode).
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pyxis_dir="${PYXIS_DIR:-${HOME}/services/pyxis}"
target="${HOME}/Applications/NudgeHound.app"
manifest="${root}/packaging/nudgehound.pyxis.toml"

if [[ -z "${PYXIS_SIGN_ID:-}" ]]; then
  echo "PYXIS_SIGN_ID is required (security find-identity -v -p codesigning)" >&2
  exit 1
fi
if [[ ! -d "${pyxis_dir}" ]]; then
  echo "pyxis not found at ${pyxis_dir} (set PYXIS_DIR)" >&2
  exit 1
fi
job="$(launchctl print "gui/$(id -u)/io.standsure.nudgehound" 2>/dev/null || true)"
job_pid="$(awk '$1 == "pid" {print $3; exit}' <<<"${job}")"
for pid in $(pgrep -x NudgeHound || true); do
  if [[ "${pid}" != "${job_pid}" ]]; then
    echo "NudgeHound pid ${pid} was not started by launchd; quit it from its menu first (it holds the port)" >&2
    exit 1
  fi
done

NUDGEHOUND_SIGN_ID="${PYXIS_SIGN_ID}" "${root}/scripts/make-app.sh"
mkdir -p "${HOME}/Applications" "${HOME}/Library/Logs/NudgeHound"
staged="${target}.new"
previous="${target}.old"
rm -rf "${staged:?}" "${previous:?}"
ditto "${root}/build/NudgeHound.app" "${staged}"
if [[ -e "${target}" ]]; then
  mv "${target}" "${previous}"
fi
mv "${staged}" "${target}"
rm -rf "${previous:?}"
cd "${pyxis_dir}"
deno task pyxis install "${manifest}" --sign "${PYXIS_SIGN_ID}"
echo "Installed: launchd label io.standsure.nudgehound runs ${target}"
