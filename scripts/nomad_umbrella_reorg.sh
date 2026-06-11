#!/usr/bin/env bash
#
# nomad_umbrella_reorg.sh
#
# Creates a top-level `nomad-umbrella` group and transfers the five Nomad
# pillars underneath it, keeping government and OS as separate siblings.
#
# See docs/nomad-umbrella-reorg.md for the full plan and audit trail.
#
# Usage:
#   GITLAB_TOKEN=<token-with-api-scope> ./scripts/nomad_umbrella_reorg.sh        # dry run (default)
#   GITLAB_TOKEN=<token> DRY_RUN=0      ./scripts/nomad_umbrella_reorg.sh        # actually do it
#
# Optional:
#   GITLAB_HOST   GitLab base URL (default: https://gitlab.com)
#   UMBRELLA      Umbrella group path (default: nomad-umbrella)
#
# Requires: curl, jq

set -euo pipefail

GITLAB_HOST="${GITLAB_HOST:-https://gitlab.com}"
UMBRELLA="${UMBRELLA:-nomad-umbrella}"
DRY_RUN="${DRY_RUN:-1}"

# The five pillars to move under the umbrella, by current top-level path.
PILLARS=(
  "Nomad-republic"
  "NomadOS2"
  "nomad-software"
  "nomad-hardware"
  "nomad-holding"
)

API="${GITLAB_HOST%/}/api/v4"

if [[ -z "${GITLAB_TOKEN:-}" ]]; then
  echo "ERROR: set GITLAB_TOKEN (a token with 'api' scope)." >&2
  exit 1
fi

for bin in curl jq; do
  command -v "$bin" >/dev/null 2>&1 || { echo "ERROR: '$bin' is required." >&2; exit 1; }
done

auth=(-H "PRIVATE-TOKEN: ${GITLAB_TOKEN}")

note() { printf '  %s\n' "$*"; }

# URL-encode a group path (e.g. nomad-software -> nomad-software; handles nesting).
encode() { jq -rn --arg s "$1" '$s|@uri'; }

# Return the numeric id for a group path, or empty if it doesn't exist.
group_id() {
  local path enc code body
  path="$1"; enc="$(encode "$path")"
  body="$(curl -sS "${auth[@]}" -w $'\n%{http_code}' "${API}/groups/${enc}")"
  code="$(printf '%s' "$body" | tail -n1)"
  if [[ "$code" == "200" ]]; then
    printf '%s' "$body" | sed '$d' | jq -r '.id'
  else
    printf ''
  fi
}

echo "GitLab:    ${GITLAB_HOST}"
echo "Umbrella:  ${UMBRELLA}"
echo "Mode:      $([[ "$DRY_RUN" == "0" ]] && echo EXECUTE || echo 'DRY RUN (set DRY_RUN=0 to apply)')"
echo

# --- Step 0: ensure the umbrella group exists ---
echo "Step 0: umbrella group"
umbrella_id="$(group_id "$UMBRELLA")"
if [[ -n "$umbrella_id" ]]; then
  note "exists (id=${umbrella_id})"
else
  if [[ "$DRY_RUN" == "0" ]]; then
    umbrella_id="$(curl -sS "${auth[@]}" -X POST "${API}/groups" \
      --data-urlencode "name=${UMBRELLA}" \
      --data-urlencode "path=${UMBRELLA}" | jq -r '.id')"
    note "created (id=${umbrella_id})"
  else
    note "would create top-level group '${UMBRELLA}'"
  fi
fi
echo

# --- Step 1: transfer each pillar under the umbrella ---
echo "Step 1: transfer pillars"
for p in "${PILLARS[@]}"; do
  pid="$(group_id "$p")"
  if [[ -z "$pid" ]]; then
    note "SKIP  ${p} — not found at top level (check the path)"
    continue
  fi
  if [[ "$DRY_RUN" == "0" ]]; then
    if [[ -z "${umbrella_id:-}" ]]; then
      note "SKIP  ${p} — umbrella id unknown"; continue
    fi
    curl -sS "${auth[@]}" -X POST "${API}/groups/${pid}/transfer" \
      --data "group_id=${umbrella_id}" >/dev/null
    note "moved ${p} (id=${pid}) -> ${UMBRELLA}"
  else
    note "would move ${p} (id=${pid}) -> ${UMBRELLA}"
  fi
done

echo
echo "Done. Verify in GitLab that all five pillars sit under '${UMBRELLA}',"
echo "and that Nomad-republic and NomadOS2 are siblings (not nested)."
