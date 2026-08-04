#!/usr/bin/env bash
set -euo pipefail

root_dir=$(cd "$(dirname "$0")/.." && pwd)
out_dir="$root_dir/build"
contract="$root_dir/src/SequentialNFTCounter.sol"

if ! command -v solc >/dev/null 2>&1; then
    printf '%s\n' 'solc is required but was not found in PATH' >&2
    exit 127
fi

mkdir -p "$out_dir"
solc --version
solc --bin --abi --optimize --overwrite -o "$out_dir" "$contract"
printf 'artifacts written to %s\n' "$out_dir"
