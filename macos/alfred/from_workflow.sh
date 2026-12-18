#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $(basename "$0") <file.alfredworkflow> [output_dir]"
  exit 1
fi

file="$1"
dir="${2:-./$(basename "${file%.alfredworkflow}")}"

unzip -qo "$file" -d "$dir"
plutil -convert json -r -o "$dir/workflow.json" "$dir/info.plist"
rm -f "$dir/info.plist"

echo "Extracted to $dir/workflow.json"
