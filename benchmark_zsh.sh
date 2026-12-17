#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"
mkdir -p benchmarks
report="benchmarks/zsh-$(uname -s)-$(date +%Y%m%d-%H%M%S).md"

hyperfine --warmup 5 --runs 100 --export-markdown "$report" \
    "zsh -i -c 'exit 0'" \
    "zsh -l -i -c 'exit 0'" \
    "zsh -f -i -c 'exit 0'"

echo "Saved $report"
