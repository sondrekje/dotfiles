#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $(basename "$0") <workflow_dir> [output.alfredworkflow]"
  exit 1
fi

dir="${1%/}"
out="${2:-$(basename "$dir").alfredworkflow}"
out_abs="$(cd "$(dirname "$out")" && pwd)/$(basename "$out")"

plutil -convert xml1 -o "$dir/info.plist" "$dir/workflow.json"
trap 'rm -f "$dir/info.plist"' EXIT

(cd "$dir" && zip -qr "$out_abs" . -x "workflow.json" ".DS_Store")
echo "Built $out"
