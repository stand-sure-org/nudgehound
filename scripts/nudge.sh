#!/usr/bin/env bash
# Sends a nudge to a running NudgeHound.
# Usage: nudge.sh <eat|break|suspicious|attention> [message] [low|normal|high]
set -euo pipefail

kind="${1:?usage: nudge.sh <eat|break|suspicious|attention> [message] [low|normal|high]}"
message="${2:-}"
urgency="${3:-normal}"
config="${NUDGEHOUND_CONFIG:-${HOME}/Library/Application Support/NudgeHound/config.json}"

token="$(plutil -extract token raw -o - "${config}")"
port="$(plutil -extract port raw -o - "${config}")"

json_escape() {
  local text="${1//\\/\\\\}"
  text="${text//\"/\\\"}"
  printf '%s' "${text}"
}

body="{\"kind\":\"$(json_escape "${kind}")\",\"urgency\":\"$(json_escape "${urgency}")\""
if [[ -n "${message}" ]]; then
  body="${body},\"message\":\"$(json_escape "${message}")\""
fi
body="${body}}"

curl --silent --show-error --fail-with-body \
  -X POST "http://127.0.0.1:${port}/nudge" \
  -H "Authorization: Bearer ${token}" \
  -H "Content-Type: application/json" \
  --data "${body}"
echo
