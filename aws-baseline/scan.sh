#!/usr/bin/env bash
# Read-only Prowler scan, saved under a plain name.
#   ./scan.sh before        ./scan.sh after        ./scan.sh break-test
# Settings: REGIONS="us-east-1"  SERVICES="" (empty = every service)  OUT=~/lab3-results
set -euo pipefail

name="${1:-}"
case "$name" in
  before|after|break-test) ;;
  *) echo "Usage: $0 before|after|break-test" >&2; exit 2 ;;
esac

REGIONS="${REGIONS:-us-east-1}"
OUT="${OUT:-$HOME/lab3-results}"
if [[ -e "$OUT/$name.csv" ]]; then
  echo "$OUT/$name.csv already exists. Move it first, so a scan is never overwritten." >&2
  exit 1
fi
mkdir -p "$OUT"

# shellcheck disable=SC2206  # word splitting is wanted for these two lists
args=(aws --no-banner --region $REGIONS --output-directory "$OUT" --output-filename "$name"
      --output-formats csv html --ignore-exit-code-3
      # Without this, Prowler skips services an empty account doesn't use, and several fixes never show.
      --scan-unused-services)
# shellcheck disable=SC2206
[[ -n "${SERVICES:-}" ]] && args+=(--service $SERVICES)

prowler "${args[@]}"
echo "Saved $OUT/$name.csv. It holds your account ID, so keep it private."
